enum MaterialStatus {
  summary("SUMMARY"),
  lecture("LECTURE NOTE"),
  exam("FINAL EXAM"),
  unKnown("Unknown");

  final String viewName;

  const MaterialStatus(this.viewName);
}

final materialStatusValues = EnumValues({
  "SUMMARY": MaterialStatus.summary,
  "LECTURE_NOTE": MaterialStatus.lecture,
  "FINAL_EXAM": MaterialStatus.exam
});

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}

enum OrderStatus { Cancelled, InReview, Printed, Delivered }

final orderStatusValues = EnumValues({
  "cancelled": OrderStatus.Cancelled,
  "printed": OrderStatus.Printed,
  "in_review": OrderStatus.InReview,
  "delivered": OrderStatus.Delivered,
});

enum PaperType {
  a4,
  a3;

  static PaperType fromString(String value) {
    switch (value) {
      case 'A4':
        return PaperType.a4;
      case 'A3':
        return PaperType.a3;
      default:
        return PaperType.a4;
    }
  }
}

enum ColorType {
  color,
  blackWhite;

  static ColorType fromString(String value) {
    switch (value) {
      case 'COLOR':
        return ColorType.color;
      case 'BLACK_WHITE':
        return ColorType.blackWhite;
      default:
        return ColorType.blackWhite;
    }
  }
}
