import '../../../../core/utils/i18n.dart';

/// Someone on the team for a visit.
class VisitTeamMember {
  const VisitTeamMember({required this.name, required this.short, this.tone});

  final Bilingual name, short;

  /// `Avatar`'s tone, ARGB.
  final int? tone;
}

/// What Home's "Your next visit" card needs from a booking. The bookings
/// feature fills this in; Home never sees a booking itself.
class UpcomingVisit {
  const UpcomingVisit({
    required this.id,
    required this.status,
    required this.name,
    this.providerId = 'cleany',
    this.img,
    this.pos,
    this.icon,
    this.tint,
    required this.start,
    required this.end,
    this.date,
    this.window,
    this.hours,
    this.team = const [],
    this.quotePricing = false,
    this.timeSet = true,
  });

  /// The booking's id, for `/bookings/:id`.
  final String id;

  /// `pending`, `confirmed`, `assigned`, ... as the API words it.
  final String status;

  /// `visitName`: every service in the visit, joined with " + ".
  final Bilingual name;
  final String providerId;

  /// `visitSvc`: its photo, or its tile's icon and tint.
  final String? img, pos, icon;
  final int? tint;
  final DateTime start, end;

  /// While Cleany hasn't confirmed the arrival time: a preferred day
  /// (`YYYY-MM-DD`) and time of day (`morning`...).
  final String? date, window;

  /// The visit's length as the API sends it (2.5 stays 2.5); null for a
  /// quotation it hasn't sized yet (none shown).
  final num? hours;
  final List<VisitTeamMember> team;
  final bool quotePricing;
  final bool timeSet;

  bool get tentative => !timeSet && date != null;
}

/// One of the customer's saved addresses, as Home's pill shows it.
class HomeAddress {
  const HomeAddress({
    required this.id,
    required this.label,
    required this.line,
    this.propertyType = 'apartment',
  });

  final String id, label, line, propertyType;
}
