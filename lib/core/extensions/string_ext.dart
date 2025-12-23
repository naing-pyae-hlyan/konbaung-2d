extension StringExt on String {
  bool get isDigit {
    return RegExp(r'^\d+$').hasMatch(this);
  }
}

extension StringExt2 on String? {
  DateTime? get parseToDate {
    if (this == null) return null;
    String data = this ?? "";
    data = data.replaceAll(" ", "");
    return DateTime.tryParse(data) == null ? null : DateTime.parse(data);
  }
}
