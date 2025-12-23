import 'package:shwebo2d_v2/core_exp.dart';

Future<void> tryCatchApiCall({
  required Future<void> Function() trY,
  required void Function(ErrorResp) catcH,
}) async {
  try {
    await trY();
  } catch (e) {
    if (e is ApiException) {
      catcH(ErrorResp(code: e.code, message: e.message));
      return;
    }
    if (e is ErrorResp) {
      catcH(e);
      return;
    }
    catcH(ErrorResp(message: e.toString()));
  }
}
