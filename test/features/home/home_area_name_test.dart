import 'package:cleany/features/booking/data/repositories/api_address_repository.dart';
import 'package:cleany/features/booking/presentation/providers/booking_seams.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an area the form list does not know yet: the API name, never the '
      'raw key', () {
    final a = savedAddressFromJson({
      'id': 'a1',
      'kind': 'home',
      'area': {'key': 'zz_unknown_area', 'name': 'The Pearl'},
    });
    expect(a.areaName, 'The Pearl');
    expect(homeAreaName(a, 'en'), 'The Pearl');
    expect(homeAreaName(a, 'en'), isNot(contains('_')));
  });
}
