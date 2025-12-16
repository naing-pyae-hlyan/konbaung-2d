class GameBreakDigits {
  static final List<Map<String, List<String>>> allBreakNumbers = [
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

  static final Map<String, List<String>> _zeroMap = {'0/10 ဘရိတ်': _breakZero};
  static final Map<String, List<String>> _oneMap = {'1/11 ဘရိတ်': _breakOne};
  static final Map<String, List<String>> _twoMap = {'2/12 ဘရိတ်': _breakTwo};
  static final Map<String, List<String>> _threeMap = {
    '3/13 ဘရိတ်': _breakThree,
  };
  static final Map<String, List<String>> _fourMap = {'4/14 ဘရိတ်': _breakFour};
  static final Map<String, List<String>> _fiveMap = {'5/15 ဘရိတ်': _breakFive};
  static final Map<String, List<String>> _sixMap = {'6/16 ဘရိတ်': _breakSix};
  static final Map<String, List<String>> _sevenMap = {
    '7/17 ဘရိတ်': _breakSeven,
  };
  static final Map<String, List<String>> _eightMap = {
    '8/18 ဘရိတ်': _breakEight,
  };
  static final Map<String, List<String>> _nineMap = {'9/19 ဘရိတ်': _breakNine};

  /// for bet 2 custom keyboard
  ///
  ///
  static List<String> getFirstNumberWithBreakNumber(dynamic first) {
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

  static final Map<int, List<String>> zeroMap = {0: _breakZero};
  static final Map<int, List<String>> oneMap = {1: _breakOne};
  static final Map<int, List<String>> twoMap = {2: _breakTwo};
  static final Map<int, List<String>> threeMap = {3: _breakThree};
  static final Map<int, List<String>> fourMap = {4: _breakFour};
  static final Map<int, List<String>> fiveMap = {5: _breakFive};
  static final Map<int, List<String>> sixMap = {6: _breakSix};
  static final Map<int, List<String>> sevenMap = {7: _breakSeven};
  static final Map<int, List<String>> eightMap = {8: _breakEight};
  static final Map<int, List<String>> nineMap = {9: _breakNine};

  static const List<String> _breakZero = [
    '00',
    '19',
    '28',
    '37',
    '46',
    '55',
    '64',
    '73',
    '82',
    '91',
  ];

  static const List<String> _breakOne = [
    '01',
    '10',
    '29',
    '38',
    '47',
    '56',
    '65',
    '74',
    '83',
    '92',
  ];

  static const List<String> _breakTwo = [
    '02',
    '11',
    '20',
    '39',
    '48',
    '57',
    '66',
    '75',
    '84',
    '93',
  ];

  static const List<String> _breakThree = [
    '03',
    '12',
    '21',
    '30',
    '49',
    '58',
    '67',
    '76',
    '85',
    '94',
  ];

  static const List<String> _breakFour = [
    '04',
    '13',
    '22',
    '31',
    '40',
    '59',
    '68',
    '77',
    '86',
    '95',
  ];

  static const List<String> _breakFive = [
    '05',
    '14',
    '23',
    '32',
    '41',
    '50',
    '69',
    '78',
    '87',
    '96',
  ];

  static const List<String> _breakSix = [
    '06',
    '15',
    '24',
    '33',
    '42',
    '51',
    '60',
    '79',
    '88',
    '97',
  ];

  static const List<String> _breakSeven = [
    '07',
    '16',
    '25',
    '34',
    '43',
    '52',
    '61',
    '70',
    '89',
    '98',
  ];

  static const List<String> _breakEight = [
    '08',
    '17',
    '26',
    '35',
    '44',
    '53',
    '62',
    '71',
    '80',
    '99',
  ];

  static const List<String> _breakNine = [
    '09',
    '18',
    '27',
    '36',
    '45',
    '54',
    '63',
    '72',
    '81',
    '90',
  ];
}
