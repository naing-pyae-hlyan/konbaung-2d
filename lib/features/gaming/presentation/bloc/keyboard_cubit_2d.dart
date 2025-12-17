import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_state.dart';

const MIN_BET_CHAR_LENGTH_2D_L2 = 2;
const MAX_BET_CHAR_LENGTH_2D_L3 = 3;

class KeyboardCubit2D extends Cubit<KeyboardState> {
  KeyboardCubit2D() : super(KeyboardInitial());

  // Track last emitted state to avoid redundant emits which cause rebuilds.
  Type? _lastStateType;
  int? _lastFailCode;

  TextEditingController digitTxtCtrl = TextEditingController();
  TextEditingController amountTxtCtrl = TextEditingController();
  FocusNode digitFn = FocusNode();
  FocusNode amountFn = FocusNode();

  bool get _digitFnHasFocus {
    return digitFn.hasFocus || digitTxtCtrl.text.isNotEmpty;
  }

  bool get _amtFnHasFocus {
    return amountFn.hasFocus || amountTxtCtrl.text.isNotEmpty;
  }

  // Helper: emit only when state actually changes (reduces redundant rebuilds)
  void _emitIfChanged(KeyboardState next) {
    final nextType = next.runtimeType;
    int? nextFailCode;
    if (next is KeyboardStateFail) {
      nextFailCode = next.err?.code;
    }
    if (_lastStateType == nextType && _lastFailCode == nextFailCode) {
      return;
    }
    _lastStateType = nextType;
    _lastFailCode = nextFailCode;
    emit(next);
  }

  // 0. Start Init
  void start() {
    digitTxtCtrl = TextEditingController();
    amountTxtCtrl = TextEditingController();
    digitFn = FocusNode();
    amountFn = FocusNode();
    digitFn.requestFocus();
    _emitIfChanged(KeyboardStateResetError());
  }

  // 1. Pressed KeyPad Button
  void setDigit(String text) {
    _emitIfChanged(KeyboardStateResetError());
    final digit = digitTxtCtrl.text.trim();
    final digitLength = digit.replaceAll(" ", "").length;
    if (digit.length < MIN_BET_CHAR_LENGTH_2D_L2) {
      digitTxtCtrl.text = "$digit${text[0]}";
      return;
    }
    if ((digitLength == MIN_BET_CHAR_LENGTH_2D_L2 ||
            digitLength == MAX_BET_CHAR_LENGTH_2D_L3) &&
        text != "*") {
      final amount = amountTxtCtrl.text;
      if (amount.contains("/")) {
        // amount is 3000/0300
        final data = amount.split("/");
        final left = data[0]; // 3000
        final right = parseInt("${data[1]}$text"); // 0300 to 300
        amountTxtCtrl.text = "$left/$right";
      } else {
        amountTxtCtrl.text = parseInt("$amount$text").toString();
      }
      amountFn.requestFocus();
      return;
    }
  }

  // 2. Pressed Delete Button
  void onPressedDel() {
    if (_amtFnHasFocus) {
      amountTxtCtrl.clear();
      digitFn.requestFocus();
      return;
    }
    if (_digitFnHasFocus) {
      digitTxtCtrl.clear();
      digitFn.requestFocus();
      return;
    }
    // default
    digitTxtCtrl.clear();
    digitFn.requestFocus();
  }

  // 3. Pressed R Button
  void onPressedR() {
    _emitIfChanged(KeyboardStateResetError());
    digitFn.requestFocus();
    final digit = digitTxtCtrl.text;
    if (digit.length == 2 && !digit.contains("*")) {
      if (digit[0] != digit[1]) {
        digitTxtCtrl.text = "$digit R";
      }
      amountFn.requestFocus();
    }
  }

  // 4. Pressed Slash (/) Button
  void onPressedSlash() {
    final amount = amountTxtCtrl.text;
    final digit = digitTxtCtrl.text;
    if (amount.contains("/") ||
        !digit.contains("R") ||
        amount.length < 2 ||
        int.parse(amount) < atLeaseBetAmt) {
      return;
    }

    amountTxtCtrl.text = "$amount/";
  }

  // 5. Pressed Bet Button
  void onPressedBet() {
    if (digitTxtCtrl.text.isNotEmpty && amountTxtCtrl.text.isNotEmpty) {
      // Insert Digits to
      onPressedEnter();
      return;
    }
  }

