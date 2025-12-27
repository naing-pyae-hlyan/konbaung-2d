import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';

void copyToClipBoard(BuildContext context, String? data) {
  if (data != null) {
    Clipboard.setData(ClipboardData(text: data)).then((value) {
      ToastServices.show("$data copy successfully");
    });
    return;
  }

  ToastServices.show("Failed to copy!");
}

Future<String> pasteFromClipBoard() async {
  ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
  return data?.text ?? "";
}
