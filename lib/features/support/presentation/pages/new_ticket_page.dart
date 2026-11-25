import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shop/presentation/viewmodels/shop_store.dart';
import '../../../../core/constants/app_constants.dart';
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
import '../../../../core/widgets/load_failed.dart';
import '../../../../core/widgets/photo_picker.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/toast.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../profile/domain/entities/account_entities.dart';
import '../../../profile/presentation/providers/account_providers.dart';
import '../../../profile/presentation/widgets/booking_text.dart';
import '../../../profile/presentation/widgets/profile_parts.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/utils/qatar_phone.dart';
import '../../domain/entities/support_entities.dart';
import '../providers/support_providers.dart';

/// The prototype's `NewTicket`.
class NewTicketPage extends ConsumerStatefulWidget {
  const NewTicketPage({super.key, this.bookingId, this.shopOrderId});

  final String? bookingId;

  /// Opened from a Cleany Mart order ("Help with this order").
  final String? shopOrderId;

  @override
  ConsumerState<NewTicketPage> createState() => _NewTicketPageState();
}

class _NewTicketPageState extends ConsumerState<NewTicketPage> {
  final _desc = TextEditingController();
  final _phone = TextEditingController();
  bool _phoneFilled = false;
  bool _picked = false;
  String? _bookingId;
  String? _shopOrderId;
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

  /// The booking it's about: only one the customer picked (or the one it
  /// was opened from); none preselected (QA B #11: SR-1002 "The app" got
  /// linked to the first booking).
  String? _selected(List<AccountBooking> recent) =>
      _picked ? _bookingId : widget.bookingId;

  Future<void> _submit(
    List<AccountBooking> recent, {
    required bool aboutBooking,
    bool aboutShopOrder = false,
  }) async {
    final l = context.l10n;
    final shopOrder = _shopOrderId ?? widget.shopOrderId;
    final f = <String, String>{
      if (_type == null) 'type': l.errType,
      // The API needs the order with a request about one (`shop_order`).
      if (aboutShopOrder && shopOrder == null) 'shopOrder': l.srChooseOrder,
      // The API's `limits.description` (5–2000 today).
      if (_desc.text.trim().length < (_limits.descriptionMin ?? 1))
        'desc': l.errShort,
      // Optional (the spec): checked only when given.
      if (_phone.text.trim().isNotEmpty && !isQatarMobile(_phone.text))
        'phone': l.errPhone,
    };
    setState(() => _fe = f);
    if (f.isNotEmpty) return;
    setState(() => _busy = true);
    final r = await ref
        .read(supportStoreProvider.notifier)
        .create(
          // Only for a type about a booking (`requestTypes[].aboutBooking`).
          bookingId: aboutBooking ? _selected(recent) : null,
          shopOrderId: aboutShopOrder ? shopOrder : null,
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
      // The server's own reason, in the app's words when it has them.
      error: (e) => setState(
        () => _fe = {'form': localizedAppMessage(context, e.message)},
      ),
    );
  }

