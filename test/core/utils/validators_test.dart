import 'package:cleany/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.required', () {
    test('rejects null/blank values', () {
      expect(Validators.required(null), isNotNull);
      expect(Validators.required('   '), isNotNull);
    });

    test('accepts non-blank values', () {
      expect(Validators.required('hi'), isNull);
    });
  });

  group('Validators.email', () {
    test('rejects invalid emails', () {
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('missing@domain'), isNotNull);
    });

    test('accepts valid emails', () {
      expect(Validators.email('user@example.com'), isNull);
    });

    test("spaces around it don't count (a keyboard adds one)", () {
      expect(Validators.email(' user@example.com '), isNull);
      expect(Validators.email('   '), isNotNull);
      expect(Validators.email('us er@example.com'), isNotNull);
    });
  });

  group('Validators.minLength/maxLength', () {
    test('minLength rejects values shorter than the minimum', () {
      expect(Validators.minLength('ab', 3), isNotNull);
      expect(Validators.minLength('abc', 3), isNull);
    });

    test('maxLength rejects values longer than the maximum', () {
      expect(Validators.maxLength('abcd', 3), isNotNull);
      expect(Validators.maxLength('abc', 3), isNull);
    });
  });

  group('Validators.password (the API rule)', () {
    test('accepts 8–72 chars with upper, lower, number and symbol', () {
      expect(Validators.password('Secret#1'), isNull);
      expect(Validators.password('Aa1!${'x' * 68}'), isNull); // 72 chars
    });

    test('rejects anything missing a requirement', () {
      expect(Validators.password('Sec#1'), isNotNull, reason: 'too short');
      expect(Validators.password('Aa1!${'x' * 69}'), isNotNull, reason: '73');
      expect(Validators.password('secret#123'), isNotNull, reason: 'no upper');
      expect(Validators.password('SECRET#123'), isNotNull, reason: 'no lower');
      expect(Validators.password('Secret#abc'), isNotNull, reason: 'no digit');
      expect(Validators.password('Secret1234'), isNotNull, reason: 'no symbol');
      expect(Validators.password(null), isNotNull);
    });
  });

  group('Validators.phone', () {
    test('accepts common phone formats', () {
      expect(Validators.phone('+1 555-123-4567'), isNull);
      expect(Validators.phone('12345'), isNotNull);
    });
  });

  group('Validators.match', () {
    test('rejects a value that differs from the other field', () {
      final validator = Validators.match(() => 'secret123');
      expect(validator('different'), isNotNull);
    });

    test('accepts a value equal to the other field', () {
      final validator = Validators.match(() => 'secret123');
      expect(validator('secret123'), isNull);
    });

    test('reads the other field lazily on each call', () {
      var current = 'first';
      final validator = Validators.match(() => current);

      expect(validator('first'), isNull);
      current = 'second';
      expect(validator('first'), isNotNull);
      expect(validator('second'), isNull);
    });
  });

  group('Validators.combine', () {
    test('returns the first failing validator error', () {
      final validator = Validators.combine([
        Validators.required,
        (v) => Validators.minLength(v, 5),
      ]);

      expect(validator(''), isNotNull);
      expect(validator('ab'), isNotNull);
      expect(validator('abcdef'), isNull);
    });
  });
}
