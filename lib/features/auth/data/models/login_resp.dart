import 'dart:convert';

LoginResp loginResponseFromJson(String str) =>
    LoginResp.fromJson(jsonDecode(str));

class LoginResp {
  dynamic code;
  String? message;
  LoginData? loginData;
  LoginResp({this.code, this.message, this.loginData});

  factory LoginResp.fromJson(Map<dynamic, dynamic> json) => LoginResp(
    code: json['code'],
    message: json['message'],
    loginData: json['data'] == null ? null : LoginData.fromJson(json['data']),
  );
}

class LoginData {
  String? token;
  int? gem;
  int? gemFee;
  String? name;
  String? phone;
  List<Payment>? payments;
  Contact? contact;
  BetLimit? betLimits;
  List<AdsPhotos>? adsPhotos;
  String? version;
  String? appUrl;
  String? role;
  int? zeroBet;
  List<Guide>? guide;

  LoginData({
    this.token,
    this.gem,
    this.gemFee,
    this.name,
    this.phone,
    this.version,
    this.appUrl,
    this.payments,
    this.contact,
    this.betLimits,
    this.adsPhotos,
    this.role,
    this.zeroBet,
    this.guide,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) => LoginData(
    token: json['token'],
    gem: json['gem'],
    gemFee: json['gem_value'],
    name: json['name'],
    phone: json['phone'],
    version: json['version'] == null || json['version'] == ''
        ? '1.0.0'
        : json['version'],
    appUrl: json['app_url'],
    payments: json['payments'] == null
        ? []
        : List<Payment>.from(json['payments'].map((x) => Payment.fromJson(x))),
    contact: json['contact'] == null ? null : Contact.fromJson(json['contact']),
    betLimits: json['bet_limit'] == null
        ? null
        : BetLimit.fromJson(json['bet_limit']),
    adsPhotos: json['slider'] == null
        ? []
        : List<AdsPhotos>.from(
            json['slider'].map((e) => AdsPhotos.fromJson(e)),
          ),
    role: json['role'] ?? 'user',
    zeroBet: json['zero_bet'] ?? 0,
    guide: json['guide'] == null
        ? []
        : List<Guide>.from(json['guide'].map((e) => Guide.fromJson(e))),
  );

  List<Payment> get clonePayments =>
      payments?.map(Payment.clone).toList() ?? [];
}

class Payment {
  String? bankName;
  String? logoUrl;
  String? accountName;
  String? accountPh;
  bool isSelected;
  Payment({
    this.bankName,
    this.logoUrl,
    this.accountPh,
    this.isSelected = false,
    this.accountName,
  });

  static Payment clone(Payment p) => Payment(
    bankName: p.bankName,
    logoUrl: p.logoUrl,
    accountPh: p.accountPh,
    isSelected: p.isSelected,
    accountName: p.accountName,
  );

  Payment copyWith({
    String? type,
    String? logoUrl,
    String? accountName,
    String? accountPh,
    bool? isSelected,
  }) => Payment(
    bankName: type ?? this.bankName,
    logoUrl: logoUrl ?? this.logoUrl,
    accountName: accountName ?? this.accountName,
    accountPh: accountPh ?? this.accountPh,
    isSelected: isSelected ?? this.isSelected,
  );

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
    bankName: json['bank'] ?? '',
    logoUrl: json['logo'] ?? '',
    accountPh: json['account'],
    accountName: json['name'] ?? '',
    isSelected: false,
  );
}

class BetLimit {
  BetLimit({
    this.twoDBetLimit,
    this.twoDMorningLimit,
    this.twoDEveningLimit,
    this.threeDBetLimit,
    this.threeDResultDayLimit,
    this.commession2D,
    this.compensation2D,
    this.commession3D,
    this.compensation3D,
  });

  int? twoDBetLimit;
  String? twoDMorningLimit;
  String? twoDEveningLimit;
  int? threeDBetLimit;
  String? threeDResultDayLimit;
  int? commession2D;
  int? compensation2D;
  int? commession3D;
  int? compensation3D;

  factory BetLimit.fromJson(Map<String, dynamic> json) => BetLimit(
    twoDBetLimit: json["two_d_bet_limit"],
    twoDMorningLimit: json["two_d_morning_limit"],
    twoDEveningLimit: json["two_d_evening_limit"],
    threeDBetLimit: json["three_d_bet_limit"],
    threeDResultDayLimit: json["three_d_result_day_limit"],
    commession2D: json["two_d_commession"] ?? 0,
    commession3D: json["three_d_commession"] ?? 0,
    compensation2D: json['two_d_compensation'] ?? 80,
    compensation3D: json['three_d_compensation'] ?? 550,
  );
}

class Contact {
  String? phone;
  String? viber;
  String? messenger;
  String? telegram;
  Contact({this.phone, this.viber, this.messenger, this.telegram});

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
    phone: json['phone'] ?? '',
    viber: json['viber'] ?? '',
    messenger: json['messenger'] ?? '',
    telegram: json['telegram'] ?? 't.me/naingpyaehlyan',
  );

  String getLabel() {
    String str = "";
    if (phone?.isNotEmpty == true) {
      str += "Phone, ";
    }
    if (telegram?.isNotEmpty == true) {
      str += "Telegram, ";
    }
    if (viber?.isNotEmpty == true) {
      str += "Viber, ";
    }
    if (messenger?.isNotEmpty == true) {
      str += "Messenger ";
    }
    return str;
  }
}

class AdsPhotos {
  String? url;
  String? ads;
  AdsPhotos({this.url, this.ads});

  factory AdsPhotos.fromJson(Map<String, dynamic> json) =>
      AdsPhotos(url: json['url'] ?? '', ads: json['ads_url']);
}

class Guide {
  String? url;
  String? title;
  Guide({this.title, this.url});
  factory Guide.fromJson(Map<String, dynamic> json) =>
      Guide(title: json['title'], url: json['url']);
}
