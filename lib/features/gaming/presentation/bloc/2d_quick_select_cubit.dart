import 'package:shwebo2d_v2/core/constants/game_break_digits_const.dart';
import 'package:shwebo2d_v2/core/constants/game_round_digits_const.dart';
import 'package:shwebo2d_v2/core/constants/game_special_digits_const.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/2d_3d_quick_select_state.dart';

import '../../../../core_exp.dart';

enum QuickSelectEnum2D { SPECIAL, ROUND, HTATE, NOUGHT, BREAK }

class QuickSelectCubit2D extends Cubit<QuickSelectState> {
  QuickSelectCubit2D() : super(QuickSelectInitial());

  // နောက်ဆုံးရွေးပြီးချိန် ထိုးရန်
  final List<BetModelGroup> _selectedQuickBets = [];
  List<BetModelGroup> get selectedQuickBets => _selectedQuickBets;

  // Speials = ပါဝါ၊ နက္ခ၊ အပူး၊ စုံစုံ၊ မမ၊ မစုံ၊ စုံမ၊ စုံပူး၊ မပူး၊ ညီနောင်
  final List<BetModelGroup> specialQuickBets = [];
  // Round = အပါ
  final List<BetModelGroup> roundQuickBets = [];
  // Left = ထိပ်
  final List<BetModelGroup> htateQuickBets = [];
  // Right = နောက်
  final List<BetModelGroup> noughtQuickBets = [];
  // Break = ဘရိတ်
  final List<BetModelGroup> breakQuickBets = [];

  final List<Map<String, List<String>>> _specialList =
      GameSpecialDigits.allSpecialNumbers;
  final List<Map<String, List<String>>> _roundList =
      GameRoundDigits.allRoundNumbers;
  final List<Map<String, List<String>>> _breakList =
      GameBreakDigits.allBreakNumbers;

  void startInit() {
    _selectedQuickBets.clear();
    _generateSpecialList();
    _generateCustomList();
  }

  void _generateSpecialList() {
    specialQuickBets.clear();
    for (final special in _specialList) {
      specialQuickBets.add(
        BetModelGroup(
          name: special.keys.first,
          isSelected: false,
          gAmount: "0",
          betList: _generateListStringToBetModel(special.values.first),
        ),
      );
    }
  }

  void _generateCustomList() {
    roundQuickBets.clear();
    htateQuickBets.clear();
    noughtQuickBets.clear();
    breakQuickBets.clear();
    for (final round in _roundList) {
      roundQuickBets.add(
        BetModelGroup(
          name: '${round.keys.first[0]} ပတ်',
          gAmount: "0",
          isSelected: false,
          betList: _generateListStringToBetModel(round.values.first),
        ),
      );

      htateQuickBets.add(
        BetModelGroup(
          name: '${round.keys.first[0]} ထိပ်',
          gAmount: "0",
          isSelected: false,
          betList: _generateFstNumberToLeftNumber(round.keys.first[0]),
        ),
      );

      noughtQuickBets.add(
        BetModelGroup(
          name: '${round.keys.first[0]} နောက်',
          gAmount: "0",
          isSelected: false,
          betList: _generateFstNumberToRightNumber(round.keys.first[0]),
        ),
      );
    }

    for (final brk in _breakList) {
      breakQuickBets.add(
        BetModelGroup(
          name: '${brk.keys.first[0]} ဘရိတ်',
          gAmount: "0",
          isSelected: false,
          betList: _generateFstNumberToBreakNumber(brk.keys.first[0]),
        ),
      );
    }
  }

  // ပတ် && ပါဝါ၊နက္ခ etc..
  List<BetModel> _generateListStringToBetModel(
    List<String> strList, {
    String? validator,
    int? validateAt,
  }) {
    final List<BetModel> betModels = [];
    for (final str in strList) {
      if (validator != null && validateAt != null) {
        if (validator == str[validateAt]) {
          betModels.add(BetModel(bet: str, amount: 0, isSelected: false));
        }
        // continue;
      } else {
        betModels.add(BetModel(bet: str, amount: 0, isSelected: false));
      }
    }
    return betModels;
  }

