import 'package:dio/dio.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class DioClient {
  late Dio _dio;

  // Singleton Pattern ကို အသုံးပြုထားခြင်း
  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;

  DioClient._internal() {
    // BaseOptions များကို သတ်မှတ်ခြင်း
    BaseOptions options = BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(
        milliseconds: ApiConstants.connectionTimeout,
      ),
      receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeout),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Accept-Encoding': 'gzip',
      },
    );

    _dio = Dio(options);

    // Interceptors များကို ထည့်သွင်းခြင်း (Token ကိုင်တွယ်ခြင်း၊ Logging)
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // SharedPreference မှ Token ကို ယူပြီး Header တွင် ထည့်သွင်းခြင်း
          final String? token = await SpServices.token;

          if (token != null) {
            options.headers['Token'] = token;
          }

          // Console မှာ Request Info ကို ပြသခြင်း
          printDebugLog(
            tag: "🌍 [REQUEST]",
            log: "${options.method} ${options.path}",
          );

          printDebugLog(tag: "Headers", log: options.headers);

          return handler.next(options);
        },
        onResponse: (response, handler) {
          // Console မှာ Response Info ကို ပြသခြင်း
          printDebugLog(
            tag: "✅ [RESPONSE] ${response.statusCode}",
            log: response.requestOptions.path,
          );
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          // Error တက်ပါက Global Handling (ApiException) အတွက် ပြင်ဆင်ခြင်း
          printDebugLog(
            tag: "❌ [ERROR] ${error.response?.statusCode}",
            log: error.message,
          );
          return handler.next(error);
        },
      ),
    );
  }

  // =========================================================
  //                       API METHODS
  // =========================================================

  /// GET Method: Server မှ Data များကို ဆွဲယူခြင်း
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// POST Method: Server သို့ Data များကို ပို့တင်ခြင်း
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// PUT Method: ရှိပြီးသား Data များကို အလုံးစုံ အစားထိုး ပြင်ဆင်ခြင်း
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// PATCH Method: ရှိပြီးသား Data များကို တစ်စိတ်တစ်ပိုင်း ပြင်ဆင်ခြင်း
  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// DELETE Method: Server မှ Data များကို ဖျက်ပစ်ခြင်း
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
