import 'package:cleany/features/booking/domain/kit/booking_areas.dart';
import 'package:flutter_test/flutter_test.dart';

/// The address map's pin to a service area: Google's names first, then
/// each area's outline.
void main() {
  test('a known neighbourhood or town decides', () {
    expect(areaAt(25.37, 51.55, names: ['Medina Centrale', 'Doha']), 'pearl');
    expect(areaAt(25.40, 51.52, names: ['Lusail']), 'lusail');
    expect(
      areaAt(25.315, 51.44, names: ['Qatar Foundation', 'Al-Rayyan']),
      'educity',
    );
  });

  test('without a known name, the outline decides', () {
    // Lusail Marina: next to The Pearl, but Lusail.
    expect(areaAt(25.383, 51.531), 'lusail');
    expect(areaAt(25.371, 51.551), 'pearl');
    expect(areaAt(25.322, 51.530), 'westbay');
    expect(areaAt(25.17, 51.60), 'wakrah');
  });

  test('outside every area: none', () {
    expect(areaAt(37.42, -122.08), isNull); // Mountain View
    expect(areaAt(25.90, 51.20, names: ['Doha']), isNull);
  });
}
