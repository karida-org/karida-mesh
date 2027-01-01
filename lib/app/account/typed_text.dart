/// What people type with a Japanese keyboard: full-width letters, digits and
/// signs become the usual ones.
String _halfWidth(String s) => String.fromCharCodes([
  for (final c in s.runes) c >= 0xFF01 && c <= 0xFF5E ? c - 0xFEE0 : c,
]);

/// Only the digits of a code from an email.
String cleanCode(String typed) =>
    _halfWidth(typed).replaceAll(RegExp('[^0-9]'), '');

/// The emails have 6 digits today, the server allows up to 10.
bool isCode(String code) => RegExp(r'^[0-9]{6,10}$').hasMatch(code);

String cleanEmail(String typed) =>
    _halfWidth(typed).replaceAll(RegExp(r'\s'), '');

bool isEmail(String email) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);
