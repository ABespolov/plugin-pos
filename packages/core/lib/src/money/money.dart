const String _currencySymbol = r'$';

/// Dart's `%` is non-negative, so the sign is taken off the magnitude first.
String formatMoney(int minorUnits) {
  final units = minorUnits.abs();
  final sign = minorUnits < 0 ? '-' : '';
  final minor = (units % 100).toString().padLeft(2, '0');
  return '$sign$_currencySymbol${units ~/ 100}.$minor';
}
