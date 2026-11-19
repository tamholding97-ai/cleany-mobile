import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../app/providers/payment_methods_provider.dart';

import 'package:go_router/go_router.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/toast.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../legal/presentation/providers/legal_providers.dart';
import '../../../legal/presentation/widgets/legal_sheet.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_areas.dart';
import '../../domain/kit/booking_kit.dart';
import '../../domain/repositories/booking_repository.dart';
import '../../domain/services/booking_engine.dart' show visitNotesTooLong;
import '../providers/booking_providers.dart';
import '../widgets/booking_sheets.dart';
import '../widgets/form_parts.dart';
import '../widgets/visit_text.dart';
import 'pay_later_page.dart';

const _stepRoutes = [
  AppRoutes.bookCustomer,
  AppRoutes.bookService,
  AppRoutes.bookProperty,
  AppRoutes.bookSchedule,
  AppRoutes.bookExtras,
  AppRoutes.bookReview,
];

const _payIcon = {
  'cash': AppIcon.cash,
  'card': AppIcon.card,
  'online': AppIcon.lock,
};

/// `nav.reset([home, target])`: a fresh stack with Home under [path].
void resetUnderHome(BuildContext context, String path) {
  final r = GoRouter.of(context);
  NavRequest.fadeNext();
  r.go(AppRoutes.homeTab);
  WidgetsBinding.instance.addPostFrameCallback((_) {
    NavRequest.fadeNext();
    r.push(path);
  });
}

/// Step 06: review and confirm.
class BookReviewPage extends ConsumerStatefulWidget {
  const BookReviewPage({super.key});

  @override
  ConsumerState<BookReviewPage> createState() => _BookReviewPageState();
}

class _BookReviewPageState extends ConsumerState<BookReviewPage> {
  Map<String, String> _errs = const {};
  var _busy = false;
  String? _err;

  BookingDraft get _d => ref.read(bookingDraftProvider);

  void _edit(int i) => context.popToPath(_stepRoutes[i]);

  void _openCard(num? total) {
    final online =
        ref.read(bookingDataProvider)?.repo.supportsOnlinePayment ?? true;
    context.pushTo(
      AppRoutes.payLater,
      extra: PayLaterArgs(
        total: total,
        current: _d.payLater,
        methods: online ? payLaterMethods : const ['card_on_site'],
        onPick: (m) {
          _d.setP('payment', 'card');
          _d.update((x) => x.payLater = m);
        },
      ),
    );
  }

  /// The photos and videos going up after the request is made.
  ({int index, int count, double progress})? _upload;
  var _uploadFailed = 0;

  String? _uploadNote(BuildContext context) {
    final u = _upload;
    if (!_busy || u == null || u.count == 0) return null;
    return context.l10n.bfUploading(
      u.index + 1,
      u.count,
      (u.progress.clamp(0, 1) * 100).round(),
    );
  }

  void _onUpload(int index, int count, double progress) {
    if (!mounted) return;
    if (progress < 0) _uploadFailed++;
    setState(() => _upload = (index: index, count: count, progress: progress));
  }

  /// The Terms version this step's consent shows (API mode), sent as
  /// `termsVersion`; null when it can't be read.
  Future<int?> _termsVersion() async {
    if (!ref.read(useApiProvider)) return null;
    final r = await ref.read(legalRepositoryProvider).document('terms');
    return r.dataOrNull?.version;
  }

  void _success(String id) {
    // The booking's page lists what didn't go up, why, and Send again.
    if (_uploadFailed > 0) {
      AppToast.show(
        context.l10n.bfUploadFailed(_uploadFailed),
        icon: AppIcon.warning,
      );
    }
    final p = _d.p;
    // The next-free-times pop-up reads these.
    final owner = ref.read(activityOwnerProvider);
    final store = ref.read(activityStoreProvider);
    final types = BK.typesIn(p);
    store.write(
      owner,
      store
          .read(owner)
          .copyWith(
            bookedAt: DateTime.now(),
            lastBookedCategory: BK.get(p, 'category') as String?,
            lastBookedType: types.isEmpty ? null : types.first,
          ),
    );
    ref.invalidate(catalogActivityProvider);
    closeAllSheets(context);
    resetUnderHome(context, AppRoutes.bookSentOf(id));
  }

