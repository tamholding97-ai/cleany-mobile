import 'package:cleany/core/network/private_file_image.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test("a file's url resolves on the API's host", () {
    const base = 'https://app-api.cleany.qa/api/v1';
    expect(
      resolveApiUrl(base, '/api/v1/bookings/b1/files/f1'),
      'https://app-api.cleany.qa/api/v1/bookings/b1/files/f1',
    );
    expect(
      resolveApiUrl(base, 'https://cdn.example/x.webp'),
      'https://cdn.example/x.webp',
    );
  });
}
