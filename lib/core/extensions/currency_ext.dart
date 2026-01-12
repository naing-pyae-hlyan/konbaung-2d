import 'package:intl/intl.dart';
import 'package:shwebo2d_v2/core_exp.dart';

extension CurrencyExt on dynamic {
  String toCurrencyFormat({
    String? countryIso,
    bool needMinusSign = false,
    bool needPlusSign = false,
    bool useDecimal = false,
  }) {
    if (this == null) return '0';
    final balance = toString().replaceAll(',', '');
    if (balance.isEmpty) return '0';

    final format = useDecimal
        ? NumberFormat('#,##0.00', 'en_US')
        : NumberFormat('#,##0', 'en_US');

    String prefix = '';
    String postfix = '';
    // if (balance.contains('-')) {
    // prefix = '(';
    // postfix = ')';
    // }
    if (needPlusSign && !balance.contains('-') && balance != '0') {
      prefix = '+';
    } else if (needMinusSign && !balance.contains("-")) {
      prefix = "-";
    }

    if (double.tryParse(balance.toString()) == null) {
      return (this is String) ? this : '0';
    }

    return prefix +
        (countryIso ?? '') +
        format.format(double.parse(balance)) +
        postfix;
  }
}

extension CurrencyFormat on String {
  // String get toCurrencyFormat => this.isEmpty
  //     ? ''
  //     : NumberFormat.decimalPattern('en')
  //         .format(int.tryParse(this) == null ? '' : int.parse(this));

  Color get getCurrencyColor => contains('-') ? currencyRed : currencyGreen;

  String get currencyFormatWithSign =>
      contains('-') ? toCurrencyFormat() : '+${toCurrencyFormat()}';
}
