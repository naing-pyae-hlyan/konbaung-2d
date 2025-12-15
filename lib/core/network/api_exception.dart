import 'package:dio/dio.dart';

class ApiException implements Exception {
  late String message;

  ApiException.fromDioError(DioException dioError) {
    switch (dioError.type) {
      case DioExceptionType.cancel:
        message = "ကွန်ရက်ချိတ်ဆက်မှု ရပ်တန့်သွားပါသည်။";
        break;
      case DioExceptionType.connectionTimeout:
        message = "ဆာဗာနှင့် ချိတ်ဆက်ချိန် ကြာမြင့်နေပါသည်။";
        break;
      case DioExceptionType.receiveTimeout:
        message = "ဒေတာလက်ခံရရှိမှု ကြာမြင့်နေပါသည်။";
        break;
      case DioExceptionType.badResponse:
        message = _handleError(
          dioError.response?.statusCode,
          dioError.response?.data,
        );
        break;
      case DioExceptionType.connectionError:
        message = "အင်တာနက် ကွန်ရက် ချိတ်ဆက်ထားခြင်း မရှိပါ။";
        break;
      default:
        message = "မသိရှိရသော အမှားတစ်ခု ဖြစ်ပေါ်နေပါသည်။";
        break;
    }
  }

  String _handleError(int? statusCode, dynamic error) {
    if ((statusCode ?? 0) >= 500) {
      return "ဆာဗာပိုင်းဆိုင်ရာ အမှားအယွင်း ဖြစ်ပေါ်နေပါသည်။";
    }
    if (error['message'] != null) {
      return error['message'];
    }
    return "အမှားအယွင်းတစ်ခုခု ဖြစ်ပေါ်နေပါသည်။";
    // switch (statusCode) {
    //   case 400:
    //     return error['message'] ?? "Bad request";
    //   case 401:
    //     return "အကောင့်ဝင်ရောက်မှု သက်တမ်းကုန်ဆုံးသွားပါပြီ။ ပြန်လည်ဝင်ရောက်ပါ။";
    //   case 403:
    //     return "ဤလုပ်ဆောင်ချက်ကို လုပ်ဆောင်ခွင့် မရှိပါ။";
    //   case 404:
    //     return "ရှာဖွေနေသော အချက်အလက် မတွေ့ရှိပါ။";
    //   case 500 || 502:
    //     return "ဆာဗာပိုင်းဆိုင်ရာ အမှားအယွင်း ဖြစ်ပေါ်နေပါသည်။";
    //   default:
    //     return "အမှားအယွင်းတစ်ခုခု ဖြစ်ပေါ်နေပါသည်။";
    // }
  }

  @override
  String toString() => message;
}
