import 'package:intl/intl.dart';

extension DateExt on DateTime? {
  String get formatHHmmAAA =>
      this == null ? "" : DateFormat("hh:mm aaa").format(this!.toLocal());

  String get formatHHmm =>
      this == null ? "" : DateFormat("hh:mm").format(this!.toLocal());

  String get ddMMMyyyyHHmm => this == null
      ? ""
      : DateFormat("dd/MM/yyyy hh:mm aaa").format(this!.toLocal());
  String get ddMMMyyyy =>
      this == null ? '' : DateFormat('dd MMM yyyy').format(this!.toLocal());
  String get ddMMMHHmm =>
      this == null ? "" : DateFormat("dd/MM hh:mm aaa").format(this!.toLocal());

  String get ddMMMyyyyE =>
      this == null ? '' : DateFormat('dd MMM yyyy E').format(this!.toLocal());
  String get ddMMMyyyyEE =>
      this == null ? '' : DateFormat('dd MMM yyyy (E)').format(this!.toLocal());

  String get ddMMME =>
      this == null ? "" : DateFormat("dd MMM(E)").format(this!.toLocal());

  String get ddMMMEE =>
      this == null ? "" : DateFormat("dd MMM (E)").format(this!.toLocal());

  String get ddMMMyyyyHHmmss => this == null
      ? ''
      : DateFormat('dd MMM yyyy hh:mm:ss aaa').format(this!.toLocal());
}
