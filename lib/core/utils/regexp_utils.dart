class RegExpUtils {
  static RegExp get allowPhone => RegExp(r'[0-9]');
  static RegExp get allowName => RegExp(r'[a-zA-Z]+|\s');
  static RegExp get allowCurrencyDigit => RegExp(r'^\d+\.?\d{0,2}');
}
