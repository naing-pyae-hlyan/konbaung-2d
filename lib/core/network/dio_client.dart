import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:shwebo2d_v2/core_exp.dart';

// Conditional import: on IO platforms this resolves to the IO adapter, on web
// it resolves to a stub that returns null. This avoids importing `dart:io`
// on web builds which would fail compilation.
import 'http_adapter_stub.dart' if (dart.library.io) 'http_adapter_io.dart';

class DioClient {
  late Dio _dio;
  String? _cachedToken;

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

    // Create a platform-specific adapter when available (only on IO platforms).
    final adapter = createAdapter();
    if (adapter != null) {
      _dio.httpClientAdapter = adapter;
    }

    // Interceptors များကို ထည့်သွင်းခြင်း (Token ကိုင်တွယ်ခြင်း၊ Logging)
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Use cached token when available to avoid SharedPreferences I/O on
          // every request. If not cached yet, fetch and cache it.
          if (options.path.endsWith("live")) {
            options.headers['Token'] = "121212";
          } else if (!options.path.endsWith("login") &&
              !options.path.endsWith("register") &&
              !options.path.endsWith("verify")) {
            final String? token = _cachedToken ?? await SpServices.token;
            if (token != null) {
              _cachedToken = token;
              options.headers['Token'] = token;
            }
          } else {
            _cachedToken = null;
          }

          // 1. Default User-Agent ကို ရယူခြင်း (ရှိရင်)
          final defaultUserAgent =
              options.headers['User-Agent'] as String? ?? 'Flutter-Client';

          // 2. တန်ဖိုးအသစ်ကို ပူးတွဲခြင်း
          options.headers['User-Agent'] = '$defaultUserAgent (beo)';

          // Console မှာ log ထုတ်ကြည့်ရင် ပိုရှင်းပါလိမ့်မယ်။
          printDebugLog(
            tag: "User-Agents",
            log: "${options.headers['User-Agent']}",
          );

          // Console logs only in debug builds (avoid overhead in release)

          printDebugLog(
            tag: options.method,
            log: "${options.baseUrl}${options.path}",
          );
          printDebugLog(tag: "Request Headers", log: options.headers);
          printDebugLog(tag: "Request Body", log: options.data);
          printDebugLog(tag: "Request Param", log: options.queryParameters);
          return handler.next(options);
        },
        onResponse: (response, handler) {
          printDebugLog(
            tag: "Response ${response.statusCode}",
            log: response.data,
          );
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          printDebugLog(
            tag: "Response Error ${error.response?.statusCode}",
            log: error.response?.data ?? error.message,
          );

          return handler.next(error);
        },
      ),
    );

    _dio.interceptors.add(
      RetryInterceptor(
        dio: _dio,
        retries: 2,
        retryDelays: const [Duration(milliseconds: 300), Duration(seconds: 1)],
        logPrint: print,
        retryEvaluator: (DioException err, int attempt) {
          // Don't retry non-idempotents:
          final method = err.requestOptions.method.toUpperCase();
          if (method != 'GET' && method != 'HEAD') return false;

          // Retry network errors and server errors:
          if (err.type == DioExceptionType.connectionTimeout ||
              err.type == DioExceptionType.receiveTimeout ||
              err.type == DioExceptionType.sendTimeout ||
              err.type == DioExceptionType.connectionError) {
            return true;
          }

          final status = err.response?.statusCode ?? 0;
          if (status >= 500) return false; // server errors
          return false; // no retry for 4xx client errors (e.g., 401, 422)
        },
      ),
    );
  }

  /// Update the cached token (useful after login/logout so we avoid
  /// SharedPreferences I/O on every request)
  void updateToken(String? token) {
    _cachedToken = token;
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
