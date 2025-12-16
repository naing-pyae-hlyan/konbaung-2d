class GameSpecialDigits {
  static final List<Map<String, List<String>>> allSpecialNumbers = [
    powerMap,
    netKhaMap,
    multiMap,
    doubleEvenMap,
    doubleOddMap,
    evenOddMap,
    oddEvenMap,
    evenEvenMap,
    oddOddMap,
    brotherMap,
  ];

  static final Map<String, List<String>> powerMap = {'ပါဝါ': _power};
  static final Map<String, List<String>> netKhaMap = {'နက္ခ': _netkhat};
  static final Map<String, List<String>> multiMap = {'အပူး': _multi};
  static final Map<String, List<String>> doubleEvenMap = {
    'စုံစုံ': _doubleEven,
  };
  static final Map<String, List<String>> doubleOddMap = {'မမ': _doubleOdd};
  static final Map<String, List<String>> evenOddMap = {'စုံမ': _evenOdd};
  static final Map<String, List<String>> oddEvenMap = {'မစုံ': _oddEven};
  static final Map<String, List<String>> evenEvenMap = {'စုံပူး': _evenEven};
  static final Map<String, List<String>> oddOddMap = {'မပူး': _oddOdd};
  static final Map<String, List<String>> brotherMap = {'ညီနောင်': _brother};

  static List<String> getNameWithSpecialNumber(dynamic key) {
    if (key == 'pw') return powerMap.values.first;

    if (key == 'nk') return netKhaMap.values.first;

    if (key == 'ap') return multiMap.values.first;

    if (key == 'ss') return doubleEvenMap.values.first;

    if (key == 'mm') return doubleOddMap.values.first;

    if (key == 'sm') return evenOddMap.values.first;

    if (key == 'ms') return oddEvenMap.values.first;

    if (key == 'sp') return evenEvenMap.values.first;

    if (key == 'mp') return oddOddMap.values.first;

    if (key == 'nn') return brotherMap.values.first;

    return [];
  }

  // ပါဝါ
  static const List<String> _power = [
    '05',
    '16',
    '27',
    '38',
    '49',
    '50',
    '61',
    '72',
    '83',
    '94',
  ];

  // နက္ခ
  static const List<String> _netkhat = [
    '07',
    '18',
    '24',
    '35',
    '53',
    '69',
    '70',
    '81',
    '42',
    '96',
  ];

  // အပူး
  static const List<String> _multi = [
    '00',
    '11',
    '22',
    '33',
    '44',
    '55',
    '66',
    '77',
    '88',
    '99',
  ];

  // စုံစုံ
  static const List<String> _doubleEven = [
    '00',
    '02',
    '04',
    '06',
    '08',
    '20',
    '22',
    '24',
    '26',
    '28',
    '40',
    '42',
    '44',
    '46',
    '48',
    '60',
    '62',
    '64',
    '66',
    '68',
    '80',
    '82',
    '84',
    '86',
    '88',
  ];

  // မမ
  static const List<String> _doubleOdd = [
    '11',
    '13',
    '15',
    '17',
    '19',
    '31',
    '33',
    '35',
    '37',
    '39',
    '51',
    '53',
    '55',
    '57',
    '59',
    '71',
    '73',
    '75',
    '77',
    '79',
    '91',
    '93',
    '95',
    '97',
    '99',
  ];

  // စုံမ
  static const List<String> _evenOdd = [
    '01',
    '03',
    '05',
    '07',
    '09',
    '21',
    '23',
    '25',
    '27',
    '29',
    '41',
    '43',
    '45',
    '47',
    '49',
    '61',
    '63',
    '65',
    '67',
    '69',
    '81',
    '83',
    '85',
    '87',
    '89',
  ];

  // မစုံ
  static const List<String> _oddEven = [
    '10',
    '12',
    '14',
    '16',
    '18',
    '30',
    '32',
    '34',
    '36',
    '38',
    '50',
    '52',
    '54',
    '56',
    '58',
    '70',
    '72',
    '74',
    '76',
    '78',
    '90',
    '92',
    '94',
    '96',
    '98',
  ];

  // ညီအကို
  static const List<String> _brother = [
    '01',
    '12',
    '23',
    '34',
    '45',
    '56',
    '67',
    '78',
    '89',
    '90',
    '10',
    '21',
    '32',
    '43',
    '54',
    '65',
    '76',
    '87',
    '98',
    '09',
  ];

  // စုံပူး
  static const List<String> _evenEven = ['00', '22', '44', '66', '88'];
  // မပူး
  static const List<String> _oddOdd = ['11', '33', '55', '77', '99'];
}
