import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/core/utils/control_token.dart';

void main() {
  test('generates distinct, URL-safe tokens', () {
    final String a = generateControlToken();
    final String b = generateControlToken();
    expect(a, isNotEmpty);
    expect(a, isNot(b));
    expect(RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(a), isTrue);
  });

  test('constantTimeEquals compares secrets without early exit', () {
    expect(constantTimeEquals('abc', 'abc'), isTrue);
    expect(constantTimeEquals('abc', 'abd'), isFalse);
    expect(constantTimeEquals('abc', 'ab'), isFalse);
    expect(constantTimeEquals('', ''), isTrue);
  });
}
