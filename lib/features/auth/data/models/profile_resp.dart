enum ProfileNotifyType { notify1, notify2, notify3 }

class ProfileResp {
  ProfileResp({this.code, this.message, this.data});

  dynamic code;
  String? message;
  ProfileData? data;

  factory ProfileResp.fromJson(Map<dynamic, dynamic> json) => ProfileResp(
    code: json["code"] == null ? null : json['code'],
    message: json["message"] == null ? null : json['message'],
    data: json['data'] == null ? null : ProfileData.fromJson(json["data"]),
  );
}

class ProfileData {
  ProfileData({
    this.name,
    this.phone,
    this.gem,
    this.profileUrl,
    this.announcement,
    this.announcementUrl,
    this.limittedText2D,
    this.limittedText3D,
    this.status2D = true,
    this.status3D = true,
    this.reasonOfClosed2D = "",
    this.reasonOfClosed3D = "",
  });

  String? name;
  String? phone;
  String? gem;
  String? profileUrl;
  String? announcement;
  String? announcementUrl;
  String? limittedText2D;
  String? limittedText3D;
  bool status2D;
  bool status3D;
  String reasonOfClosed2D;
  String reasonOfClosed3D;

  String getNotify(ProfileNotifyType type) {
    switch (type) {
      case ProfileNotifyType.notify1:
        return announcement ?? '';
      case ProfileNotifyType.notify2:
        return limittedText2D ?? '';
      case ProfileNotifyType.notify3:
        return limittedText3D ?? '';
    }
  }

  factory ProfileData.fromJson(Map<String, dynamic> json) => ProfileData(
    name: json["name"] ?? '',
    phone: json["phone"],
    gem: json["gem"] ?? '0',
    profileUrl: json['profile_url'],
    announcement: json['notify'],
    announcementUrl: json["notify_url"],
    limittedText2D: json['notify2'],
    limittedText3D: json['notify3'],
    status2D: json['2d_status']?.toString() == '1',
    status3D: json['3d_status']?.toString() == '1',
    reasonOfClosed2D:
        json["2d_des"] ??
        "ယနေ့ ပိတ်ရက်ဖြစ်သောကြောင့် 2D ပိတ်ပါသည်။"
            "ကြွရောက် ချီးမြှင့်၊အားပေးကြသော ဖောက်သည်များအားလုံး စည်းပွားလာဘ်လာဘ ဒီရေအလားကြီးပွားတိုးတက်ပါစေ။",
    reasonOfClosed3D:
        json["3d_des"] ??
        "ယနေ့ ပိတ်ရက်ဖြစ်သောကြောင့် 3D ပိတ်ပါသည်။"
            "ကြွရောက် ချီးမြှင့်၊အားပေးကြသော ဖောက်သည်များအားလုံး စည်းပွားလာဘ်လာဘ ဒီရေအလားကြီးပွားတိုးတက်ပါစေ။",
  );
}
