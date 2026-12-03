/// All money is stored as integer paise (1 rupee = 100 paise).
/// Percentages are stored as integer basis points (1% = 100 bps).
/// This avoids any floating-point drift in user-visible math.
library;

String _indianGroup(String digits) {
  if (digits.length <= 3) return digits;
  final last3 = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${parts.join(',')},$last3';
}

String formatPaise(int paise, {bool showSign = false, bool symbol = true}) {
  final a = paise.abs();
  final body = '${_indianGroup((a ~/ 100).toString())}.${(a % 100).toString().padLeft(2, '0')}';
  final s = symbol ? '₹$body' : body;
  if (paise < 0) return '-$s';
  if (showSign && paise > 0) return '+$s';
  return s;
}

String formatBps(int bps, {bool showSign = true}) {
  final a = bps.abs();
  final body = '${a ~/ 100}.${(a % 100).toString().padLeft(2, '0')}%';
  if (bps < 0) return '-$body';
  if (showSign && bps > 0) return '+$body';
  return body;
}

/// Integer basis points of [num]/[den], rounded half away from zero.
int toBps(int num, int den) {
  if (den == 0) return 0;
  final n = num * 10000;
  final half = den ~/ 2;
  return n >= 0 ? (n + half) ~/ den : -((-n + half) ~/ den);
}

/// Strict positive whole-number parser. Returns null for empty, negative,
/// zero, fractional or non-numeric input.
int? parseQuantity(String text) {
  final t = text.trim();
  if (!RegExp(r'^[0-9]{1,7}$').hasMatch(t)) return null;
  final v = int.parse(t);
  return v > 0 ? v : null;
}
