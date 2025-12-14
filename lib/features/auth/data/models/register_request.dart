class AuthRequestParam {
  final String? name;
  final String? phone;
  final String? password;
  final String? deviceId;
  final String? otp; 
  AuthRequestParam({
    required this.name,
    required this.phone,
    required this.password,
    required this.deviceId,
    required this.otp, 
  });

  Map<String, dynamic> toJson() => {
    if (name?.isNotEmpty == true) "name": name,
    if (password?.isNotEmpty == true) "password": password,
    if (otp?.isNotEmpty == true) "auth": otp,
    "phone": phone,
    "device_id": deviceId,
  };

  AuthRequestParam copyWith({
    String? name,
    String? phone,
    String? password,
    String? deviceId,
    String? otp,
    int? requestCount,
  }) => AuthRequestParam(
    name: name ?? this.name,
    phone: phone ?? this.phone,
    password: password ?? this.password,
    deviceId: deviceId ?? this.deviceId,
    otp: otp ?? this.otp, 
  );
}
