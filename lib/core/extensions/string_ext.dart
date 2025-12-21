extension StringExt on String {
  bool get isDigit {
    return RegExp(r'^\d+$').hasMatch(this);
  }
}
