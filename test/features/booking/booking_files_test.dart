import 'dart:convert';
import 'dart:io';

import 'package:cleany/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:cleany/features/booking/data/repositories/api_booking_repository.dart';
import 'package:cleany/features/booking/domain/entities/booking_entities.dart';
import 'package:cleany/features/catalog/data/repositories/api_catalog_repository.dart';
import 'package:cleany/features/catalog/domain/entities/catalog.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/fake_client.dart';
import '../../test_utils/fake_http_adapter.dart';

Catalog _catalog() {
  final live = jsonDecode(
    File('test/fixtures/api/catalog_live_2026-11-11.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  return buildCatalog(
    root: live['catalog'] as Map<String, dynamic>,
    details: [
      for (final d in live['categories'] as List) d as Map<String, dynamic>,
    ],
    companies: const [],
    now: DateTime.utc(2026, 11, 11),
  );
}

/// `POST /bookings/{id}/files` right after `POST /bookings`: one request
/// per file (its own progress), multipart field `files`.
void main() {
  late Directory dir;
  late FakeHttpAdapter adapter;
  late List<FormData> sent;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('cleany_files');
    adapter = FakeHttpAdapter();
    sent = [];
  });
  tearDown(() => dir.delete(recursive: true));

  Future<BookingAttachment> file(String name, String kind) async {
    final f = File('${dir.path}/$name')..writeAsBytesSync(List.filled(2048, 7));
    return BookingAttachment(kind: kind, name: name, path: f.path, size: 2048);
  }

  ApiBookingRepository repo() => ApiBookingRepository(
    remote: BookingRemoteDataSource(fakeClient(adapter)),
    catalog: _catalog(),
    customerId: () => 'u1',
  );

  test('each file goes in its own multipart request, field files', () async {
    adapter.on('/bookings/b1/files', (o, n) {
      sent.add(o.data as FormData);
      return ok({
        'files': [
          {
            'id': 'f$n',
            'kind': 'image',
            'name': 'x.webp',
            'url': '/api/v1/bookings/b1/files/f$n',
          },
        ],
      });
    });
    final progress = <(int, int, double)>[];
    final failed = await repo().uploadAttachments('b1', [
      await file('leak.jpg', 'image'),
      await file('drip.mov', 'video'),
    ], onUpload: (i, n, p) => progress.add((i, n, p)));
    expect(failed, 0);
    expect(sent, hasLength(2));
    expect(sent.first.files.single.key, 'files');
    expect(sent.first.files.single.value.filename, 'leak.jpg');
    expect(sent.first.files.single.value.contentType?.mimeType, 'image/jpeg');
    expect(
      sent.last.files.single.value.contentType?.mimeType,
      'video/quicktime',
    );
    expect(progress.first, (0, 2, 0.0));
    expect(progress.last, (1, 2, 1.0));
  });

  test('a refused file is counted; the others still go', () async {
    adapter.on(
      '/bookings/b1/files',
      (o, n) => n == 1
          ? FakeRouteResponse(400, {
              'success': false,
              'code': 'MEDIA_NOT_ALLOWED',
              'message': 'Not allowed',
            })
          : ok({'files': []}),
    );
    final progress = <double>[];
    final failed = await repo().uploadAttachments('b1', [
      await file('a.jpg', 'image'),
      await file('b.jpg', 'image'),
    ], onUpload: (_, _, p) => progress.add(p));
    expect(failed, 1);
    expect(adapter.callsTo('/bookings/b1/files'), 2);
    expect(progress, contains(-1.0));
  });

  test('files on the booking are read with their private url', () {
    final f = remoteFileFromJson({
      'id': 'f1',
      'kind': 'video',
      'name': 'leak.mp4',
      'mimeType': 'video/mp4',
      'sizeBytes': 1000,
      'url': '/api/v1/bookings/b1/files/f1',
    })!;
    expect(f.kind, 'video');
    expect(f.url, '/api/v1/bookings/b1/files/f1');
    expect(remoteFileFromJson({'id': 'x'}), isNull);
  });
}
