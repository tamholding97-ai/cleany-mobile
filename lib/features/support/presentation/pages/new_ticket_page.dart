import '../../../../app/providers/api_mode_provider.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/photo_picker.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/toast.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../profile/domain/entities/account_entities.dart';
import '../../../profile/presentation/providers/account_providers.dart';
import '../../../profile/presentation/widgets/booking_text.dart';
import '../../../profile/presentation/widgets/profile_parts.dart';
import '../../data/support_catalog.dart';
import '../providers/support_providers.dart';
import '../widgets/support_unavailable.dart';

/// A valid Qatar mobile: 8 digits starting 3, 5, 6 or 7.
bool isQatarMobile(String input) {
  final d = latinDigits(input).replaceAll(RegExp(r'\D'), '');
  return d.length == 8 && RegExp('^[3567]').hasMatch(d);
}

/// The prototype's `NewTicket`.
class NewTicketPage extends ConsumerStatefulWidget {
  const NewTicketPage({super.key, this.bookingId});

  final String? bookingId;

  @override
  ConsumerState<NewTicketPage> createState() => _NewTicketPageState();
}

class _NewTicketPageState extends ConsumerState<NewTicketPage> {
  final _desc = TextEditingController();
  final _phone = TextEditingController();
  bool _phoneFilled = false;
  bool _picked = false;
  String? _bookingId;
  String? _type;
  List<String> _photos = const [];
  Map<String, String> _fe = const {};
  bool _busy = false;

  @override
  void dispose() {
    _desc.dispose();
    _phone.dispose();
    super.dispose();
  }

  String? _selected(List<AccountBooking> recent) =>
      _picked ? _bookingId : widget.bookingId ?? recent.firstOrNull?.id;

  Future<void> _submit(List<AccountBooking> recent) async {
    final l = context.l10n;
    final f = <String, String>{
      if (_type == null) 'type': l.errType,
      if (_desc.text.trim().length < 10) 'desc': l.errShort,
      if (!isQatarMobile(_phone.text)) 'phone': l.errPhone,
    };
    setState(() => _fe = f);
    if (f.isNotEmpty) return;
    setState(() => _busy = true);
    final r = await ref
        .read(supportStoreProvider.notifier)
        .create(
          bookingId: _selected(recent),
          type: _type!,
          description: _desc.text,
          photos: _photos,
          contactPhone: _phone.text,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    r.when(
      success: (t) {
        AppToast.show(l.requestSent);
        context.replaceTo(AppRoutes.ticketOf(t.id));
      },
      error: (_) => setState(() => _fe = {'form': l.errGeneric}),
    );
  }

  @override
  Widget build(BuildContext context) {
    // No requests or ratings on the API yet.
    if (ref.watch(useApiProvider)) {
      return const SupportUnavailablePage();
    }
    final l = context.l10n;
    final fmt = context.fmt;
    final phone = ref.watch(currentUserProvider).value?.phone;
    if (!_phoneFilled && phone != null) {
      _phoneFilled = true;
      _phone.text = phone.replaceFirst(RegExp(r'^\+974\s*'), '');
    }
    final all = ref.watch(accountBookingsProvider).value ?? const [];
    final recent = ([
      ...all,
    ]..sort((a, b) => b.start.compareTo(a.start))).take(4).toList();
    final selected = _selected(recent);
    void pick(String? id) => setState(() {
      _picked = true;
      _bookingId = id;
    });
    return Screen(
      children: [
        AppNavBar(title: l.newRequest, titleAlways: true),
        AppScroll(
          children: [
            GapColumn(
              gap: 20,
              padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
              children: [
                Field(
                  label: l.aboutBooking,
                  child: ChipsRow(
                    children: [
                      for (final b in recent)
                        AppChip(
                          label:
                              '${b.visitShort(fmt)} · ${fmt.dayMonth(b.start)}',
                          on: selected == b.id,
                          onTap: () => pick(b.id),
                        ),
                      AppChip(
                        label: l.notBooking,
                        on: selected == null,
                        onTap: () => pick(null),
                      ),
                    ],
                  ),
                ),
                Field(
                  label: l.whatHappened,
                  error: _fe['type'],
                  child: _TypeGrid(
                    value: _type,
                    onChanged: (v) => setState(() => _type = v),
                  ),
                ),
                Field(
                  label: l.tellUsMore,
                  error: _fe['desc'],
                  child: AppTextArea(
                    controller: _desc,
                    rows: 4,
                    placeholder: l.tellUsMorePh,
                    error: _fe['desc'] != null,
                  ),
                ),
                Field(
                  label: l.issuePhotos,
                  optional: true,
                  child: PhotoPicker(
                    value: _photos,
                    onChanged: (v) => setState(() => _photos = v),
                  ),
                ),
                Field(
                  label: l.contactNumber,
                  error: _fe['phone'],
                  hint: _fe['phone'] != null ? null : l.contactNumberSupport,
                  child: AppTextInput(
                    controller: _phone,
                    prefix: '+974',
                    placeholder: '5512 3456',
                    keyboardType: TextInputType.phone,
                    autofillHints: const [
                      AutofillHints.telephoneNumberNational,
                    ],
                    error: _fe['phone'] != null,
                  ),
                ),
                if (_fe['form'] != null) FormError(message: _fe['form']),
                Note(icon: AppIcon.info, text: l.requestNote),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
        BottomBar(
          children: [
            Expanded(
              child: AppButton(
                block: true,
                variant: ButtonVariant.ink,
                loading: _busy,
                label: l.sendRequest,
                onPressed: () => _submit(recent),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// `.type-grid`: three equal columns, each row as tall as its tallest tile.
class _TypeGrid extends StatelessWidget {
  const _TypeGrid({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var r = 0; r < ticketTypes.length; r += 3) ...[
        if (r > 0) Gaps.y8,
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var c = 0; c < 3; c++) ...[
                if (c > 0) Gaps.x8,
                Expanded(
                  child: r + c < ticketTypes.length
                      ? _TypeTile(
                          type: ticketTypes[r + c],
                          on: value == ticketTypes[r + c].id,
                          onTap: () => onChanged(ticketTypes[r + c].id),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}

/// `.type-tile`.
class _TypeTile extends StatelessWidget {
  const _TypeTile({required this.type, required this.on, required this.onTap});

  final TicketType type;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      constraints: const BoxConstraints(minHeight: 90),
      // 14 and 6 in the CSS; the border here takes 1 of each.
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
      decoration: BoxDecoration(
        color: on ? CustomColors.ink : CustomColors.card,
        border: Border.all(
          color: on ? const Color(0x00000000) : CustomColors.line2,
        ),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Ic(
            AppIcon.fromName(type.icon) ?? AppIcon.chat,
            size: 24,
            color: on ? CustomColors.gold : CustomColors.goldInk,
          ),
          Gaps.y6,
          Text(
            context.fmt.l(type.name),
            textAlign: TextAlign.center,
            style: context.type.bodyFont(
              size: 12.5,
              weight: 600,
              height: 1.25,
              color: on ? CustomColors.paper : CustomColors.ink2,
            ),
          ),
        ],
      ),
    ),
  );
}
