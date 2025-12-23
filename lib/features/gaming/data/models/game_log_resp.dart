class GameLogResp {
  dynamic code;
  String? message;
  List<GameData>? data;
  GameLogResp({this.code, this.message, this.data});

  factory GameLogResp.fromJson(Map<dynamic, dynamic> json) => GameLogResp(
    code: json['code'],
    message: json['message'],
    data: json['data'] == null ? null : _parseMapToList(json['data']),
  );
}

List<GameData> _parseMapToList(Map<dynamic, dynamic> json) {
  List<GameData> list = [];
  json.forEach((key, value) {
    list.add(GameData.fromJson(key, value));
  });
  return list;
}

class GameData {
  String? date;
  List<GameLogDataModel> eveningList;
  List<GameLogDataModel> morningList;
  int? eBetAmount;
  int? eCommession;
  int? eCharge;
  int? eWin;
  int? mBetAmount;
  int? mCommession;
  int? mCharge;
  int? mWin;
  int? mWinR;
  GameData({
    this.date,
    required this.eveningList,
    required this.morningList,
    this.eBetAmount,
    this.eCommession,
    this.eCharge,
    this.mBetAmount,
    this.mCommession,
    this.mCharge,
    this.eWin,
    this.mWin,
    this.mWinR,
  });

  factory GameData.fromJson(String? date, Map<dynamic, dynamic> json) =>
      GameData(
        date: date,
        eveningList: json['evening'] == null
            ? []
            : List<GameLogDataModel>.from(
                json['evening'].map((x) => GameLogDataModel.fromJson(x)),
              ),
        morningList: json['morning'] == null
            ? []
            : List<GameLogDataModel>.from(
                json['morning'].map((x) => GameLogDataModel.fromJson(x)),
              ),
        eBetAmount: json['evening_bet_amount'] ?? 0,
        eCommession: json['evening_commession'] ?? 0,
        eCharge: json['evening_charge'] ?? 0,
        mBetAmount: json['morning_bet_amount'] ?? 0,
        mCommession: json['morning_commession'] ?? 0,
        mCharge: json['morning_charge'] ?? 0,
        eWin: json['evening_win'] ?? 0,
        mWin: json['morning_win'] ?? 0,
        mWinR: json['morning_win_r'] ?? 0,
      );

  /// တစ်ရက်ချင်းစီအလိုက် Morning/Evening ခွဲထုတ်ပေးသော Logic
  Map<String, Map<String, List<GameLogDataModel>>> groupBetsByDate() {
    Map<String, Map<String, List<GameLogDataModel>>> grouped = {};

    // ၁။ မနက်ပိုင်းစာရင်းများကို Group ဖွဲ့ခြင်း
    for (var log in morningList) {
      if (log.date == null) continue;
      // DateTime ကို String ရက်စွဲသီးသန့် (yyyy-MM-dd) ပြောင်းယူခြင်း
      String dateKey = log.date!.toIso8601String().split('T')[0];

      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = {'morning': [], 'evening': []};
      }
      grouped[dateKey]!['morning']!.add(log);
    }

    // ၂။ ညနေပိုင်းစာရင်းများကို Group ဖွဲ့ခြင်း
    for (var log in eveningList) {
      if (log.date == null) continue;
      String dateKey = log.date!.toIso8601String().split('T')[0];

      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = {'morning': [], 'evening': []};
      }
      grouped[dateKey]!['evening']!.add(log);
    }

    // ၃။ ရက်စွဲများကို အသစ်ဆုံးမှ အဟောင်းအတိုင်း Sort လုပ်ခြင်း
    var sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    Map<String, Map<String, List<GameLogDataModel>>> sortedResult = {};
    for (var key in sortedKeys) {
      sortedResult[key] = grouped[key]!;
    }

    return sortedResult;
  }
}

class GameLogDataModel {
  List<GameBetModel> logs;
  int? totalAmount;
  int? totalBetAmount;
  DateTime? date;
  String? status;
  int? p;
  int? r;
  int? commession;
  String? note;

  GameLogDataModel({
    required this.logs,
    this.totalAmount,
    this.totalBetAmount,
    this.date,
    this.status,
    this.p,
    this.r,
    this.commession,
    this.note,
  });

  factory GameLogDataModel.fromJson(Map<String, dynamic> json) =>
      GameLogDataModel(
        totalBetAmount: json['total_bet_amount'] ?? 0,
        totalAmount: json['total_amount'] ?? 0,
        date: DateTime.tryParse(json['date'] ?? '') == null
            ? null
            : DateTime.parse(json['date']).toLocal(),
        status: json['status'],
        p: json['p'] ?? 0,
        r: json['r'] ?? 0,
        commession: json['commession'] ?? 0,
        note: json['note'],
        logs: json['bet'] == null
            ? []
            : List<GameBetModel>.from(
                json['bet'].map((x) => GameBetModel.fromJson(x)),
              ),
      );
}

class GameBetModel {
  String? number;
  int? amount;
  int? p;
  int? r;

  GameBetModel({this.number, this.amount, this.p, this.r});

  factory GameBetModel.fromJson(Map<String, dynamic> json) => GameBetModel(
    number: json['number'],
    amount: json['amount'],
    p: json['p'],
    r: json['r'],
  );
}