  // ထိပ် (Left)
  List<BetModel> _generateFstNumberToLeftNumber(String fst) {
    final List<String> leftNumbers =
        GameRoundDigits.getFirstNumberWithRoundNumber(fst);
    return _generateListStringToBetModel(
      leftNumbers,
      validator: fst,
      validateAt: 0,
    );
  }

  // နောက် (Right)
  List<BetModel> _generateFstNumberToRightNumber(String fst) {
    final List<String> rightNumbers =
        GameRoundDigits.getFirstNumberWithRoundNumber(fst);
    return _generateListStringToBetModel(
      rightNumbers,
      validator: fst,
      validateAt: 1,
    );
  }

  // ဘရိတ်
  List<BetModel> _generateFstNumberToBreakNumber(String fst) {
    final List<String> breakNumbers =
        GameBreakDigits.getFirstNumberWithBreakNumber(fst);
    return _generateListStringToBetModel(breakNumbers);
  }

  // UI - Level

  void setSelectedBet(int index, QuickSelectEnum2D lotaya) {
    bool notify = true;
    switch (lotaya) {
      case QuickSelectEnum2D.SPECIAL:
        if (index >= specialQuickBets.length) {
          notify = false;
          return;
        }
        specialQuickBets[index].isSelected =
            !specialQuickBets[index].isSelected!;
        break;
      case QuickSelectEnum2D.ROUND:
        if (index >= roundQuickBets.length) {
          notify = false;
          return;
        }
        roundQuickBets[index].isSelected = !roundQuickBets[index].isSelected!;
        break;
      case QuickSelectEnum2D.HTATE:
        if (index >= htateQuickBets.length) {
          notify = false;
          return;
        }
        htateQuickBets[index].isSelected = !htateQuickBets[index].isSelected!;
        break;
      case QuickSelectEnum2D.NOUGHT:
        if (index >= noughtQuickBets.length) {
          notify = false;
          return;
        }
        noughtQuickBets[index].isSelected = !noughtQuickBets[index].isSelected!;
        break;
      case QuickSelectEnum2D.BREAK:
        if (index >= breakQuickBets.length) {
          notify = false;
          return;
        }
        breakQuickBets[index].isSelected = !breakQuickBets[index].isSelected!;
        break;
    }
    if (notify) emit(QuickSelectDoBet());
  }

  bool get selectedLotayaBetsHasData {
    final allLists = [
      specialQuickBets,
      roundQuickBets,
      htateQuickBets,
      noughtQuickBets,
      breakQuickBets,
    ];

    return allLists.any(
      (list) => list.any((group) => group.isSelected == true),
    );
  }

  void quickBets(
    String amount, {
    required Function(List<BetModelGroup>) onCompleted,
  }) {
    _selectedQuickBets.clear();
    if (_lotayaIsEmpty()) return;

    final allLists = [
      specialQuickBets,
      roundQuickBets,
      htateQuickBets,
      noughtQuickBets,
      breakQuickBets,
    ];

    for (var quick in allLists) {
      for (var bet in quick) {
        _addBetModel(bet, amount);
      }
    }

    onCompleted(_selectedQuickBets);
  }

  void _addBetModel(BetModelGroup group, String amount) {
    if (group.isSelected == true) {
      group.gAmount = amount;
      _selectedQuickBets.add(BetModelGroup.clone(group));
      for (BetModel bet in group.betList ?? []) {
        bet.isSelected = true;
        bet.amount = parseInt(amount);
      }
    }
  }

  bool _lotayaIsEmpty() {
    return specialQuickBets.isEmpty &&
        roundQuickBets.isEmpty &&
        htateQuickBets.isEmpty &&
        noughtQuickBets.isEmpty &&
        breakQuickBets.isEmpty;
  }
}
