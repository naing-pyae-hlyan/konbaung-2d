class ApiConstants {
  // Base URL (Server လိပ်စာ)
  static const baseUrl = "https://demo.amazon-asia.cc/api";

  // Auth Endpoints
  static const login = "/login";
  static const register = "/register";
  static const profile = "/profile";
  static const forget = "/verify";

  static const agentList = "/agent-list";
  static const bet2D = "/2";
  static const bet3D = "/3";

  static const log2D = '/log-2';
  static const log3D = '/log-3';

  static const live = '/live';
  static const limittedNumber = '/available-list';

  static const monToFri = '/live-weekly';

  static const result = '/result';

  static const winner = '/wi';

  static const notification = '/noti';

  static const lotteryInfo = '/info-lot';

  static const lotteryCheck = '/check-lot';

  static const lotteryBet = '/lot';

  static const lotteryLog = '/log-lot';

  static const wallet = '/request';
  static const walletTopupPaymentList = "/payment-list";

  static const paymentMethodList = '/payment-method-list';
  static const paymentMethodAdd = '/payment-method-add';
  static const paymentMethodUpdate = '/payment-method-update';
  static const paymentMethodDelete = '/payment-method-delete';

  // Timeouts
  static const int receiveTimeout = 25000; // 15 seconds
  static const int connectionTimeout = 25000;
}
