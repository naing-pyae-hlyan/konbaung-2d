import 'package:intl/intl.dart';

extension DateExt on DateTime? {
  String get formatHHmmAAA =>
      this == null ? "" : DateFormat("hh:mm aaa").format(this!.toLocal());

  String get formatddMMMyyyyHHmmssaaa => this == null
      ? ""
      : DateFormat("dd MMM yyyy hh:mm:ss aaa").format(this!.toLocal());
}
