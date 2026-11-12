import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/screen.dart';
import '../../domain/entities/catalog.dart';
import '../providers/catalog_providers.dart';

/// A pushed page's catalogue: paper until it's in, the shared error state
/// if it can't load.
class CatalogGate extends ConsumerWidget {
  const CatalogGate({super.key, required this.builder});

  final Widget Function(BuildContext context, Catalog catalog) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(catalogProvider)
      .when(
        data: (catalog) => builder(context, catalog),
        loading: () => const Screen(children: [AppNavBar()]),
        error: (e, _) => Screen(
          children: [
            const AppNavBar(),
            Expanded(
              child: AppError(
                error: e,
                onRetry: () => ref.invalidate(catalogProvider),
              ),
            ),
          ],
        ),
      );
}
