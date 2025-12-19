import 'package:fluttertoast/fluttertoast.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class ToastServices {
  ToastServices._();

  static void show(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.CENTER,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.black54,
      fontSize: 14.0,
    );
  }
}
