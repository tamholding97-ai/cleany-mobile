import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/card_deck.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../../catalog/domain/services/kit_windows.dart';
import '../../domain/entities/upcoming_visit.dart';
import 'upcoming_card.dart';

/// "Your next visit": one card, or a deck to swipe through when there are
/// more (up to five, soonest first): [CardDeck].
class UpcomingDeck extends StatelessWidget {
  const UpcomingDeck({
    super.key,
    required this.visits,
    required this.catalog,
    required this.onOpen,
    required this.onSeeAll,
  });

  final List<UpcomingVisit> visits;
  final Catalog catalog;
  final ValueChanged<UpcomingVisit> onOpen;
  final VoidCallback onSeeAll;

  /// How far below the front card the deck reaches (the cards behind).
  static const peek = CardDeck.peek;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final n = visits.length;
    return CardDeck(
      count: n,
      onSeeAll: onSeeAll,
      semanticsLabel: (i) {
        final v = visits[i];
        final date = v.tentative && v.date != null
            ? context.relDay(KitWindows.dayNoon(v.date!))
            : context.relDay(v.start);
        return l.visitDeckSem(i + 1, n, context.fmt.l(v.name), date);
      },
      card: (context, i, front) => n < 2
          ? UpcomingCard(
              visit: visits[i],
              catalog: catalog,
              onOpen: () => onOpen(visits[i]),
            )
          : UpcomingCard(
              key: ValueKey('deck-${visits[i].id}'),
              visit: visits[i],
              catalog: catalog,
              counter: l.visitNofM(i + 1, n),
              entrance: false,
              onOpen: () => onOpen(visits[i]),
            ),
    );
  }
}
