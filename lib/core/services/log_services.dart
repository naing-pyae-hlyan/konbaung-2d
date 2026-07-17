// import 'dart:convert';

// import 'package:flutter/foundation.dart';
// import 'dart:developer' as dev;

void printDebugLog({String? tag, required dynamic log}) {
  return;
  // if (kDebugMode) {
  //   if (kIsWeb) {
  //     print("$tag: ${_getPrettyJSONString(log)}");
  //   } else {
  //     dev.log(_getPrettyJSONString(log), name: "$tag:");
  //   }
  // }
}

// dynamic _getPrettyJSONString(dynamic res) {
//   try {
//     dynamic data;

//     if (res is String) {
//       data = jsonDecode(res);
//     } else {
//       data = res;
//     }

//     var encoder = const JsonEncoder.withIndent('    ');
//     return encoder.convert(data);
//   } catch (_) {
//     return res;
//   }
// }
