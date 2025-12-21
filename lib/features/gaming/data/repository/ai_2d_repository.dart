import 'package:shwebo2d_v2/core/constants/game_break_digits_const.dart';
import 'package:shwebo2d_v2/core/constants/game_round_digits_const.dart';
import 'package:shwebo2d_v2/core/constants/game_special_digits_const.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/ai_model_2d.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';

import '../../../../core_exp.dart';

class Ai2D {
  static String formatAlignLeft(String? data) {
    if (data == null || data.isEmpty) return "";
    return data.split("\n").map((line) => line.trimLeft()).join("\n");
  }

  static AiModel2D calculate(String? data) {
    if (data == null || data.isEmpty) {
      return AiModel2D(
        betList: [],
        aiEnum: AiEnum.empty,
        errorMsg: '',
        errorCode: null,
      );
    }

    List<BetModelGroup> results = [];
    List<AiEnum> aiEnums = [];
    String errorMsg = '';
    int? errorCode;

    List<String> texts = data.split('\n');
    try {
      for (int i = 0, l = texts.length; i < l; i++) {
        if (texts[i].isNotEmpty) {
          final AiModel2D parsedModelList = _textSplit(texts[i]);
          aiEnums.add(parsedModelList.aiEnum);
          if (parsedModelList.aiEnum == AiEnum.invalid) {
            errorMsg = texts[i];
            errorCode = i + 1;
            break;
          }
          for (BetModelGroup? model in parsedModelList.betList) {
            if (model != null) results.add(model);
          }
        }
      }
    } catch (e) {
      aiEnums.clear();
      aiEnums.add(AiEnum.invalid);
      errorMsg = e.toString();
    }

    return AiModel2D(
      betList: results,
      aiEnum: aiEnums.contains(AiEnum.invalid)
          ? AiEnum.invalid
          : AiEnum.success,
      errorMsg: errorMsg,
      errorCode: errorCode,
    );
  }

  static final RegExp _burmeseDigitsRegex = RegExp(r'[၁၂၃၄၅၆၇၈၉၀]');
  static const Map<String, String> _burmeseDigitMap = {
    '၁': '1',
    '၂': '2',
    '၃': '3',
    '၄': '4',
    '၅': '5',
    '၆': '6',
    '၇': '7',
    '၈': '8',
    '၉': '9',
    '၀': '0',
  };

  static String _normalizeItem(String raw) {
    String item = raw.trim().toLowerCase();

    // group simple literal replacements first
    final replacements = <String, String>{
      'အာ': 'r',
      '=r': 'r=',
      '-r': 'r=',
      '-': '=',
      ' r': 'r ',
    };

    replacements.forEach((key, val) {
      if (item.contains(key)) item = item.replaceAll(key, val);
    });

    if (item.contains('=')) {
      item = item.replaceAll(' ', '/');
    } else {
      item = item.replaceAll(' ', '_');
      final temp = item.split('_');
      final last = temp.isNotEmpty ? temp.last : '';
      if (last.isNotEmpty) {
        item = item.replaceAll(RegExp(r'_([^_]*)$'), '=$last');
      }
      item = item.replaceAll('_', '/');
    }

    if (item.contains('r') && !item.contains('=')) {
      item = item.replaceAll('.', '/').replaceAll('r', '=');
    } else if (item.split('.').length == 2 &&
        !item.contains('=') &&
        !item.contains(',')) {
      item = item.replaceAll('.', '=');
    } else if (item.split(',').length == 2 &&
        !item.contains('=') &&
        !item.contains('.')) {
      item = item.replaceAll(',', '=');
    } else if (item.contains('r') &&
        !item.contains('=') &&
        !item.contains('-')) {
      item = item.replaceAll('r', 'r=');
    }

    item = item
        .replaceAll('-', '=')
        .replaceAll('==', '=')
        .replaceAll(',', '/')
        .replaceAll('.', '/')
        .replaceAll('&', '/')
        .replaceAll('r', '/');

    // collapse multiple slashes
    item = item.replaceAll(RegExp(r'/+'), '/');

    // replace Burmese digits in one pass
    item = item.replaceAllMapped(
      _burmeseDigitsRegex,
      (m) => _burmeseDigitMap[m[0]]!,
    );

    return item;
  }

