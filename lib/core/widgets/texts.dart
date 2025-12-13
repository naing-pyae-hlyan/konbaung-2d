import 'package:flutter/material.dart';

Text headerText(
  String? text, {
  FontWeight? fontWeight,
  Color? textColor,
  double fontSize = 16.0,
  int maxLine = 2,
  String? fontFamily = "Pyidaungsu",
}) => normalText(
  text,
  fontWeight: fontWeight ?? FontWeight.bold,
  fontSize: fontSize,
  textColor: textColor,
  maxLine: maxLine,
  fontFamily: fontFamily,
);

Text normalText(
  String? text, {
  FontWeight? fontWeight,
  Color? textColor,
  int maxLine = 2,
  double fontSize = 14,
  TextAlign? textAlign,
  List<Shadow>? shadows,
  TextDecoration? decoration,
  String? fontFamily = "Pyidaungsu",
}) {
  return Text(
    text ?? '',
    style: TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: textColor ?? Colors.black,
      shadows: shadows,
      fontFamily: fontFamily,
      decoration: decoration,
    ),
    textAlign: textAlign ?? TextAlign.left,
    maxLines: maxLine,
    overflow: TextOverflow.ellipsis,
    softWrap: true,
    textScaler: TextScaler.noScaling,
  );
}