  /// The API's limits (`GET /support`).
  SupportLimits get _limits =>
      ref.read(supportLimitsProvider).value ?? const SupportLimits();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final limits =
        ref.watch(supportLimitsProvider).value ?? const SupportLimits();
    final typesAsync = ref.watch(supportRequestTypesProvider);
    final types = typesAsync.value ?? const [];
    // The types come from the API: offline, the shared error with Retry
    // instead of an empty question; a shimmer while they load.
    final typesFailed = types.isEmpty ? failureOf([typesAsync]) : null;
    final phone = ref.watch(currentUserProvider).value?.phone;
    if (!_phoneFilled && phone != null) {
      _phoneFilled = true;
      _phone.text = qatarLocalDigits(phone);
    }
    final all = ref.watch(accountBookingsProvider).value ?? const [];
    final recent = supportBookingChoices(all, DateTime.now());
    final selected = _selected(recent);
    final aboutBooking =
        types.where((x) => x.key == _type).firstOrNull?.aboutBooking ?? false;
    // Opened from a shop order: the type about one, chosen.
    if (_type == null && widget.shopOrderId != null) {
      final t = types.where((x) => x.aboutShopOrder).firstOrNull;
      if (t != null) _type = t.key;
    }
    final aboutShopOrder =
        types.where((x) => x.key == _type).firstOrNull?.aboutShopOrder ?? false;
    final shopOrders = [...?ref.watch(shopStoreProvider).value?.orders]
        .take(6)
        .toList();
    final shopOrder = _shopOrderId ?? widget.shopOrderId;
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
                  label: l.whatHappened,
                  required: true,
                  error: _fe['type'],
                  child: typesFailed != null
                      ? LoadFailed(error: typesFailed, padding: EdgeInsets.zero)
                      : types.isEmpty && typesAsync.isLoading
                      ? const SkeletonArea(
                          child: SkeletonChips(
                            widths: [104, 104, 104],
                            height: 72,
                            padding: EdgeInsets.zero,
                          ),
                        )
                      : _TypeGrid(
                          types: types,
                          value: _type,
                          onChanged: (v) => setState(() => _type = v),
                        ),
                ),
                // Which Cleany Mart order: needed for a type about one.
                if (aboutShopOrder)
                  Field(
                    label: l.srAboutOrder,
                    required: true,
                    error: _fe['shopOrder'],
                    child: shopOrders.isEmpty
                        ? Text(l.srNoOrders, style: context.type.small)
                        : ChipsRow(
                            children: [
                              for (final o in shopOrders)
                                AppChip(
                                  label: o.ref,
                                  on: shopOrder == o.id,
                                  onTap: () => setState(() {
                                    _shopOrderId = o.id;
                                    _fe = {..._fe}..remove('shopOrder');
                                  }),
                                ),
                            ],
                          ),
                  ),
                // Which booking: only for a type about one.
                if (aboutBooking)
                  Field(
                    label: l.aboutBooking,
                    child: ChipsRow(
                      children: [
                        for (final b in recent)
                          AppChip(
                            // Two alike (same service, same day): the ref
                            // tells them apart (QA r5).
                            label: [
                              '${b.visitShort(fmt)} · ${fmt.dayMonth(b.start)}',
                              if (recent
                                      .where(
                                        (x) =>
                                            x.visitShort(fmt) ==
                                                b.visitShort(fmt) &&
                                            fmt.dayMonth(x.start) ==
                                                fmt.dayMonth(b.start),
                                      )
                                      .length >
                                  1)
                                b.ref,
                            ].join(' · '),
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
                  label: l.tellUsMore,
                  required: true,
                  error: _fe['desc'],
                  child: AppTextArea(
                    controller: _desc,
                    rows: 4,
                    maxLength: limits.descriptionMax,
                    placeholder: l.tellUsMorePh,
                    error: _fe['desc'] != null,
                  ),
                ),
                Field(
                  label: l.issuePhotos,
                  optional: true,
                  child: PhotoPicker(
                    // The server's count, never more than the owner's 4.
                    max: math.min(
                      limits.photos ?? AppConstants.maxPhotos,
                      AppConstants.maxPhotos,
                    ),
                    value: _photos,
                    onChanged: (v) => setState(() => _photos = v),
                  ),
                ),
                Field(
                  label: l.contactNumber,
                  optional: true,
                  error: _fe['phone'],
                  hint: _fe['phone'] != null ? null : l.contactNumberSupport,
                  child: AppTextInput(
                    controller: _phone,
                    prefix: '+974',
                    placeholder: l.mobilePh,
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
                onPressed: () => _submit(
                  recent,
                  aboutBooking: aboutBooking,
                  aboutShopOrder: aboutShopOrder,
                ),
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
  const _TypeGrid({
    required this.types,
    required this.value,
    required this.onChanged,
  });

  final List<SupportRequestType> types;
  final String? value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var r = 0; r < types.length; r += 3) ...[
        if (r > 0) Gaps.y8,
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var c = 0; c < 3; c++) ...[
                if (c > 0) Gaps.x8,
                Expanded(
                  child: r + c < types.length
                      ? _TypeTile(
                          type: types[r + c],
                          on: value == types[r + c].key,
                          onTap: () => onChanged(types[r + c].key),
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

  final SupportRequestType type;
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

/// The visits a support request is most likely about, up to 4: active ones
/// first, then today's, then completed in the last two weeks, then the
/// next upcoming; never cancelled ones (QA r4).
List<AccountBooking> supportBookingChoices(
  List<AccountBooking> all,
  DateTime now,
) {
  const closed = {'cancelled', 'unable', 'declined', 'quote_declined'};
  const active = {'in_progress', 'on_the_way', 'arrived'};
  bool sameDay(DateTime d) =>
      d.year == now.year && d.month == now.month && d.day == now.day;
  int rank(AccountBooking b) {
    if (active.contains(b.status)) return 0;
    if (sameDay(b.start)) return 1;
    if (b.status == 'completed' &&
        now.difference(b.start) <= const Duration(days: 14)) {
      return 2;
    }
    if (b.start.isAfter(now)) return 3;
    return 4;
  }

  final list =
      [
        for (final b in all)
          if (!closed.contains(b.status)) b,
      ]..sort((a, b) {
        final r = rank(a).compareTo(rank(b));
        if (r != 0) return r;
        // Nearest to now first.
        return a.start
            .difference(now)
            .abs()
            .compareTo(b.start.difference(now).abs());
      });
  return list.take(4).toList();
}