  /// The map pin (`lat,lng`) the form placed, if any.
  static (double, double)? _pin(Object? map) {
    final m = RegExp(r'^\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*$')
        .firstMatch('${map ?? ''}');
    return m == null ? null : (double.parse(m[1]!), double.parse(m[2]!));
  }

  /// "Save this address": the new address goes to the account with what
  /// the customer gave (nothing of the app's own). The id, or the reason
  /// it couldn't be saved.
  Future<({String? id, AppException? error})> _saveNewAddress() async {
    final d = _d;
    if (d.addrMode != 'new' || !d.saveAddr) return (id: null, error: null);
    final loc = d.p['location'] as Map;
    final pt = '${BK.get(d.p, 'property_type') ?? ''}';
    String text(Object? v) => '${v ?? ''}'.trim();
    final r = await ref
        .read(addressRepositoryProvider)
        .save(
          SavedAddress(
            kind: '',
            label: text(loc['building_name']),
            propertyType: BK.opt('property_type', pt) != null ? pt : '',
            lat: _pin(loc['map'])?.$1,
            lng: _pin(loc['map'])?.$2,
            area: areaToApp(loc['area'] as String?) ?? text(loc['area']),
            zone: text(loc['zone']),
            street: text(loc['street']),
            building: text(loc['building_number']),
            buildingName: text(loc['building_name']),
            unit: text(loc['unit']),
          ),
        );
    return (id: r.dataOrNull, error: r.errorOrNull);
  }

  void _onSendError(AppException x) {
    final l = context.l10n;
    setState(() => _busy = false);
    // Offline or too slow: say so, on screen; the answers stay (QA B #3).
    if (x is NoInternetException || x is NetworkTimeoutException) {
      final m = localizedAppMessage(context, x.message);
      AppToast.show(m, icon: AppIcon.warning);
      setState(() => _err = m);
      return;
    }
    if (x.errorCode == 'slot_taken') {
      AppToast.show(l.bfESlotTaken, icon: AppIcon.warning);
      context.popToPath(AppRoutes.bookSchedule);
      return;
    }
    if (x is ValidationException) {
      final p = _d.p;
      final steps = BK.stepKeys();
      // The server names its own keys ("Size", "Contact.name"): the
      // form's step that has that field, with the server's reason.
      final keys = {
        for (final k in x.fieldErrors.keys) formFieldOfApiKey(k) ?? k,
      };
      final bad = steps.indexWhere(
        (k) => BK.fields(k, p).any((f) => keys.contains(f.k)),
      );
      if (bad >= 0 && bad < 5) {
        final why = x.fieldErrors.values.expand((v) => v).firstOrNull;
        if (why != null) {
          AppToast.show(
            localizedAppMessage(context, why),
            icon: AppIcon.warning,
          );
        }
        _edit(bad);
        return;
      }
    }
    final k = 'bf_e_${x.errorCode}';
    final s = context.t(k);
    // Otherwise the server's own message (in the app's language).
    setState(
      () => _err = s != k
          ? s
          : x.message.startsWith('t:') || x.errorCode == null
          ? l.errGeneric
          : localizedAppMessage(context, x.message),
    );
  }

