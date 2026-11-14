import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/catalog_entities.dart';
import '../widgets/catalog_gate.dart';
import '../widgets/catalog_skeletons.dart';
import '../widgets/catalog_tiles.dart';
import '../widgets/company_widgets.dart';
import '../../../../core/riverpod/pull_refresh.dart';
import '../providers/catalog_providers.dart';

/// The prototype's `Companies` (/companies).
class CompaniesPage extends StatefulWidget {
  const CompaniesPage({super.key, this.cat});

  final String? cat;

  @override
  State<CompaniesPage> createState() => _CompaniesPageState();
}

class _CompaniesPageState extends State<CompaniesPage> {
  String _q = '';
  late String _cat = widget.cat ?? 'all';

  bool _matches(Catalog c, Company p) {
    if (_cat == 'cleaning' && p.services.isEmpty) return false;
    if (_cat == 'maintenance' && p.quotes.isEmpty) return false;
    final needle = _q.trim().toLowerCase();
    if (needle.isEmpty) return true;
    final hay = [
      p.name.en,
      p.name.ar,
      p.tagline.en,
      p.tagline.ar,
      for (final s in c.coServices(p)) ...[s.name.en, s.name.ar],
      for (final s in c.coQuotes(p)) ...[s.name.en, s.name.ar],
    ].join(' ').toLowerCase();
    return hay.contains(needle);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CatalogGate(
      skeleton: CatalogSkeletons.companies,
      builder: (context, catalog) {
        final list = catalog.shownPartners
            .where((p) => _matches(catalog, p))
            .toList();
        return ScrolledBuilder(
          threshold: 40,
          builder: (context, scrolled) => Screen(
            children: [
              AppNavBar(title: l.companiesT, scrolled: scrolled),
              AppScroll(
                onRefresh: () => pullRefresh(context, [catalogProvider.future]),
                children: [
                  _TitleBlock(title: l.companiesT, sub: l.companiesSub),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
                    child: AppTextInput(
                      icon: AppIcon.search,
                      placeholder: l.searchCompanies,
                      onChanged: (v) => setState(() => _q = v),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 2),
                    child: ChipsRow(
                      scroll: true,
                      bleed: false,
                      children: [
                        for (final (k, label) in [
                          ('all', l.fkAll),
                          ('cleaning', l.fCleaning),
                          ('maintenance', l.fQuotes),
                        ])
                          AppChip(
                            label: label,
                            on: _cat == k,
                            onTap: () => setState(() => _cat = k),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 16, kGutter, 0),
                    child: list.isEmpty
                        ? Empty(
                            icon: AppIcon.store,
                            title: l.noCompaniesT,
                            body: l.noCompaniesB,
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final (i, p) in list.indexed) ...[
                                if (i > 0) Gaps.y10,
                                FadeUp(
                                  key: ValueKey('co-$i-${p.id}'),
                                  duration: const Duration(milliseconds: 450),
                                  delay: Duration(milliseconds: i * 40),
                                  child: CompanyRow(
                                    company: p,
                                    stats: catalog.statsOf(p.id),
                                    onOpen: () => context.pushTo(
                                      AppRoutes.companyOf(p.id),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 18, kGutter, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CleanyStrip(
                          onOpen: () => context.pushTo(AppRoutes.categories),
                          leading: const Sparkle(size: 22),
                          title: l.cleanyServices,
                          titleIsTop: true,
                          sub: l.cleanyServicesStrip,
                        ),
                        // The sample's own note; never against the API.
                        if (!ProviderScope.containerOf(
                          context,
                          listen: false,
                        ).read(useApiProvider))
                          Padding(
                            padding: const EdgeInsets.fromLTRB(2, 14, 2, 0),
                            child: Text(
                              l.sampleCompaniesNote,
                              style: context.type.tiny.copyWith(
                                color: CustomColors.ink3,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const EndSpace(small: true),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.title, required this.sub});

  final String title, sub;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(kGutter, 0, kGutter, 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.type.largeTitle),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            sub,
            style: context.type.body.copyWith(color: CustomColors.ink3),
          ),
        ),
      ],
    ),
  );
}
