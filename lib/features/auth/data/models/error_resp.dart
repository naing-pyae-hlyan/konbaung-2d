import 'dart:convert';

ErrorResp codeMessageResponseFromJson(String str) =>
    ErrorResp.fromJson(jsonDecode(str));

class ErrorResp {
  final dynamic code;
  final String? message;
  final String? baseUrl;
  final String? otpCode;
  ErrorResp({this.code, this.message, this.baseUrl, this.otpCode});

  factory ErrorResp.fromJson(Map<dynamic, dynamic> json) => ErrorResp(
    code: json['code'],
    message: json['message'],
    baseUrl: json['base_url'],
    otpCode: json['auth'] ?? json['otp'],
  );

  ErrorResp copyWith({
    dynamic code,
    String? message,
    String? baseUrl,
    String? otpCode,
  }) => ErrorResp(
    code: code ?? this.code,
    message: message ?? this.message,
    baseUrl: baseUrl ?? this.baseUrl,
    otpCode: otpCode ?? this.otpCode,
  );
}
