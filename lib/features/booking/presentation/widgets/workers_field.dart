import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/icons.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../domain/kit/booking_kit.dart';
import '../providers/booking_providers.dart';
import 'form_parts.dart';

/// "Number of workers", on whichever step the server lists it (the API
/// puts it in each family's `property` step; the extras step had the only
/// block, so it never showed, A-3). The choices stop at the company's
/// biggest team (`POST /estimate` `maxWorkers`, else the form's), and
/// "Let Cleany decide" names the booked company.
class WorkersField extends ConsumerWidget {
  const WorkersField({super.key, required this.draft, required this.label});

  final BookingDraft draft;

  /// The field's name and hint (`BK.fieldLabel`).
  final String Function(String k, [String? part]) label;

  /// The choices for a company that sends at most [most] workers: the
  /// automatic one and the numbers up to [most] ("5+" only when it can).
  static List<Map<String, dynamic>> choices(
    List<Map<String, dynamic>> options,
    int? most,
  ) => [
    for (final o in options)
      if (o['k'] == 'auto' ||
          most == null ||
          (int.tryParse('${o['k']}') ?? 0) <= most)
        o,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = context.lang;
    final fmt = context.fmt;
    final p = draft.p;
    final pid = draft.providerId;
    final data = ref.watch(bookingDataProvider);
    final cleany = Catalog.isCleany(pid);
    final company = data == null
        ? ''
        : fmt.l(data.catalog.companyById(pid).name);
    // The server's estimate (cleaning): its team and the company's limit.
    final when = data == null ? null : whenOf(data, p, pid);
    final price = data != null && familyOf(p) == 'cleaning'
        ? data.repo.price(p, pid, day: when?.day, window: when?.window).price
        : null;
    final most = price?.maxCleaners ?? BK.maxWorkers;
    final workers = '${BK.get(p, 'workers') ?? 'auto'}';
    final chosen = int.tryParse(workers);
    if (chosen != null && most != null && chosen > most) {
      // More than this company sends: back to its own choice.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (BK.get(draft.p, 'workers') == workers) {
          draft.setP('workers', 'auto');
        }
      });
    }
    final suggested = workers == 'auto' && price != null && price.cleaners > 0
        ? BK.forCompany(l.bfWorkersRec(price.cleaners), company, cleany: cleany)
        : null;
    return BfSection.stack(
      gap: 8,
      children: [
        BfLabel(
          label('workers'),
          req: false,
          sub: suggested ?? label('workers', 'hint'),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final o in choices(BK.opts('workers'), most))
              BfChip(
                on: workers == o['k'],
                icon: o['k'] == 'auto' ? AppIcon.sparkle : null,
                label: o['k'] == 'auto'
                    ? BK.forCompany(BK.L(o, lang), company, cleany: cleany)
                    : BK.L(o, lang),
                onTap: () => draft.setP('workers', o['k']),
              ),
          ],
        ),
      ],
    );
  }
}
