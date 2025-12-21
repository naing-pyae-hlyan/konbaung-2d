import 'package:flutter/material.dart';
import 'package:shwebo2d_v2/core/_exp.dart';

class LimittedNumbersResp {
  dynamic code;
  String? message;
  LimittedNumbersData? data;
  LimittedNumbersResp({this.code, this.message, this.data});

  factory LimittedNumbersResp.fromJson(Map<dynamic, dynamic> json) =>
      LimittedNumbersResp(
        code: json['code'],
        message: json['message'],
        data: json['data'] == null
            ? null
            : LimittedNumbersData.fromJson(json['data']),
      );
}

class LimittedNumbersData {
  final String title;
  final List<LimittedNumber> limittedNumbers;
  final List<ColorDescription> colorDescriptions;
  final DateTime? updated;

  LimittedNumbersData({
    required this.title,
    required this.limittedNumbers,
    required this.colorDescriptions,
    required this.updated,
  });
  factory LimittedNumbersData.fromJson(Map<String, dynamic> json) =>
      LimittedNumbersData(
        title: json['title'] ?? "",
        limittedNumbers: json['data'] == null
            ? []
            : List<LimittedNumber>.from(
                json['data'].map((x) => LimittedNumber.fromJson(x)),
              ),
        colorDescriptions: json['color_description'] == null
            ? []
            : List<ColorDescription>.from(
                json['color_description'].map(
                  (x) => ColorDescription.fromJson(x),
                ),
              ),
        updated: DateTime.tryParse(json["updated"])?.toLocal(),
      );
}

class LimittedNumber {
  final String number;
  final Color color;
  final int available;

  LimittedNumber({
    required this.number,
    required this.color,
    required this.available,
  });

  factory LimittedNumber.fromJson(Map<dynamic, dynamic> json) => LimittedNumber(
    number: parseString(json["number"]),
    color: parseHexToColor(json["color"]),
    available: parseInt(json["available"]),
  );
}

class ColorDescription {
  final Color color;
  final String description;

  ColorDescription({required this.color, required this.description});

  factory ColorDescription.fromJson(Map<String, dynamic> json) =>
      ColorDescription(
        color: parseHexToColor(json['color']),
        description: parseString(json['description']),
      );
}