  // 6. Pressed Enter Button
  void onPressedEnter() {
    _emitIfChanged(KeyboardStateResetError());
    final digit = digitTxtCtrl.text;
    final amount = amountTxtCtrl.text;
    if (digit.length < 2) {
      _emitIfChanged(
        KeyboardStateFail(err: simpleError(-1, "ထိုးမည့်ဂဏန်းထည့်ပါ")),
      );
      digitFn.requestFocus();
      return;
    }
    if (amount.isEmpty) {
      _emitIfChanged(
        KeyboardStateFail(err: simpleError(-2, "ထိုးမည့်ပမာဏထည့်ပါ")),
      );
      amountFn.requestFocus();
      return;
    }
    if (!amount.contains("/") &&
        (amount.length < 2 || parseInt(amount) < atLeaseBetAmt)) {
      _emitIfChanged(
        KeyboardStateFail(err: simpleError(-2, "၅၀ကျပ် အနည်းဆုံး")),
      );
      amountFn.requestFocus();
      return;
    }
    // 1. onPressedEnter()
    if (digit.contains("R") && !amount.contains("/")) {
      if (parseInt(amount) < atLeaseBetAmt) {
        _emitIfChanged(
          KeyboardStateFail(err: simpleError(-2, "၅၀ကျပ် အနည်းဆုံး")),
        );
        amountTxtCtrl.clear();
        amountFn.requestFocus();
        return;
      } else {
        List<BetModel> toBetList = [];
        toBetList.add(
          BetModel(
            bet: digit.replaceAll(" R", ""),
            isSelected: true,
            amount: parseInt(amount),
          ),
        );
        toBetList.add(
          BetModel(
            bet: digit[1] + digit[0],
            isSelected: true,
            amount: parseInt(amount),
          ),
        );
        // TODO: create BetModelGroup and set it to the UI Cubit when implemented
        // final group = BetModelGroup(
        //   gName: digit,
        //   gAmount: amount,
        //   betList: toBetList,
        // );
      }
    }
    // 2.
    if (digit.contains("R") && amount.contains("/")) {
      String rAmount = amount.substring(amount.indexOf('/') + 1, amount.length);
      if (rAmount.length < 2 || parseInt(rAmount) < atLeaseBetAmt) {
        _emitIfChanged(
          KeyboardStateFail(err: simpleError(-2, "R ၅၀ကျပ် အနည်းဆုံး")),
        );
        amountTxtCtrl.text = amount.replaceRange(
          amount.indexOf('/'),
          amount.length,
          '/',
        );
        amountFn.requestFocus();
        return;
      } else {
        List<BetModel> toBetList = [];
        final List<String> amounts = amount.split('/');
        toBetList.add(
          BetModel(
            bet: digit.replaceAll(" R", ""),
            isSelected: true,
            amount: parseInt(amounts[0]),
          ),
        );
        toBetList.add(
          BetModel(
            bet: digit[1] + digit[0],
            isSelected: true,
            amount: parseInt(amount[1]),
          ),
        );
        // TODO: create BetModelGroup and set it to the UI Cubit when implemented
        // final group = BetModelGroup(
        //   gName: digit,
        //   gAmount: amount,
        //   betList: toBetList,
        // ); 
      }
    }

    // 3.
    if (digit.contains("*")) {
      List<BetModel> toBetList = [];
      final number = digit;
      for (int i = 0; i < 10; i++) {
        toBetList.add(
          BetModel(
            bet: number.replaceAll("*", "$i"),
            isSelected: true,
            amount: parseInt(amount),
          ),
        );
      }
      // TODO: create BetModelGroup and set it to the UI Cubit when implemented
      // final group = BetModelGroup(
      //   gName: digit,
      //   gAmount: amount,
      //   betList: toBetList,
      // ); 
    }

    // 4.
    if (!digit.contains("R") && !digit.contains("*") && !amount.contains("/")) {
      // TODO: create BetModelGroup and set it to the UI Cubit when implemented
      // final group = BetModelGroup(
      //   gName: digit,
      //   gAmount: amount,
      //   betList: [
      //     BetModel(bet: digit, isSelected: true, amount: parseInt(amount)),
      //   ],
      // ); 
    }

    // 5. End
    digitTxtCtrl.clear();
    amountTxtCtrl.clear();
    digitFn.requestFocus();
  }

  @override
  Future<void> close() {
    digitTxtCtrl.dispose();
    amountTxtCtrl.dispose();
    digitFn.dispose();
    amountFn.dispose();
    return super.close();
  }
}