  Future<void> _send(BookingRepository repo, bool payNow) async {
    if (_busy) return;
    final l = context.l10n;
    setState(() => _err = null);
    final d = _d;
    final p = d.p;
    final pid = d.providerId;
    final all = BK.validateAll(p, ref.read(bookingClockProvider)());
    final keys = BK.stepKeys();
    final firstBad = keys.indexWhere(all.containsKey);
    if (firstBad >= 0) {
      Haptics.tap();
      AppToast.show(l.bfErrFix, icon: AppIcon.warning);
      if (keys[firstBad] == 'review') {
        setState(() => _errs = all['review']!);
      } else {
        _edit(firstBad);
      }
      return;
    }
    // With a saved address the access notes travel with the instructions:
    // together they must fit the server's limit.
    final saved = d.addrMode == 'saved' || (d.addrMode == 'new' && d.saveAddr);
    final savedNotes = d.addrMode == 'saved' && d.addressId != null
        ? ref.read(addressRepositoryProvider).get(d.addressId!)?.accessNotes
        : null;
    if (visitNotesTooLong(p, savedAddress: saved, savedNotes: savedNotes)) {
      Haptics.tap();
      setState(() => _err = l.bfNotesTooLong(BK.limit('instructions') ?? 0));
      return;
    }
    setState(() => _busy = true);
    final newAddr = d.addrMode == 'saved'
        ? (id: null, error: null)
        : await _saveNewAddress();
    if (!mounted) return;
    // Couldn't save the address: say why (the field's own reason when the
    // server named one) instead of going on silently.
    if (newAddr.error case final e?) {
      final field = e is ValidationException
          ? e.fieldErrors.values.expand((x) => x).firstOrNull
          : null;
      setState(() {
        _busy = false;
        _err = localizedAppMessage(context, field ?? e.message);
      });
      return;
    }
    final savedNew = newAddr.id;
    if (savedNew != null && d.addrMode == 'new') {
      d.update((x) {
        x.addressId = savedNew;
        x.addrMode = 'saved';
      });
    }
    if (ref.read(cashOnlyProvider) && BK.get(p, 'payment') != 'cash') {
      d.setP('payment', 'cash');
    }
    final terms = await _termsVersion();
    if (!mounted) return;
    _upload = null;
    _uploadFailed = 0;
    final opts = SubmitOptions(
      providerId: pid,
      addressId: d.addrMode == 'saved' ? d.addressId : null,
      attachments: d.attachments,
      payLater: d.payLater,
      idem: d.idem,
      termsVersion: terms,
      onUpload: _onUpload,
      savedAccessNotes: savedNotes,
    );
    final payload = {...p, 'lang': context.lang};
    if (payNow) {
      final ck = await repo.checkout(payload, pid);
      if (!mounted) return;
      await ck.when<Future<void>>(
        error: (e) async => _onSendError(e),
        success: (co) async {
          setState(() => _busy = false);
          await _openPayment(repo, co, payload, opts);
        },
      );
      return;
    }
    final r = await repo.submit(payload, opts);
    if (!mounted) return;
    r.when(success: _success, error: _onSendError);
  }

  Future<void> _openPayment(
    BookingRepository repo,
    FormCheckout co,
    BookingPayload payload,
    SubmitOptions opts,
  ) => showSheet<void>(
    context,
    label: context.l10n.securePayment,
    builder: (ctx, close) => BookingPaymentSheet(
      total: co.price.total,
      customerName: ref.read(currentUserProvider).value?.name ?? '',
      close: close,
      authorize: (card) => repo.payOnline(co.id, card),
      verify: () => repo.verifyPayment(co.id),
      onDone: () async {
        final r = await repo.submit(
          payload,
          SubmitOptions(
            providerId: opts.providerId,
            addressId: opts.addressId,
            attachments: opts.attachments,
            payLater: opts.payLater,
            idem: opts.idem,
            termsVersion: opts.termsVersion,
            onUpload: opts.onUpload,
            savedAccessNotes: opts.savedAccessNotes,
            checkoutId: co.id,
          ),
        );
        return r.when(
          success: (id) {
            Future<void>.delayed(const Duration(milliseconds: 650), () {
              if (mounted) _success(id);
            });
            return null;
          },
          error: (e) => e,
        );
      },
      onFail: (_) {
        close();
        AppToast.show(context.l10n.bfESlotTaken, icon: AppIcon.warning);
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(bookingDataProvider);
    final d = ref.watch(bookingDraftProvider);
    if (data == null) return const FormShellSkeleton(n: 6);
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) => _build(context, data, d),
    );
  }

