import 'package:shwebo2d_v2/core_exp.dart';

extension DiaExt on Text {
  Widget withDia({double size = 14}) => Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: <Widget>[
      this,
      horizontalWidth4,
      Icon(Bootstrap.gem, size: size, color: currencyGreen),
      // Image.asset(
      //   'assets/icons/diamond.png',
      //   width: size,
      //   height: size,
      //   fit: BoxFit.contain,
      // ),
    ],
  );
}
