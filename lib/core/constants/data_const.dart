import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/limitted_numbers_model.dart';

const String dia = '💎';
const String appName = 'Shwebo2D';
const int atLeaseBetAmt = 50;
const String atLeaseBetAmtBurmese = "၅၀ကျပ်";
const List<int> threeDNumbersList = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
const List<String> threeDddNumberList = [
  '111',
  '222',
  '333',
  '444',
  '555',
  '666',
  '777',
  '888',
  '999',
  '000\n',
];
const List<String> threeDHundredList = [
  '100\n',
  '200\n',
  '300\n',
  '400\n',
  '500\n',
  '600\n',
  '700\n',
  '800\n',
  '900\n',
];

// final List<KeyVal<String, int>> topupAmountList = [
//   KeyVal(key: '1000\n', value: 1000),
//   KeyVal(key: '2000\n', value: 2000),
//   KeyVal(key: '3000\n', value: 3000),
//   KeyVal(key: '5000\n', value: 5000),
//   KeyVal(key: '10000\n', value: 10000),
//   KeyVal(key: '15000\n', value: 15000),
//   KeyVal(key: '20000\n', value: 20000),
//   KeyVal(key: '30000\n', value: 30000),
//   KeyVal(key: '50000\n', value: 50000),
//   KeyVal(key: '100000\n', value: 100000),
//   KeyVal(key: '150000\n', value: 150000),
//   KeyVal(key: '200000\n', value: 250000),
// ];

// ProfileData tempProfile = ProfileData(
//   name: 'အကောင့်ဝင်မည်',
//   phone: '***********',
//   gem: '0',
// );

// TwoDLiveData tempLiveResp = TwoDLiveData(
//   last3D: '---',
//   last3Ddate: DateTime.now().toLocal(),
//   next3Ddate: DateTime.now().toLocal(),
//   m2D: '--',
//   mInternet: '--',
//   mModern: '--',
//   e2D: '--',
//   eInternet: '--',
//   eModern: '--',
//   live: '--',
//   liveSet: '------',
//   liveValue: '------',
//   status: '--',
//   part: '--',
//   lastUpdate: DateTime.now().toLocal(),
// );

// TwoDWeeklyData tempWeeklyData = TwoDWeeklyData(
//   mon: default2DWeeklyMorningEvening,
//   tue: default2DWeeklyMorningEvening,
//   wed: default2DWeeklyMorningEvening,
//   thu: default2DWeeklyMorningEvening,
//   fri: default2DWeeklyMorningEvening,
// );

const List<String> allMmNumbers = [
  '၀',
  '၁',
  '၂',
  '၃',
  '၄',
  '၅',
  '၆',
  '၇',
  '၈',
  '၉',
];

const List<String> all0to9Numbers = [
  '0',
  '1',
  '2',
  '3',
  '4',
  '5',
  '6',
  '7',
  '8',
  '9',
];

final LimittedNumbersData tempLimittedNumbersData = LimittedNumbersData(
  title: 'ပြည့်ကဏန်းစာရင်း',
  limittedNumbers: List.generate(
    100,
    (index) => LimittedNumber(
      number: index <= 9 ? '0$index' : '$index',
      color: Colors.white,
      available: 100,
    ),
  ),
  colorDescriptions: [],
  updated: DateTime.now().toLocal(),
);

List<String> paymentToExamplePhtos(Payment payment) {
  if (payment.type.toString().toLowerCase().contains('kbz')) {
    return kPayExample;
  } else if (payment.type.toString().toLowerCase().contains('wave')) {
    return wavePayExample;
  } else {
    return [];
  }
}

const List<String> kPayExample = [
  'assets/images/kpay1.jpg',
  'assets/images/kpay2.jpg',
  'assets/images/kpay3.jpg',
];

const List<String> wavePayExample = [
  'assets/images/wave1.jpg',
  'assets/images/wave2.jpg',
];

const String twoDCopyPasteExample =
    '32.37.17.68.18=10000&7000\n'
    '32.37.17.68.18=10000&7000\n'
    '32/45/ 10000/5000\n'
    '32/45/ 10000/'
    '22.68.18=10000&7000\n'
    '22/68/18R10000\n'
    '12/34/54.65,68R10000\n'
    '12/34/54/65/68 10000\n'
    '12/34/54.65,68=10000\n'
    '12/34/54.65,68=10000R5000\n'
    '12/34/54.65,68 10000R5000\n'
    '12/34/54.65,68 10000/5000\n'
    '12/34/54.65,68-10000/5000\n'
    '12/34/54.65,68-10000R5000\n'
    'ပါဝါ ၁၀၀၀၀\n'
    'နက္ခ ၁၀၀၀၀\n'
    'အပူး ၁၀၀၀၀\n'
    'စုံစုံ ၁၀၀၀၀\n'
    'မမ ၁၀၀၀၀\n'
    'စုံမ ၁၀၀၀၀\n'
    'မစုံ ၁၀၀၀၀\n'
    'စုံပူး ၁၀၀၀၀\n'
    'မပူး ၁၀၀၀၀\n'
    'ညီနောင် ၁၀၀၀၀\n'
    '123ထိပ် ၁၀၀၀၀\n'
    '123နောက် ၁၀၀၀၀\n'
    '123ဘရိတ် ၁၀၀၀၀\n';
