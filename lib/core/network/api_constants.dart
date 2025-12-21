class ApiConstants {
  // Base URL (Server လိပ်စာ)
  static const String baseUrl = "https://shwebo2d.com/api";

  // Auth Endpoints
  static const String login = "/login";
  static const String register = "/register";
  static const String profile = "/profile";
  static const String forget = "/verify";

  static const String agentList = "/agent-list";
  static const String bet2D = "/2";
  static const String bet3D = "/3";

  static const String log2D = '/log-2';
  static const String log3D = '/log-3';

  static const String live2D = '/live';
  static const String limittedNumber = '/available-list';

  static const String monToFri = '/live-weekly';

  static const String result = '/result';

  static const String winner = '/wi';

  static const String notification = '/noti';

  static const String lotteryInfo = '/info-lot';

  static const String lotteryCheck = '/check-lot';

  static const String lotteryBet = '/lot';

  static const String lotteryLog = '/log-lot';

  static const String wallet = '/request';

  // Timeouts
  static const int receiveTimeout = 15000; // 15 seconds
  static const int connectionTimeout = 15000;
}
