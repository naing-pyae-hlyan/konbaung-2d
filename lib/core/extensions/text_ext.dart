import 'package:shwebo2d_v2/core_exp.dart';

extension DiaExt on Text {
  Widget withDia({double size = 20}) => Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: <Widget>[
      this,
      horizontalWidth4,
      // Icon(Bootstrap.gem, size: size, color: currencyGreen),
      Icon(IonIcons.diamond, size: size, color: currencyGreen),
      // Icon(FontAwesome.diamond_solid, size: size, color: currencyGreen),
      // Icon(EvaIcons.at_outline, size: size, color: currencyGreen),
      // Icon(BoxIcons.bxs_diamond, size: size, color: currencyGreen),
    ],
  );
}
