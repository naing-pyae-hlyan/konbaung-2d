import 'package:shwebo2d_v2/core_exp.dart';

extension DiaExt on Text {
  Widget withDia({double size = 14, Color? color}) => Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: <Widget>[
      this,
      horizontalWidth4,
      Icon(IonIcons.diamond, size: size, color: color ?? currencyGreen),
    ],
  );
}
