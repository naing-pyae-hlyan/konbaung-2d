import 'package:shwebo2d_v2/core_exp.dart';

Text headerText(
  String? text, {
  FontWeight? fontWeight,
  Color? textColor,
  double fontSize = 16.0,
  int? maxLine = 2,
  TextAlign? textAlign,
  List<Shadow>? shadows,
  TextDecoration? decoration,
  String? fontFamily = "Roboto",
  double? wordSpacing,
  double? letterSpacking,
  double? height,
  TextScaler? textScaler = TextScaler.noScaling,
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
  wordSpacing: wordSpacing,
  letterSpacing: letterSpacking,
  height: height,
  textScaler: textScaler,
);

/// Pass a null [textScaler] to follow the current MediaQuery text scale.
Text normalText(
  String? text, {
  FontWeight? fontWeight,
  Color? textColor,
  int? maxLine = 2,
  double? fontSize = 14,
  TextAlign? textAlign,
  List<Shadow>? shadows,
  TextDecoration? decoration,
  String? fontFamily = "Roboto",
  double? wordSpacing,
  double? letterSpacing,
  double? height,
  TextScaler? textScaler = TextScaler.noScaling,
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
      height: height,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
    ),
    textAlign: textAlign ?? TextAlign.left,
    maxLines: maxLine,
    overflow: maxLine == null ? TextOverflow.clip : TextOverflow.ellipsis,
    softWrap: true,
    textScaler: textScaler,
  );
}

Text richText(
  InlineSpan text, {
  TextStyle? style,
  String? semanticsLabel,
  TextScaler? textScaler,
}) => Text.rich(
  text,
  style: style,
  semanticsLabel: semanticsLabel,
  textScaler: textScaler,
);

Widget versionText({
  Color? color,
  FontWeight? fontWeight,
  int? maxLine = 2,
  TextScaler? textScaler = TextScaler.noScaling,
}) {
  return FutureBuilder(
    future: PackageInfoUtils.appVersion,
    builder: (_, snapshot) {
      return normalText(
        (snapshot.hasData && snapshot.data != null)
            ? "Version ${snapshot.data}"
            : "Version",
        textColor: color ?? Colors.black87,
        fontWeight: fontWeight,
        maxLine: maxLine,
        textScaler: textScaler,
      );
    },
  );
}
