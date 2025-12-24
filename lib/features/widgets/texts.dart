import 'package:shwebo2d_v2/core_exp.dart';

Text headerText(
  String? text, {
  FontWeight? fontWeight,
  Color? textColor,
  double fontSize = 16.0,
  int maxLine = 2,
  TextAlign? textAlign,
  List<Shadow>? shadows,
  TextDecoration? decoration,
  String? fontFamily = "Roboto",
}) => normalText(
  text,
  fontWeight: fontWeight ?? FontWeight.bold,
  fontSize: fontSize,
  textColor: textColor,
  maxLine: maxLine,
  textAlign: textAlign,
  fontFamily: fontFamily,
  shadows: shadows,
  decoration: decoration,
);

Text normalText(
  String? text, {
  FontWeight? fontWeight,
  Color? textColor,
  int maxLine = 2,
  double? fontSize = 14,
  TextAlign? textAlign,
  List<Shadow>? shadows,
  TextDecoration? decoration,
  String? fontFamily = "Roboto",
  double wordSpacing = 1.5,
  // String? fontFamily = "Pyidaungsu",
}) {
  return Text(
    text ?? '',
    style: TextStyle(
      fontSize: fontSize ?? 13,
      fontWeight: fontWeight,
      color: textColor ?? Colors.black,
      shadows: shadows,
      fontFamily: fontFamily,
      decoration: decoration,
      height: 1.5,
      wordSpacing: wordSpacing,
    ),
    textAlign: textAlign ?? TextAlign.left,
    maxLines: maxLine,
    overflow: TextOverflow.ellipsis,
    softWrap: true,
    textScaler: TextScaler.noScaling,
  );
}

Widget versionText({Color? color}) {
  return FutureBuilder(
    future: PackageInfoUtils.appVersion,
    builder: (_, snapshot) {
      return normalText(
        (snapshot.hasData && snapshot.data != null)
            ? "ဗားရှင်း ${snapshot.data}"
            : "ဗားရှင်း",
        textColor: color ?? Colors.black87,
      );
    },
  );
}