  Widget _build(BuildContext context, BookingData data, BookingDraft d) {
    final l = context.l10n;
    final lang = context.lang;
    final type = context.type;
    final fmt = context.fmt;
    final p = d.p;
    final pid = d.providerId;
    final co = data.catalog.companyById(pid);
    final fam = familyOf(p);
    final rows = answerRows(context, p, d.attachments, fmt.l(co.name));
    final when = whenOf(data, p, pid);
    final pr = data.repo.price(p, pid, day: when?.day, window: when?.window);
    final est = fam == 'cleaning' ? BK.estimate(p) : null;
    final canEstimate = est != null && est.quote == null;
    final pricing = canEstimate
        ? (BK.get(p, 'pricing') == 'quote' ? 'quote' : 'estimate')
        : 'quote';
    final freq = BK.get(p, 'frequency');
    // Against the API the frequency is the customer's wish: one visit is
    // booked and the company arranges any repeats (guide C81).
    final wish = ref.watch(useApiProvider);
    final repeats = freq != null && freq != 'once';
    final recurring = repeats && !wish;
    // Cash only for now against the API (the owner's decision).
    final cashOnly = ref.watch(cashOnlyProvider);
    final payment = cashOnly ? 'cash' : '${BK.get(p, 'payment') ?? 'cash'}';
    final business = BK.get(p, 'customer_type') == 'business';
    final payNow = pricing == 'estimate' && payment == 'online';
    final consent = BK.get(p, 'consent') == true;
    final cleany = Catalog.isCleany(pid);
    // Cleared once ticked (QA B #4: it stayed until the next submit).
    final consentErr = _errs['consent'] != null && !consent
        ? context.t('bf_e_${_errs['consent']}')
        : null;
    final price = pr.price;
    String step(int i) => BK.L(BK.steps[i], lang);
    final total = pricing == 'estimate' && price != null ? price.total : null;
    return FormShell(
      n: 6,
      busy: _busy,
      busyNote: _uploadNote(context),
      variant: ButtonVariant.gold,
      nextIcon: payNow ? AppIcon.lock : AppIcon.check,
      nextLabel: payNow ? l.bfSendPay : l.bfSend,
      onNext: () => _send(data.repo, payNow),
      children: [
        _SumCard(
          n: 1,
          title: step(0),
          onEdit: () => _edit(0),
          rows: rows['customer']!,
        ),
        _SumCard(
          n: 2,
          title: step(1),
          onEdit: () => _edit(1),
          rows: rows['service']!,
          footer: cleany
              ? null
              : _SumFooter(
                  child: Row(
                    children: [
                      CoMark(
                        mark: co.mark,
                        color: Color(co.color),
                        color2: Color(co.color2),
                        logo: co.logo,
                        size: 22,
                      ),
                      Gaps.x8,
                      Text(
                        fmt.l(co.name),
                        style: type.bodyFont(
                          size: 13,
                          weight: 600,
                          height: type.baseHeight,
                          color: CustomColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        _SumCard(
          n: 3,
          title: step(2),
          onEdit: () => _edit(2),
          rows: rows['property']!,
        ),
        _SumCard(
          n: 4,
          title: step(3),
          onEdit: () => _edit(3),
          rows: rows['schedule']!,
        ),
        _SumCard(
          n: 5,
          title: step(4),
          onEdit: () => _edit(4),
          rows: rows['extras']!,
          footer: d.attachments.isEmpty
              ? null
              : _SumFooter(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final a in d.attachments) _Thumb(attachment: a),
                    ],
                  ),
                ),
        ),
        BfCard(
          gap: 0,
          children: [
            BfLabel(BK.fieldLabel('pricing', lang, fam)),
            if (canEstimate) ...[
              for (final o in BK.opts('pricing')) ...[
                if (o != BK.opts('pricing').first) Gaps.y8,
                RadioCard(
                  on: pricing == o['k'],
                  onTap: () => d.setP('pricing', o['k']),
                  icon: o['k'] == 'estimate'
                      ? AppIcon.checkCircle
                      : AppIcon.invoice,
                  title: BK.L(o, lang),
                  // The booked company's, not "Cleany confirms…" (QA).
                  sub: BK.forCompany(
                    BK.L(o, lang, 'sub'),
                    fmt.l(co.name),
                    cleany: Catalog.isCleany(co.id),
                  ),
                ),
              ],
              if (pricing == 'estimate' && price != null)
                _Estimate(
                  price: price,
                  recurring: recurring,
                  company: fmt.l(co.name),
                )
              else
                Note(
                  icon: AppIcon.invoice,
                  tone: NoteTone.gold,
                  // What the inspection costs, from the API (C160).
                  text: [
                    l.bfQuoteReasonChosen,
                    ?inspectionLabel(context, catalogSiteVisitFee(context)),
                  ].join(' · '),
                ),
            ] else
              Note(
                icon: AppIcon.invoice,
                tone: NoteTone.gold,
                text: est != null && est.quote == 'mixed'
                    ? BK.text('quote_mixed', lang)
                    : est != null && est.quote == 'big'
                    ? BK.text('quote_big', lang)
                    : BK.text('quote_only', lang),
              ),
            if (repeats)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text.rich(
                  TextSpan(
                    children: [
                      const WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Ic(
                          AppIcon.repeat,
                          size: 12.5,
                          color: CustomColors.ink3,
                        ),
                      ),
                      TextSpan(
                        text: wish
                            ? ' ${l.bfFreqWish(BK.optLabel('frequency', freq, lang))}'
                                  ' · ${l.bfFreqWishNote(fmt.l(co.name))}'
                            : ' ${l.bfRepeats(BK.optLabel('frequency', freq, lang))}'
                                  ' · ${l.bfRecurringNote(fmt.l(co.name))}',
                      ),
                    ],
                  ),
                  style: type.tiny.copyWith(color: CustomColors.ink3),
                ),
              ),
          ],
        ),
        BfSection.stack(
          gap: 10,
          children: [
            BfLabel(BK.fieldLabel('payment', lang, fam)),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, o) in [
                    for (final o in BK.opts('payment'))
                      if (cashOnly
                          ? o['k'] == 'cash'
                          : (o['k'] != 'online' ||
                                data.repo.supportsOnlinePayment))
                        o,
                  ].indexed) ...[
                    if (i > 0) Gaps.x8,
                    Expanded(
                      child: _PayMode(
                        icon: _payIcon[o['k']] ?? AppIcon.cash,
                        title: BK.L(o, lang),
                        on: payment == o['k'],
                        onTap: () => o['k'] == 'card'
                            ? _openCard(total)
                            : d.setP('payment', o['k']),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            _PayChosen(
              icon: payment == 'card'
                  ? (d.payLater == 'pay_link' ? AppIcon.link : AppIcon.card)
                  : _payIcon[payment] ?? AppIcon.cash,
              title: payment == 'card' ? laterLabel(context, d.payLater) : null,
              sub: payment == 'card'
                  ? l.bfPayCardHow
                  : payment == 'online'
                  ? (pricing == 'estimate'
                        ? l.bfPayOnlineNow
                        : l.bfPayOnlineQuote)
                  : pricing == 'estimate' && price != null
                  ? l.bfPayCashB(fmt.money(price.total, exact: true))
                  : l.bfPayCashQuote,
              action: payment == 'card' ? l.plChange : null,
              onTap: payment == 'card' ? () => _openCard(total) : null,
            ),
          ],
        ),
        if (business)
          BfSection(
            child: Field(
              label: BK.fieldLabel('tax_number', lang, fam),
              optional: true,
              // "No VAT applies" only when the server's rate is 0.
              hint: BK.vatPct == 0
                  ? '${BK.fieldLabel('tax_number', lang, fam, null, 'hint')} · '
                        '${BK.text('vat_none', lang)}'
                  : BK.fieldLabel('tax_number', lang, fam, null, 'hint'),
              child: BoundInput(
                ltr: true,
                value: '${BK.get(p, 'tax_number') ?? ''}',
                onChanged: (v) => d.setP(
                  'tax_number',
                  v.length > 40 ? v.substring(0, 40) : v,
                ),
              ),
            ),
          ),
        Note(
          icon: cleany ? AppIcon.calendar : AppIcon.calCheck,
          tone: NoteTone.ok,
          // The server's hours and fee (`booking.policy`); without them
          // the words that don't name any.
          text: () {
            final pol = data.catalog.policy;
            if (cleany) {
              return pol.rescheduleMinHours != null
                  ? l.policyCleany(pol.rescheduleMinHours!)
                  : l.coChangesCleanyNoHours;
            }
            return pol.rescheduleMinHours != null &&
                    pol.freeCancelHours != null &&
                    pol.lateCancelFeePct != null
                ? l.coChangesPartner(
                    pol.rescheduleMinHours!,
                    pol.freeCancelHours!,
                    pol.lateCancelFeePct!,
                  )
                : l.coChangesPartnerNoHours;
          }(),
        ),
        _Consent(
          text: BK.fieldLabel('consent', lang, fam),
          on: consent,
          error: consentErr != null,
          onTap: () => d.setP('consent', !consent),
        ),
        Transform.translate(
          offset: const Offset(0, -6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                LinkButton(
                  label: l.bfTermsRead,
                  fontSize: 13,
                  onPressed: () => showLegalDocument(context, 'terms'),
                ),
                const SizedBox(width: 18),
                LinkButton(
                  label: l.bfPrivacyRead,
                  fontSize: 13,
                  onPressed: () => showLegalDocument(context, 'privacy'),
                ),
              ],
            ),
          ),
        ),
        if (consentErr != null) ErrLine(consentErr),
        if (_err != null) FormError(message: _err),
      ],
    );
  }
}

