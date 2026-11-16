import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/utils/qatar_phone.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers/auth_session_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/router/pending_link.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';

import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/screen.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../domain/kit/booking_areas.dart';
import '../../domain/kit/booking_kit.dart';
import '../providers/booking_providers.dart';
import '../widgets/form_parts.dart';

/// `/book/customer` as the entry points open it. [resume] keeps a draft that
/// was already started (Book again).
class BookEntry {
  const BookEntry({
    this.provider,
    this.category,
    this.types = const [],
    this.date,
    this.window,
    this.resume = false,
    this.addressId,
    this.payLater,
  });

  factory BookEntry.of(Map<String, String> q) => BookEntry(
    provider: q['provider'],
    category: q['category'],
    types: (q['types'] ?? '').split(',').where((x) => x.isNotEmpty).toList(),
    date: q['date'],
    window: q['window'],
    resume: q['draft'] == '1',
    addressId: q['address'],
    payLater: q['later'],
  );

  final String? provider, category, date, window, addressId, payLater;
  final List<String> types;
  final bool resume;

  /// The same place without the Good to know sheet.
  String get path {
    final query = {
      'provider': ?provider,
      'category': ?category,
      if (types.isNotEmpty) 'types': types.join(','),
      'date': ?date,
      'window': ?window,
      'address': ?addressId,
      'later': ?payLater,
      if (resume) 'draft': '1',
    };
    return Uri(
      path: AppRoutes.bookCustomer,
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }
}

/// Step 01 of the form: customer details.
class BookCustomerPage extends ConsumerStatefulWidget {
  const BookCustomerPage({super.key, this.entry = const BookEntry()});

  final BookEntry entry;

  @override
  ConsumerState<BookCustomerPage> createState() => _BookCustomerPageState();
}

class _BookCustomerPageState extends ConsumerState<BookCustomerPage>
    with StepChecks {
  late bool _guest;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    // Still loading is not a guest: the session settles right after start.
    _guest = ref.read(authSessionProvider).value == false;
    if (!e.resume) {
      draft.start(
        payload: payloadFor(
          category: BK.cat(e.category) != null ? e.category : null,
          types: e.types,
          date: e.date,
          window: e.window,
        ),
        provider: e.provider ?? 'cleany',
        addressId: e.addressId,
        payLater: e.payLater ?? 'card_on_site',
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_guest) {
        // Guests sign in first and come back here with everything kept.
        ref.read(pendingLinkProvider.notifier).keep(e.path);
        GoRouter.of(context)
            .pushReplacement('${AppRoutes.authGate}?reason=book');
        return;
      }
    });
    ref.listenManual(currentUserProvider, (_, next) {
      final me = next.value;
      if (me == null || !mounted) return;
      // Each field the answers leave empty, from the account (QA r5: an
      // earlier booking's answers carry empty strings, so Book again on a
      // partner's booking showed nothing).
      bool empty(Object? v) => '${v ?? ''}'.trim().isEmpty;
      final c = draft.p['customer'] as Map;
      if (!empty(c['name']) && !empty(c['mobile']) && !empty(c['email'])) {
        return;
      }
      draft.patch((p) {
        final x = p['customer'] as Map;
        if (empty(x['name'])) x['name'] = me.name;
        // The local 8 digits, with or without the +974 (QA r2).
        if (empty(x['mobile'])) x['mobile'] = localMobileText(me.phone);
        if (empty(x['email'])) x['email'] = me.email;
      });
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    if (_guest) return Screen(children: const []);
    final l = context.l10n;
    final d = ref.watch(bookingDraftProvider);
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) {
        final c = d.p['customer'] as Map;
        String fl(String k, [String? part]) => BK.fieldLabel(
          k,
          context.lang,
          familyOf(d.p),
          BK.get(d.p, 'property_type'),
          part,
        );
        final business = c['type'] == 'business';
        return FormShell(
          n: 1,
          onNext: () {
            if (check('customer')) context.pushTo(AppRoutes.bookService);
          },
          children: [
            BfCard(
              gap: 16,
              children: [
                ErrMark(
                  active: E('name') != null,
                  child: Field(
                    label: fl('name'),
                    required: true,
                    error: E('name'),
                    child: BoundInput(
                      icon: AppIcon.user,
                      value: '${c['name'] ?? ''}',
                      onChanged: (v) => d.setP('name', v),
                      formatters: [
                        LengthLimitingTextInputFormatter(
                          BookingLimits.length['name'],
                        ),
                      ],
                      autofillHints: const [AutofillHints.name],
                      placeholder: fl('name', 'ph'),
                      error: E('name') != null,
                    ),
                  ),
                ),
                ErrMark(
                  active: E('mobile') != null,
                  child: Field(
                    label: fl('mobile'),
                    required: true,
                    error: E('mobile'),
                    hint: fl('mobile', 'hint'),
                    child: BoundInput(
                      prefix: '+974',
                      ltr: true,
                      keyboardType: TextInputType.phone,
                      // `5512 3456` on screen; the digits are sent.
                      value: localMobileText(c['mobile']),
                      formatters: const [QatarMobileFormatter()],
                      onChanged: (v) => d.setP('mobile', v),
                      autofillHints: const [AutofillHints.telephoneNumber],
                      // The server's example looks like a real number (the
                      // test account's): the app's neutral words instead.
                      placeholder: isQatarMobile(fl('mobile', 'ph'))
                          ? l.mobilePh
                          : fl('mobile', 'ph'),
                      error: E('mobile') != null,
                    ),
                  ),
                ),
                ErrMark(
                  active: E('email') != null,
                  child: Field(
                    label: fl('email'),
                    required: true,
                    error: E('email'),
                    hint: fl('email', 'hint'),
                    child: BoundInput(
                      icon: AppIcon.mail,
                      ltr: true,
                      keyboardType: TextInputType.emailAddress,
                      value: '${c['email'] ?? ''}',
                      onChanged: (v) => d.setP('email', v),
                      formatters: [
                        LengthLimitingTextInputFormatter(
                          BookingLimits.length['email'],
                        ),
                      ],
                      autofillHints: const [AutofillHints.email],
                      placeholder: fl('email', 'ph'),
                      error: E('email') != null,
                    ),
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      const WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Ic(
                          AppIcon.info,
                          size: 12.5,
                          color: CustomColors.ink3,
                        ),
                      ),
                      TextSpan(text: ' ${l.bfAcctNote}'),
                    ],
                  ),
                  style: context.type.tiny.copyWith(color: CustomColors.ink3),
                ),
              ],
            ),
            BfSection.stack(
              gap: 10,
              children: [
                BfLabel(fl('customer_type')),
                DuoRow(
                  children: [
                    for (final o in BK.opts('customer_type'))
                      DuoCard(
                        on: c['type'] == o['k'],
                        onTap: () => d.setP('customer_type', o['k']),
                        icon: o['k'] == 'business'
                            ? AppIcon.briefcase
                            : AppIcon.user,
                        title: BK.L(o, context.lang),
                      ),
                  ],
                ),
                if (business)
                  ErrMark(
                    active: E('company') != null,
                    child: Field(
                      label: fl('company'),
                      required: true,
                      error: E('company'),
                      child: BoundInput(
                        icon: AppIcon.buildings,
                        value: '${c['company'] ?? ''}',
                        onChanged: (v) => d.setP('company', v),
                        formatters: [
                          LengthLimitingTextInputFormatter(
                            BookingLimits.length['company'],
                          ),
                        ],
                        placeholder: fl('company', 'ph'),
                        error: E('company') != null,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
