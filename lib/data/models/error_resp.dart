import 'dart:convert';

ErrorResp codeMessageResponseFromJson(String str) =>
    ErrorResp.fromJson(jsonDecode(str));

class ErrorResp {
  final dynamic code;
  final String? message;
  final String? baseUrl;
  ErrorResp({this.code, this.message, this.baseUrl});

  factory ErrorResp.fromJson(Map<dynamic, dynamic> json) => ErrorResp(
    code: json['code'],
    message: json['message'],
    baseUrl: json['base_url'],
  );
}