class _Estimate extends StatelessWidget {
  const _Estimate({
    required this.price,
    required this.recurring,
    required this.company,
  });

  final BookingPrice price;
  final bool recurring;

  /// The booking's company, for the server's `{company}` (est_note).
  final String company;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: CustomPaint(
        foregroundPainter: const _DashTop(),
        child: Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: BkLabelRow(
                  left: Text(BK.text('est_title', lang)),
                  right: BK.text(
                    price.cleaners > 1 ? 'est_team' : 'est_team_1',
                    lang,
                    {'h': price.hours, 'n': price.cleaners},
                  ),
                ),
              ),
              EstimateLines(price: price, recurring: recurring),
              TinyMuted(
                BK.text('est_note', lang, {'company': company}),
                margin: const EdgeInsets.only(top: 8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashTop extends CustomPainter {
  const _DashTop();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = CustomColors.line2
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, 0.5), Offset(x + 3, 0.5), p);
    }
  }

  @override
  bool shouldRepaint(covariant _DashTop oldDelegate) => false;
}

class _SumFooter extends StatelessWidget {
  const _SumFooter({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.only(top: 10),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: CustomColors.line)),
    ),
    child: child,
  );
}

/// `SumCard`: one step's answers with its Edit link.
class _SumCard extends StatelessWidget {
  const _SumCard({
    required this.n,
    required this.title,
    required this.onEdit,
    required this.rows,
    this.footer,
  });

