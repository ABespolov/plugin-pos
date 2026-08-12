const String currencySymbol = r'$';

final RegExp _amount = RegExp(r'^(\d{1,6})(?:[.,](\d{1,2}))?$');

/// The digits alone — [formatMoney] adds the sign and the symbol.
String formatAmount(int minorUnits) {
  final units = minorUnits.abs();
  final minor = (units % 100).toString().padLeft(2, '0');
  return '${units ~/ 100}.$minor';
}

/// Dart's `%` is non-negative, so the sign is taken off the magnitude first.
String formatMoney(int minorUnits) {
  final sign = minorUnits < 0 ? '-' : '';
  return '$sign$currencySymbol${formatAmount(minorUnits)}';
}

/// The minor units a price was typed as, or null when it is not a price.
int? parseMoney(String input) {
  final text = input.trim();
  if (!_amount.hasMatch(text)) return null;

  final parts = text.replaceAll(',', '.').split('.');
  // Unpadded, `4.5` parses as 405.
  final minor = parts.length > 1 ? int.parse(parts.last.padRight(2, '0')) : 0;
  final minorUnits = int.parse(parts.first) * 100 + minor;
  return minorUnits > 0 ? minorUnits : null;
}
