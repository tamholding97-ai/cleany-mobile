import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/pills.dart';
import '../providers/support_providers.dart';
import '../../domain/entities/support_entities.dart';

/// `ticketTitle`: the request type's own name (the API's `requestTypes`).
String ticketTitle(BuildContext context, Ticket t) {
  final types = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(supportRequestTypesProvider).value;
  final name = types?.where((x) => x.key == t.type).firstOrNull?.name;
  return name == null ? context.l10n.supportRequest : context.fmt.l(name);
}

/// `.pill.tk-<status>` with its dot.
class TicketPill extends StatelessWidget {
  const TicketPill({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      'open' => (CustomColors.warnSoft, CustomColors.warn),
      'in_review' => (CustomColors.infoSoft, CustomColors.info),
      _ => (CustomColors.okSoft, CustomColors.ok),
    };
    return AppPill(
      label: context.t('tk_$status'),
      background: bg,
      foreground: fg,
      dot: true,
    );
  }
}