  final int n;
  final String title;
  final VoidCallback onEdit;
  final List<AnswerRow> rows;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final body = type.bodyFont(
      size: 13.5,
      height: 1.4,
      color: CustomColors.ink3,
    );
    final value = body.weight(500).copyWith(color: CustomColors.ink);
    return FadeUp(
      duration: const Duration(milliseconds: 400),
      child: CssBox(
        color: CustomColors.card,
        radius: const BorderRadius.all(Radius.circular(22)),
        shadows: [...Shadows.sh1, const CssShadow.line(CustomColors.line)],
        padding: const EdgeInsets.fromLTRB(17, 15, 17, 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  n.toString().padLeft(2, '0'),
                  style: CustomTextStyles.tabular(
                    type.displayFont(
                      size: 15,
                      weight: 700,
                      height: type.baseHeight,
                      color: CustomColors.gold,
                    ),
                  ),
                ),
                Gaps.x10,
                Expanded(
                  child: Text(
                    title,
                    style: type.bodyFont(
                      size: type.baseSize,
                      weight: 600,
                      height: type.baseHeight,
                      color: CustomColors.ink,
                    ),
                  ),
                ),
                Gaps.x10,
                PressScale(
                  scale: 1,
                  haptic: false,
                  onTap: onEdit,
                  child: Padding(
                    // `.link-btn`'s own padding sets the head's height.
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Ic(
                          AppIcon.edit,
                          size: 15,
                          color: CustomColors.goldInk,
                        ),
                        Gaps.x4,
                        Text(
                          l.bfEdit,
                          style: type.linkBtn
                              .size(13)
                              .copyWith(color: CustomColors.goldInk),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Gaps.y6,
            for (final r in rows.where((x) => x.shown))
              Container(
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: CustomColors.line)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 85, child: Text(r.k, style: body)),
                    Gaps.x12,
                    Expanded(
                      flex: 125,
                      child: AnswerValue(row: r, style: value),
                    ),
                  ],
                ),
              ),
            ?footer,
          ],
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.attachment});

  final BookingAttachment attachment;

  @override
  Widget build(BuildContext context) {
    final video = attachment.kind == 'video';
    return CssBox(
      width: 46,
      height: 46,
      color: CustomColors.paper2,
      radius: const BorderRadius.all(Radius.circular(11)),
      clip: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (video)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: CssLinearGradient(
                  angle: 150,
                  colors: [Color(0xFF4A3824), Color(0xFF17120E)],
                  stops: [0, 1],
                ),
              ),
            )
          else if (attachment.path != null)
            Image.file(File(attachment.path!), fit: BoxFit.cover),
          if (video)
            const Center(
              child: Ic(AppIcon.play, size: 16, color: CustomColors.white),
            ),
        ],
      ),
    );
  }
}

