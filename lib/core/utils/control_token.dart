import 'dart:convert';
import 'dart:math';

/// A fresh, URL-safe control-server token (128 bits of entropy by default).
///
/// Generated once when the user enables the control server, then shown in
/// settings and required by the release-build server (line protocol and MCP).
String generateControlToken({int bytes = 16}) {
  final Random random = Random.secure();
  final List<int> data = List<int>.generate(bytes, (_) => random.nextInt(256));
  return base64Url.encode(data).replaceAll('=', '');
}

/// Compares two secrets without leaking their common prefix length through
/// timing. A short circuit is fine for the length check: the length of a token
/// is not a secret worth protecting here.
bool constantTimeEquals(String a, String b) {
  if (a.length != b.length) {
    return false;
  }
  int difference = 0;
  for (int i = 0; i < a.length; i++) {
    difference |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return difference == 0;
}
