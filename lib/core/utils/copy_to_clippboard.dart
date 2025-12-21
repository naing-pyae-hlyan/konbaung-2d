import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';

void copyToClipBoard(BuildContext context, String data) {
  Clipboard.setData(ClipboardData(text: data)).then((value) {
    ToastServices.show("$data copy successfully");
    // if (!context.mounted) return false;
    //   ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(
    //     content: normalText(
    //       '$data copy successfully.',
    //       textColor: Colors.white,
    //     ),
    //     backgroundColor: transparentColor,
    //     duration: Duration(milliseconds: 1000),
    //   ),
    // );
  });
}

Future<String> pasteFromClipBoard() async {
  ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
  return data?.text ?? "";
}