/// `.pay-modes.three .pay-mode`.
class _PayMode extends StatelessWidget {
  const _PayMode({
    required this.icon,
    required this.title,
    required this.on,
    required this.onTap,
  });

  final AppIcon icon;
  final String title;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      button: true,
      child: PressScale(
        scale: 0.98,
        haptic: false,
        onTap: onTap,
        child: CssBox(
          color: on ? CustomColors.goldSoft : CustomColors.card,
          radius: const BorderRadius.all(Radius.circular(18)),
          shadows: [
            on
                ? const CssShadow.line(CustomColors.gold, 1.5)
                : const CssShadow.line(CustomColors.line2),
          ],
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CssBox(
                    width: 34,
                    height: 34,
                    color: on ? null : CustomColors.paper2,
                    gradient: on ? CustomColors.champBtn : null,
                    radius: const BorderRadius.all(Radius.circular(12)),
                    alignment: Alignment.center,
                    child: Ic(
                      icon,
                      size: 18,
                      color: on ? const Color(0xFF2A1E12) : CustomColors.ink2,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    title,
                    style: type.bodyFont(
                      size: 14.5,
                      weight: 650,
                      height: 1.2,
                      color: CustomColors.ink,
                    ),
                  ),
                ],
              ),
              PositionedDirectional(
                top: 0,
                end: 0,
                child: CssBox(
                  width: 18,
                  height: 18,
                  color: CustomColors.card,
                  radius: const BorderRadius.all(Radius.circular(9)),
                  shadows: [
                    on
                        ? const CssShadow.line(CustomColors.ink, 5.5)
                        : const CssShadow.line(CustomColors.line2, 1.5),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.pl-chosen`: how the customer pays, under the three choices.
class _PayChosen extends StatelessWidget {
  const _PayChosen({
    required this.icon,
    required this.sub,
    this.title,
    this.action,
    this.onTap,
  });

  final AppIcon icon;
  final String? title, action;
  final String sub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final card = CssBox(
      color: CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(20)),
      shadows: [...Shadows.sh1, const CssShadow.line(CustomColors.line)],
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 17),
      child: Row(
        children: [
          RowIc(
            gold: true,
            child: Ic(icon, size: 19, color: CustomColors.goldInk),
          ),
          Gaps.x14,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) Text(title!, style: type.rowTitle),
                RowSub(sub),
              ],
            ),
          ),
          if (action != null) ...[
            Gaps.x14,
            Text(
              action!,
              style: type.small
                  .weight(600)
                  .copyWith(color: CustomColors.goldInk),
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return card;
    return FadeUp(
      duration: const Duration(milliseconds: 350),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: card,
      ),
    );
  }
}

/// `.bf-consent`.
class _Consent extends StatelessWidget {
  const _Consent({
    required this.text,
    required this.on,
    required this.error,
    required this.onTap,
  });

  final String text;
  final bool on, error;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: on,
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: CssBox(
        color: on
            ? Color.lerp(CustomColors.card, CustomColors.goldSoft, 0.55)
            : CustomColors.card,
        radius: const BorderRadius.all(Radius.circular(18)),
        shadows: [
          error
              ? const CssShadow.line(CustomColors.err, 1.5)
              : on
              ? const CssShadow.line(CustomColors.gold, 1.5)
              : const CssShadow.line(CustomColors.line2),
        ],
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: CheckBoxMark(on: on),
            ),
            Gaps.x12,
            Expanded(
              child: Text(
                text,
                style: context.type.bodyFont(
                  size: 14,
                  height: 1.45,
                  color: CustomColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
