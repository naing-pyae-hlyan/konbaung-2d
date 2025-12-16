class GameRoundDigits {
  static final List<Map<String, List<String>>> allRoundNumbers = [
    _zeroMap,
    _oneMap,
    _twoMap,
    _threeMap,
    _fourMap,
    _fiveMap,
    _sixMap,
    _sevenMap,
    _eightMap,
    _nineMap,
  ];

  static final Map<String, List<String>> _zeroMap = {'0 ပါတ်': _roundZero};
  static final Map<String, List<String>> _oneMap = {'1 ပါတ်': _roundOne};
  static final Map<String, List<String>> _twoMap = {'2 ပါတ်': _roundTwo};
  static final Map<String, List<String>> _threeMap = {'3 ပါတ်': _roundThree};
  static final Map<String, List<String>> _fourMap = {'4 ပါတ်': _roundFour};
  static final Map<String, List<String>> _fiveMap = {'5 ပါတ်': _roundFive};
  static final Map<String, List<String>> _sixMap = {'6 ပါတ်': _roundSix};
  static final Map<String, List<String>> _sevenMap = {'7 ပါတ်': _roundSeven};
  static final Map<String, List<String>> _eightMap = {'8 ပါတ်': _roundEight};
  static final Map<String, List<String>> _nineMap = {'9 ပါတ်': _roundNine};

  /// for bet 2 custom keyboard
  ///
  ///
  static List<String> getFirstNumberWithRoundNumber(dynamic first) {
    List<String> arr = [];
    switch (int.parse('$first')) {
      case 0:
        arr = zeroMap.values.first;
        break;
      case 1:
        arr = oneMap.values.first;
        break;
      case 2:
        arr = twoMap.values.first;
        break;
      case 3:
        arr = threeMap.values.first;
        break;
      case 4:
        arr = fourMap.values.first;
        break;
      case 5:
        arr = fiveMap.values.first;
        break;
      case 6:
        arr = sixMap.values.first;
        break;
      case 7:
        arr = sevenMap.values.first;
        break;
      case 8:
        arr = eightMap.values.first;
        break;
      case 9:
        arr = nineMap.values.first;
        break;
    }

    return arr;
  }

  static final Map<int, List<String>> zeroMap = {0: _roundZero};
  static final Map<int, List<String>> oneMap = {1: _roundOne};
  static final Map<int, List<String>> twoMap = {2: _roundTwo};
  static final Map<int, List<String>> threeMap = {3: _roundThree};
  static final Map<int, List<String>> fourMap = {4: _roundFour};
  static final Map<int, List<String>> fiveMap = {5: _roundFive};
  static final Map<int, List<String>> sixMap = {6: _roundSix};
  static final Map<int, List<String>> sevenMap = {7: _roundSeven};
  static final Map<int, List<String>> eightMap = {8: _roundEight};
  static final Map<int, List<String>> nineMap = {9: _roundNine};

  static const List<String> _roundZero = [
    '00',
    '01',
    '02',
    '03',
    '04',
    '05',
    '06',
    '07',
    '08',
    '09',
    '10',
    '20',
    '30',
    '40',
    '50',
    '60',
    '70',
    '80',
    '90',
  ];

  static const List<String> _roundOne = [
    '01',
    '10',
    '11',
    '12',
    '13',
    '14',
    '15',
    '16',
    '17',
    '18',
    '19',
    '21',
    '31',
    '41',
    '51',
    '61',
    '71',
    '81',
    '91',
  ];

  static const List<String> _roundTwo = [
    '02',
    '12',
    '20',
    '21',
    '22',
    '23',
    '24',
    '25',
    '26',
    '27',
    '28',
    '29',
    '32',
    '42',
    '52',
    '62',
    '72',
    '82',
    '92',
  ];

  static const List<String> _roundThree = [
    '03',
    '13',
    '23',
    '30',
    '31',
    '32',
    '33',
    '34',
    '35',
    '36',
    '37',
    '38',
    '39',
    '43',
    '53',
    '63',
    '73',
    '83',
    '93',
  ];

  static const List<String> _roundFour = [
    '04',
    '14',
    '24',
    '34',
    '40',
    '41',
    '42',
    '43',
    '44',
    '45',
    '46',
    '47',
    '48',
    '49',
    '54',
    '64',
    '74',
    '84',
    '94'
  ];

  static const List<String> _roundFive = [
    '05',
    '15',
    '25',
    '35',
    '45',
    '50',
    '51',
    '52',
    '53',
    '54',
    '55',
    '56',
    '57',
    '58',
    '59',
    '65',
    '75',
    '85',
    '95',
  ];

  static const List<String> _roundSix = [
    '06',
    '16',
    '26',
    '36',
    '46',
    '56',
    '60',
    '61',
    '62',
    '63',
    '64',
    '65',
    '66',
    '67',
    '68',
    '69',
    '76',
    '86',
    '96',
  ];

  static const List<String> _roundSeven = [
    '07',
    '17',
    '27',
    '37',
    '47',
    '57',
    '67',
    '70',
    '71',
    '72',
    '73',
    '74',
    '75',
    '76',
    '77',
    '78',
    '79',
    '87',
    '97',
  ];

  static const List<String> _roundEight = [
    '08',
    '18',
    '28',
    '38',
    '48',
    '58',
    '68',
    '78',
    '80',
    '81',
    '82',
    '83',
    '84',
    '85',
    '86',
    '87',
    '88',
    '89',
    '98',
  ];

  static const List<String> _roundNine = [
    '09',
    '19',
    '29',
    '39',
    '49',
    '59',
    '69',
    '79',
    '89',
    '90',
    '91',
    '92',
    '93',
    '94',
    '95',
    '96',
    '97',
    '98',
    '99',
  ];
}