  static AiModel2D _textSplit(String item) {
    AiEnum aiEnum = AiEnum.empty;
    List<BetModelGroup> resultModelList = [];

    // Normalize the raw input in one place to reduce repeated allocations and make
    // the transformation intent clearer. Keep the behavior identical while
    // grouping replacements and using RegExp substitutions where possible.
    item = _normalizeItem(item);

    if (item.isEmpty) {
      aiEnum = AiEnum.invalid;
    }

    if (item.contains('ထိပ်')) {
      item = item.replaceAll('ထိပ်', "h=").replaceAll('==', '=');
      List<String> fast = item.split('h=');
      for (int i = 0, l = fast[0].length; i < l; i++) {
        item = '${fast[0][i]}h=${fast[1]}';
        if (fast[0][i].isDigit) {
          resultModelList.add(_checkDigit(item));
          aiEnum = AiEnum.success;
        }
      }
      item = AiEnum.success.name;
    } else if (item.contains('နောက်')) {
      item = item.replaceAll('နောက်', "n=").replaceAll('==', '=');
      List<String> last = item.split('n=');
      for (int i = 0, l = last[0].length; i < l; i++) {
        item = '${last[0][i]}n=${last[1]}';
        if (last[0][i].isDigit) {
          resultModelList.add(_checkDigit(item));
          aiEnum = AiEnum.success;
        }
      }

      item = AiEnum.success.name;
    } else if (item.contains('ဘရိတ်')) {
      item = item.replaceAll('ဘရိတ်', "b=").replaceAll('==', '=');
      List<String> breaky = item.split('b=');
      for (int i = 0, l = breaky[0].length; i < l; i++) {
        item = '${breaky[0][i]}b=${breaky[1]}';
        if (breaky[0][i].isDigit) {
          resultModelList.add(_checkDigit(item));
          aiEnum = AiEnum.success;
        }
      }
      item = AiEnum.success.name;
    } else if (item.contains('ပါဝါ')) {
      item = item.replaceAll('ပါဝါ', 'pw=').replaceAll('==', '=');
      List<String> list = item.split('=');
      if (list.length > 1) {
        item = '${list[0]}=${list[1]}';
        resultModelList.add(_checkDigit(item));
        aiEnum = AiEnum.success;
      }
      item = AiEnum.success.name;
    } else if (item.contains('နက္ခ')) {
      item = item.replaceAll('နက္ခ', 'nk=').replaceAll('==', '=');
      List<String> list = item.split('=');
      if (list.length > 1) {
        item = '${list[0]}=${list[1]}';
        resultModelList.add(_checkDigit(item));
        aiEnum = AiEnum.success;
      }
      item = AiEnum.success.name;
    } else if (item.contains('အပူး')) {
      item = item.replaceAll('အပူး', 'ap=').replaceAll('==', '=');
      List<String> list = item.split('=');
      if (list.length > 1) {
        item = '${list[0]}=${list[1]}';
        resultModelList.add(_checkDigit(item));
        aiEnum = AiEnum.success;
      }
      item = AiEnum.success.name;
    } else if (item.contains('စုံစုံ')) {
      item = item.replaceAll('စုံစုံ', 'ss=').replaceAll('==', '=');
      List<String> list = item.split('=');
      if (list.length > 1) {
        item = '${list[0]}=${list[1]}';
        resultModelList.add(_checkDigit(item));
        aiEnum = AiEnum.success;
      }
      item = AiEnum.success.name;
    } else if (item.contains('မမ')) {
      item = item.replaceAll('မမ', 'mm=').replaceAll('==', '=');
      List<String> list = item.split('=');
      if (list.length > 1) {
        item = '${list[0]}=${list[1]}';
        resultModelList.add(_checkDigit(item));
        aiEnum = AiEnum.success;
      }
      item = AiEnum.success.name;
    } else if (item.contains('စုံမ')) {
      item = item.replaceAll('စုံမ', 'sm=').replaceAll('==', '=');
      List<String> list = item.split('=');
      if (list.length > 1) {
        item = '${list[0]}=${list[1]}';
        resultModelList.add(_checkDigit(item));
        aiEnum = AiEnum.success;
      }
      item = AiEnum.success.name;
    } else if (item.contains('မစုံ')) {
      item = item.replaceAll('မစုံ', 'ms=').replaceAll('==', '=');
      List<String> list = item.split('=');
      if (list.length > 1) {
        item = '${list[0]}=${list[1]}';
        resultModelList.add(_checkDigit(item));
        aiEnum = AiEnum.success;
      }
      item = AiEnum.success.name;
    } else if (item.contains('စုံပူး')) {
      item = item.replaceAll('စုံပူး', 'sp=').replaceAll('==', '=');
      List<String> list = item.split('=');
      if (list.length > 1) {
        item = '${list[0]}=${list[1]}';
        resultModelList.add(_checkDigit(item));
        aiEnum = AiEnum.success;
      }
      item = AiEnum.success.name;
    } else if (item.contains('မပူး')) {
      item = item.replaceAll('မပူး', 'mp=').replaceAll('==', '=');
      List<String> list = item.split('=');
      if (list.length > 1) {
        item = '${list[0]}=${list[1]}';
        resultModelList.add(_checkDigit(item));
        aiEnum = AiEnum.success;
      }
      item = AiEnum.success.name;
    } else if (item.contains('ညီနောင်') ||
        item.contains('ညီအကို') ||
        item.contains('ညီကို')) {
      item = item
          .replaceAll('ညီနောင်', 'nn=')
          .replaceAll('ညီအကို', 'nn=')
          .replaceAll('ညီကို', 'nn=')
          .replaceAll('==', '=');
      List<String> list = item.split('=');
      if (list.length > 1) {
        item = '${list[0]}=${list[1]}';
        resultModelList.add(_checkDigit(item));
        aiEnum = AiEnum.success;
      }
      item = AiEnum.success.name;
    } else if (item.contains('ပါ') && !item.contains('ခွေပူးပါ')) {
      item = item
          .replaceAll('အပါ', "ပါ")
          .replaceAll('ပါ', "a=")
          .replaceAll('==', '=');
      List<String> kway = item.split('a=');
      for (int i = 0, l = kway[0].length; i < l; i++) {
        item = '${kway[0][i]}a=${kway[1]}';
        if (kway[0][i].isDigit) {
          resultModelList.add(_checkDigit(item));
          aiEnum = AiEnum.success;
        }
      }
      item = AiEnum.success.name;
    } else if (item.contains('ခွေပူး') || item.contains('ခွေပူးပါ')) {
      item = item.replaceAll('ခွေပူးပါ', 'ခွေပူး');
      List<String> kway = item.split('ခွေပူး');
      String kway_digit = '';

      if (kway.length > 1) {
        for (int i = 0, l = kway[0].length; i < l; i++) {
          for (int j = 0, m = kway[0].length; j < m; j++) {
            kway_digit += '${kway[0][i]}${kway[0][j]}/';
          }
        }
        item = '$kway_digit=${kway[1]}';
      }
    } else if (item.contains('ခွေ')) {
      List<String> kway = item.split('ခွေ');
      String kway_digit = '';

      if (kway.length > 1) {
        for (int i = 0, l = kway[0].length; i < l; i++) {
          for (int j = 0, m = kway[0].length; j < m; j++) {
            if (kway[0][i] != kway[0][j]) {
              kway_digit += '${kway[0][i]}${kway[0][j]}/';
            }
          }
        }
        item = '$kway_digit=${kway[1]}';
      }
    }

    item = item.replaceAll(' ', '').replaceAll('==', '=').replaceAll('=/', '=');
    int r = 0;
    List<String> tmp = item.split('=');
    if (tmp.length > 1) {
      List<String> bet_array = tmp[0].split('/');

      if (tmp[1].contains('/')) {
        r = 1;
      }

      if (bet_array.isNotEmpty && tmp[0].isNotEmpty && tmp[1].isNotEmpty) {
        List<String> amount_array = tmp[1].split('/');
        for (final String betnum in bet_array) {
          if (betnum.length == 2) {
            if (bet_array.isNotEmpty && amount_array.isNotEmpty) {
              // Use uppercase R for reversed operator per request
              String operator = r == 1 ? 'R=' : '=';

              // Sanitize amount pieces to only digits so trailing chars like
              // '(', '/', '\n', '"', '\'' are removed
              String sanitize(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');

              String amt =
                  amount_array.length == 2 &&
                      ((int.tryParse(sanitize(amount_array[1])) ?? 0) > 0)
                  ? '${sanitize(amount_array[0])}/${sanitize(amount_array[1])}'
                  : sanitize(amount_array[0]);

              resultModelList.add(_checkDigit(betnum + operator + amt));
              aiEnum = AiEnum.success;
            } else {
              aiEnum = AiEnum.invalid;
            }
          } else if (betnum.length > 2) {
            aiEnum = AiEnum.invalid;
          }
        }
      } else if (tmp[0].isNotEmpty && tmp[1].isNotEmpty) {
        resultModelList.add(_checkDigit(item));
        aiEnum = AiEnum.success;
      } else {
        aiEnum = AiEnum.invalid;
      }
    } else if (item == AiEnum.success.name) {
      aiEnum = AiEnum.success;
    } else {
      aiEnum = AiEnum.invalid;
    }
    return AiModel2D(
      betList: resultModelList,
      aiEnum: aiEnum,
      errorMsg: null,
      errorCode: null,
    );
  }

  static BetModelGroup _checkDigit(String item) {
    item = item.replaceAll(' ', "").replaceAll('/=', "=").replaceAll('==', "=");

    List<String> arr = item.split('='); // ရှေ့ကကောင် ဂဏန်း၊ နောက်ကကောင် ငွေ

    List<BetModel> toBetList = [];
    List<Map<String, String>> maps = [];
    String name = '';
    String amountOfBet = '';
    // 12R=500
    // arr[0] = 12R, arr[1] = 500
    // 12 = 500, 21 = 500
    // 12=500/200
    // arr[0] = 12, arr[1] = 500/200
    // 12 = 500, 21 = 200
    if (arr.length > 1 && arr[0].length > 1) {
      name = arr[0];
      amountOfBet = arr[1];
      String f = arr[0][0];
      String s = arr[0][1];
      if (f.isDigit &&
          s.isDigit &&
          (arr[0].contains('r') || arr[1].contains('/'))) {
        if (arr[1].contains('/')) {
          name = f + s;
          List<String> amounts = arr[1].split('/');
          // 12=500/200
          // arr[0] = 12, arr[1] = 500/200
          // amounts[0] = 500, amounts[1] = 200
          //  (f + s = amounts[0])
          // Sanitize amounts (strip any non-digit chars)
          String sanitize(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');

          if (f + s == s + f &&
              (sanitize(amounts[0]).isNotEmpty &&
                  sanitize(amounts[1]).isNotEmpty)) {
            amounts[0] =
                (int.parse(sanitize(amounts[0])) +
                        int.parse(sanitize(amounts[1])))
                    .toString();
          }
          maps.add({f + s: sanitize(amounts[0])}); // 12:500
          if (f + s != s + f) {
            // အပူးမဟုတ်လျှင်
            maps.add({s + f: sanitize(amounts[1])}); // 21:200
          } else {
            amountOfBet = sanitize(amounts[0]);
          }
        } else if (arr[0].toLowerCase().contains('r')) {
          //Format: 32/45/ 1000/
          // sanitize amount
          String sanitize(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');
          maps.add({f + s: sanitize(arr[1])});
          if (f + s != s + f) {
            maps.add({s + f: sanitize(arr[1])});
          } else {
            // အပူးဖြစ်လျှင်
            name = f + s;
          }
        }
      } else if (f.isDigit && arr[0].contains('a')) {
        List<String> apars = GameRoundDigits.getFirstNumberWithRoundNumber(f);
        for (String apar in apars) {
          maps.add({apar: arr[1]});
        }
        name = '$fအပါ';
      } else if (f.isDigit && arr[0].contains('h')) {
        for (int i = 0; i < 10; i++) {
          maps.add({'$f$i': arr[1]});
        }
        name = '$fထိပ်';
      } else if (f.isDigit && arr[0].contains('n')) {
        for (int i = 0; i < 10; i++) {
          maps.add({'$i$f': arr[1]});
        }
        name = '$fနောက်';
      } else if (f.isDigit && arr[0].contains('b')) {
        List<String> breakeys = GameBreakDigits.getFirstNumberWithBreakNumber(
          f,
        );
        for (String brk in breakeys) {
          maps.add({brk: arr[1]});
        }
        name = '$fဘရိတ်';
      } else if (arr[0].contains('pw')) {
        List<String> list = GameSpecialDigits.getNameWithSpecialNumber('pw');
        for (String value in list) {
          maps.add({value: arr[1]});
        }
        name = 'ပါဝါ';
      } else if (arr[0].contains('nk')) {
        List<String> list = GameSpecialDigits.getNameWithSpecialNumber('nk');
        for (String value in list) {
          maps.add({value: arr[1]});
        }
        name = 'နက္ခ';
      } else if (arr[0].contains('ap')) {
        List<String> list = GameSpecialDigits.getNameWithSpecialNumber('ap');
        for (String value in list) {
          maps.add({value: arr[1]});
        }
        name = 'အပူး';
      } else if (arr[0].contains('ss')) {
        List<String> list = GameSpecialDigits.getNameWithSpecialNumber('ss');
        for (String value in list) {
          maps.add({value: arr[1]});
        }
        name = 'စုံစုံ';
      } else if (arr[0].contains('mm')) {
        List<String> list = GameSpecialDigits.getNameWithSpecialNumber('mm');
        for (String value in list) {
          maps.add({value: arr[1]});
        }
        name = 'မမ';
      } else if (arr[0].contains('sm')) {
        List<String> list = GameSpecialDigits.getNameWithSpecialNumber('sm');
        for (String value in list) {
          maps.add({value: arr[1]});
        }
        name = 'စုံမ';
      } else if (arr[0].contains('ms')) {
        List<String> list = GameSpecialDigits.getNameWithSpecialNumber('ms');
        for (String value in list) {
          maps.add({value: arr[1]});
        }
        name = 'မစုံ';
      } else if (arr[0].contains('sp')) {
        List<String> list = GameSpecialDigits.getNameWithSpecialNumber('sp');
        for (String value in list) {
          maps.add({value: arr[1]});
        }
        name = 'စုံပူး';
      } else if (arr[0].contains('mp')) {
        List<String> list = GameSpecialDigits.getNameWithSpecialNumber('mp');
        for (String value in list) {
          maps.add({value: arr[1]});
        }
        name = 'မပူး';
      } else if (arr[0].contains('nn')) {
        List<String> list = GameSpecialDigits.getNameWithSpecialNumber('nn');
        for (String value in list) {
          maps.add({value: arr[1]});
        }
        name = 'ညီနောင်';
      } else if (f.isDigit && s.isDigit && arr[1].isDigit) {
        // 12 = 10000
        maps.add({f + s: arr[1]});
      }
    }
    // finalize BetModel list, sanitizing amounts and normalizing name markers
    for (var m in maps) {
      final sanitizedAmount = (m.values.first).toString().replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );
      toBetList.add(
        BetModel(
          bet: m.keys.first,
          isSelected: true,
          amount: parseInt(sanitizedAmount),
        ),
      );
    }

    // Replace lowercase 'r' markers in name with uppercase ' R' per request.
    if (name.isNotEmpty == true) {
      name = name
          .replaceAll(RegExp(r'[rR]'), ' R')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
    }

    return BetModelGroup(name: name, gAmount: amountOfBet, betList: toBetList);
  }
}
