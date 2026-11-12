import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers/auth_session_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/router/pending_link.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../widgets/booking_sheets.dart';
import 'book_customer_page.dart';

/// `/book/customer?intro=1`: Good to know over wherever the customer was,
/// then the form. A guest signs in after it and comes back here with what
/// they chose.
class BookIntroGate extends ConsumerStatefulWidget {
  const BookIntroGate({super.key, required this.entry});

  final BookEntry entry;

  @override
  ConsumerState<BookIntroGate> createState() => _BookIntroGateState();
}

class _BookIntroGateState extends ConsumerState<BookIntroGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    final e = widget.entry;
    final catalog = await ref.read(catalogProvider.future);
    if (!mounted) return;
    ref
        .read(catalogActivityProvider.notifier)
        .viewed(e.category!, type: e.types.isEmpty ? null : e.types.first);
    final go = await showSheet<bool>(
      context,
      label: context.l10n.goodToKnow,
      builder: (context, close) => GoodToKnowSheet(
        catalog: catalog,
        category: e.category!,
        types: e.types,
        providerId: e.provider ?? 'cleany',
        close: () => close(false),
        onContinue: () => close(true),
      ),
    );
    if (!mounted) return;
    if (go != true) {
      context.back();
      return;
    }
    final signedIn = ref.read(authSessionProvider).value ?? false;
    final router = GoRouter.of(context);
    if (!signedIn) {
      ref.read(pendingLinkProvider.notifier).keep(e.path);
      router.pushReplacement('${AppRoutes.authGate}?reason=book');
      return;
    }
    router.pushReplacement(e.path);
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
