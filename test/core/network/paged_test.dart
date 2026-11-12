import 'package:cleany/core/network/paged.dart';
import 'package:flutter_test/flutter_test.dart';

int _id(Map<String, dynamic> json) => json['id'] as int;

void main() {
  test('a plain list is a single page', () {
    final paged = pagedFromJson({
      'success': true,
      'data': [
        {'id': 1},
        {'id': 2},
      ],
    }, _id);

    expect(paged.items, [1, 2]);
    expect(paged.total, 2);
    expect(paged.page, 1);
    expect(paged.hasMore, isFalse);
  });

  test('meta beside data says there is another page', () {
    final paged = pagedFromJson({
      'data': [
        {'id': 1},
      ],
      'meta': {'current_page': 1, 'last_page': 3, 'total': 30},
    }, _id);

    expect(paged.total, 30);
    expect(paged.hasMore, isTrue);
  });

  test('the last page has no more, even with numbers sent as text', () {
    final paged = pagedFromJson({
      'data': <dynamic>[],
      'meta': {'current_page': '3', 'last_page': '3', 'total': '30'},
    }, _id);

    expect(paged.page, 3);
    expect(paged.total, 30);
    expect(paged.hasMore, isFalse);
  });

  test('reads Laravel\'s paginator inside data', () {
    final paged = pagedFromJson({
      'data': {
        'current_page': 2,
        'last_page': 4,
        'total': 40,
        'data': [
          {'id': 11},
        ],
      },
    }, _id);

    expect(paged.items, [11]);
    expect(paged.page, 2);
    expect(paged.total, 40);
    expect(paged.hasMore, isTrue);
  });
}
