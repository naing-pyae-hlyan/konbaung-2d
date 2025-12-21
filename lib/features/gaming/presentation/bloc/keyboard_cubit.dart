import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_state.dart';

const MIN_BET_CHAR_LENGTH_2D_L2 = 2;
const MAX_BET_CHAR_LENGTH_2D_L3 = 3;
const MIN_BET_CHAR_LENGTH_3D_L3 = 3;
const MAX_BET_CHAR_LENGTH_3D_L4 = 4;

enum KeyboardCubitEnum { TWO, THREE }

/// Keyboard input handler Cubit.
///
/// Responsibilities:
/// - Manage numeric keypad input for 2D/3D betting modes
/// - Validate digit and amount inputs, and build `BetModelGroup` payloads
/// - Minimize UI rebuilds by emitting only when meaningful state changes
///
/// Performance notes:
/// - Caches repeated controller reads to reduce property access overhead
/// - Avoids temporary string allocations in hot paths (e.g., counting non-space characters manually)
/// - Parses numeric values once per operation and reuses the parsed value
/// - Uses preallocated `List.generate` and `Set` to reduce intermediate allocations
class KeyboardCubit extends Cubit<KeyboardState> {
  KeyboardCubit() : super(KeyboardInitial());

  // Track last emitted state to avoid redundant emits which cause rebuilds.
  Type? _lastStateType;
  int? _lastFailCode;
  KeyboardCubitEnum _kbEnum = KeyboardCubitEnum.TWO;

  TextEditingController digitTxtCtrl = TextEditingController();
  TextEditingController amountTxtCtrl = TextEditingController();
  FocusNode digitFn = FocusNode();
  FocusNode amountFn = FocusNode();
  late int _minBetCharLength;
  late int _maxBetCharLength;
  int _errCodeForDigits = -1;
  int _errCodeForAmount = -2;

  bool get _digitFnHasFocus {
    return digitFn.hasFocus || digitTxtCtrl.text.isNotEmpty;
  }

  bool get _amtFnHasFocus {
    return amountFn.hasFocus || amountTxtCtrl.text.isNotEmpty;
  }

  /// Emit [next] state only if the visible outcome has changed.
  ///
  /// This reduces redundant widget rebuilds by tracking the runtime type of
  /// the last emitted state and, for failure states, the error code.
  /// Keeping this small and cheap avoids unnecessary UI churn on frequent
  /// input events (key taps).
  void _emitIfChanged(KeyboardState next) {
    final nextType = next.runtimeType;
    int? nextFailCode;
    if (next is KeyboardFail) {
      nextFailCode = next.err?.code;
    }
    if (_lastStateType == nextType && _lastFailCode == nextFailCode) {
      return;
    }
    _lastStateType = nextType;
    _lastFailCode = nextFailCode;
    emit(next);
  }

  void customEmit(KeyboardState next) {
    emit(next);
  }

  void resetErrorMessage() {
    emit(KeyboardErrorRestart());
  }

  // 0. Start Init
  void start(KeyboardCubitEnum cubitEnum) {
    _kbEnum = cubitEnum;
    digitTxtCtrl = TextEditingController();
    amountTxtCtrl = TextEditingController();
    digitFn = FocusNode();
    amountFn = FocusNode();
    digitTxtCtrl.clear();
    amountTxtCtrl.clear();
    digitFn.requestFocus();
    switch (_kbEnum) {
      case KeyboardCubitEnum.TWO:
        _minBetCharLength = MIN_BET_CHAR_LENGTH_2D_L2;
        _maxBetCharLength = MAX_BET_CHAR_LENGTH_2D_L3;
        _errCodeForDigits = -1;
        _errCodeForAmount = -2;
        break;
      case KeyboardCubitEnum.THREE:
        _minBetCharLength = MIN_BET_CHAR_LENGTH_3D_L3;
        _maxBetCharLength = MAX_BET_CHAR_LENGTH_3D_L4;
        _errCodeForDigits = -11;
        _errCodeForAmount = -22;
        break;
    }
    _emitIfChanged(KeyboardErrorRestart());
  }

  // 1. Pressed KeyPad Button
  /// Called when a keypad digit button is pressed.
  ///
  /// Behavior:
  /// - Appends characters to the digit field until required length
  /// - When digit length reaches expected value, switches focus to amount and
  ///   appends the pressed digit to amount (handling optional slash formats)
  ///
  /// Optimizations:
  /// - Counts non-space characters with a small loop to avoid creating
  ///   intermediate strings via `replaceAll` (hot path).
  void setDigit(String text) {
    _emitIfChanged(KeyboardErrorRestart());
    final raw = digitTxtCtrl.text;
    final digit = raw.trim();

    // count non-space characters without allocating a new string
    int digitLength = 0;
    for (int i = 0; i < digit.length; i++) {
      if (digit.codeUnitAt(i) != 0x20) digitLength++;
    }

    if (digit.length < _minBetCharLength) {
      // append first char of pressed key
      digitTxtCtrl.text = '$digit${text[0]}';
      return;
    }

    if ((digitLength == _minBetCharLength ||
            digitLength == _maxBetCharLength) &&
        text != '*') {
      final amountRaw = amountTxtCtrl.text;

      final slashIdx = amountRaw.indexOf('/');
      if (slashIdx >= 0) {
        // amount is like 3000/0300 -> update right side with appended digit
        final left = amountRaw.substring(0, slashIdx);
        final rightStr = amountRaw.substring(slashIdx + 1) + text;
        final rightVal = parseInt(rightStr);
        amountTxtCtrl.text = '$left/$rightVal';
      } else {
        final newAmount = parseInt('$amountRaw$text').toString();
        amountTxtCtrl.text = newAmount;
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
  /// Toggle/mark the current digit input as 'R' (reversed) for R-type bets.
  ///
  /// Notes:
  /// - For 2D, adds ` R` only when the two digits are different.
  /// - For 3D, adds only when digits are not all equal (fixes prior incorrect
  ///   multiplication-based check). Avoids modifying wildcard inputs.
  void onPressedR() {
    _emitIfChanged(KeyboardErrorRestart());
    digitFn.requestFocus();
    final digit = digitTxtCtrl.text;
    final is2D = _kbEnum == KeyboardCubitEnum.TWO;

    if (is2D) {
      if (digit.length == 2 && !digit.contains('*')) {
        if (digit[0] != digit[1]) digitTxtCtrl.text = '$digit R';
        amountFn.requestFocus();
      }
      return;
    }

    // 3D case: only add R if not all digits equal (e.g., '111') and no wildcard
    if (digit.length == 3 && !digit.contains('*')) {
      if (!(digit[0] == digit[1] && digit[1] == digit[2])) {
        digitTxtCtrl.text = '$digit R';
      }
      amountFn.requestFocus();
    }
  }

  // 4. Pressed Slash (/) Button
  void onPressedSlash() {
    final amount = amountTxtCtrl.text;
    final digit = digitTxtCtrl.text;

    // Use parseInt to avoid throwing on invalid input and avoid repeated checks
    final amountVal = parseInt(amount);
    if (amount.contains('/') ||
        !digit.contains('R') ||
        amount.length < 2 ||
        amountVal < atLeaseBetAmt) {
      return;
    }

    amountTxtCtrl.text = '$amount/';
  }

  // 5. Pressed Bet Button 2D
  void onPressedBet({
    required Function(BetModelGroup) enterCallback,
    required Function() next,
  }) {
    final digit = digitTxtCtrl.text.trim();
    final amount = amountTxtCtrl.text.trim();
    if (digit.isEmpty && amount.isEmpty) {
      next();
      return;
    }
    onPressedEnter(enterCallback: enterCallback);
  }

  // 6.
  void onPressedEnter({required Function(BetModelGroup) enterCallback}) {
    _emitIfChanged(KeyboardErrorRestart());

    final digit = digitTxtCtrl.text;
    final amount = amountTxtCtrl.text;

    if (digit.length < _minBetCharLength) {
      _emitIfChanged(
        KeyboardFail(
          err: simpleError(_errCodeForDigits, 'ထိုးမည့်ဂဏန်းထည့်ပါ'),
        ),
      );
      digitFn.requestFocus();
      return;
    }

    if (amount.isEmpty) {
      _emitIfChanged(
        KeyboardFail(err: simpleError(_errCodeForAmount, 'ထိုးမည့်ပမာဏထည့်ပါ')),
      );
      amountFn.requestFocus();
      return;
    }

    final hasSlash = amount.contains('/');
    final parsedAmount = hasSlash ? null : parseInt(amount);

    if (!hasSlash &&
        (amount.length < 2 || (parsedAmount ?? 0) < atLeaseBetAmt)) {
      _emitIfChanged(
        KeyboardFail(
          err: simpleError(
            _errCodeForAmount,
            '$atLeaseBetAmtBurmese အနည်းဆုံး',
          ),
        ),
      );
      amountTxtCtrl.clear();
      amountFn.requestFocus();
      return;
    }

    switch (_kbEnum) {
      case KeyboardCubitEnum.TWO:
        _onPressedEnter2D(
          enterCallback: enterCallback,
          digit: digit,
          amount: amount,
        );
        break;
      case KeyboardCubitEnum.THREE:
        _onPressedEnter3D(
          enterCallback: enterCallback,
          digit: digit,
          amount: amount,
        );
        break;
    }
  }

  // 6a. Pressed Enter Button
  void _onPressedEnter2D({
    required Function(BetModelGroup) enterCallback,
    required String digit,
    required String amount,
  }) {
    // 1.
    if (digit.contains('R') && !amount.contains('/')) {
      final parsed = parseInt(amount);
      if (parsed < atLeaseBetAmt) {
        _emitIfChanged(
          KeyboardFail(
            err: simpleError(
              _errCodeForAmount,
              '$atLeaseBetAmtBurmese အနည်းဆုံး',
            ),
          ),
        );
        amountTxtCtrl.clear();
        amountFn.requestFocus();
        return;
      } else {
        final betA = digit.replaceAll(' R', '');
        final betB = '${digit[1]}${digit[0]}';
        final amountVal = parsed;
        final toBetList = [
          BetModel(bet: betA, isSelected: true, amount: amountVal),
          BetModel(bet: betB, isSelected: true, amount: amountVal),
        ];
        enterCallback(
          BetModelGroup(name: digit, gAmount: amount, betList: toBetList),
        );
      }
    }

    // 2. R with slash
    if (digit.contains('R') && amount.contains('/')) {
      final idx = amount.indexOf('/');
      final rAmount = amount.substring(idx + 1);
      final rParsed = parseInt(rAmount);
      if (rAmount.length < 2 || rParsed < atLeaseBetAmt) {
        _emitIfChanged(
          KeyboardFail(
            err: simpleError(
              _errCodeForAmount,
              'R $atLeaseBetAmtBurmese အနည်းဆုံး',
            ),
          ),
        );
        amountTxtCtrl.text = amount.replaceRange(idx, amount.length, '/');
        amountFn.requestFocus();
        return;
      } else {
        final parts = amount.split('/');
        final first = parseInt(parts[0]);
        final second = parseInt(parts[1]);
        final betA = digit.replaceAll(' R', '');
        final betB = '${digit[1]}${digit[0]}';
        final toBetList = [
          BetModel(bet: betA, isSelected: true, amount: first),
          BetModel(bet: betB, isSelected: true, amount: second),
        ];
        enterCallback(
          BetModelGroup(name: digit, gAmount: amount, betList: toBetList),
        );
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
      enterCallback(
        BetModelGroup(name: digit, gAmount: amount, betList: toBetList),
      );
    }

    // 4.
    if (!digit.contains("R") && !digit.contains("*") && !amount.contains("/")) {
      enterCallback(
        BetModelGroup(
          name: digit,
          gAmount: amount,
          betList: [
            BetModel(bet: digit, isSelected: true, amount: parseInt(amount)),
          ],
        ),
      );
    }

    // 5. End
    digitTxtCtrl.clear();
    amountTxtCtrl.clear();
    digitFn.requestFocus();
  }

  // 6b
  void _onPressedEnter3D({
    required Function(BetModelGroup) enterCallback,
    required String digit,
    required String amount,
  }) {
    _emitIfChanged(KeyboardErrorRestart());
    final digit = digitTxtCtrl.text;
    final amount = amountTxtCtrl.text;
    final digitR = digit.replaceAll(RegExp(r' R'), "");

    // 1.
    if (digit.contains('R') && !amount.contains('/')) {
      final parsedAmount = parseInt(amount);
      if (parsedAmount < atLeaseBetAmt) {
        _emitIfChanged(
          KeyboardFail(
            err: simpleError(
              _errCodeForAmount,
              '$atLeaseBetAmtBurmese အနည်းဆုံး',
            ),
          ),
        );
        amountTxtCtrl.clear();
        amountFn.requestFocus();
        return;
      } else {
        final generated3DR = _generate3DR(digitR[0], digitR[1], digitR[2]);
        final toBetList = List<BetModel>.generate(
          generated3DR.length,
          (i) => BetModel(
            bet: generated3DR[i],
            isSelected: true,
            amount: parsedAmount,
          ),
        );
        enterCallback(
          BetModelGroup(name: digit, gAmount: amount, betList: toBetList),
        );
      }
    }

    // 2. R with slash
    if (digit.contains('R') && amount.contains('/')) {
      final idx = amount.indexOf('/');
      final rAmount = amount.substring(idx + 1);
      final rParsed = parseInt(rAmount);
      if (rAmount.length < 2 || rParsed < atLeaseBetAmt) {
        _emitIfChanged(
          KeyboardFail(
            err: simpleError(
              _errCodeForAmount,
              'R $atLeaseBetAmtBurmese အနည်းဆုံး',
            ),
          ),
        );
        amountTxtCtrl.text = amount.replaceRange(idx, amount.length, '/');
        amountFn.requestFocus();
        return;
      } else {
        final parts = amount.split('/');
        final first = parseInt(parts[0]);
        final second = parseInt(parts[1]);
        final generated3DR = _generate3DR(digitR[0], digitR[1], digitR[2]);

        final toBetList = List<BetModel>.generate(
          generated3DR.length,
          (i) => BetModel(
            bet: generated3DR[i],
            isSelected: true,
            amount: i == 0 ? first : second,
          ),
        );

        enterCallback(
          BetModelGroup(name: digit, gAmount: amount, betList: toBetList),
        );
      }
    }

    // 3.
    if (digit.contains("*")) {
      List<BetModel> toBetList = [];
      final number = digit;
      final parsedAmount = parseInt(amount);
      for (int i = 0; i < 10; i++) {
        toBetList.add(
          BetModel(
            bet: number.replaceAll("*", "$i"),
            isSelected: true,
            amount: parsedAmount,
          ),
        );
      }
      enterCallback(
        BetModelGroup(name: digit, gAmount: amount, betList: toBetList),
      );
    }

    // 4.
    if (!digit.contains("R") && !digit.contains("*") && !amount.contains("/")) {
      enterCallback(
        BetModelGroup(
          name: digit,
          gAmount: amount,
          betList: [
            BetModel(bet: digit, isSelected: true, amount: parseInt(amount)),
          ],
        ),
      );
    }

    digitTxtCtrl.clear();
    amountTxtCtrl.clear();
    digitFn.requestFocus();
  }

  /// Generate the unique permutations for 3-digit 'R' (reverse) bets.
  ///
  /// Uses a small set to deduplicate permutations and avoids intermediate
  /// list allocations, which keeps this function cheap and suitable for
  /// frequent calls in the UI flow.
  List<String> _generate3DR(String? f, String? s, String? t) {
    if (f == null || s == null || t == null) return [];
    // Build permutations directly into a LinkedHashSet to avoid intermediate list
    final set = <String>{};
    set.add('$f$s$t');
    set.add('$f$t$s');
    set.add('$s$f$t');
    set.add('$s$t$f');
    set.add('$t$f$s');
    set.add('$t$s$f');
    return set.toList();
  }

  // 7.
  @override
  Future<void> close() {
    // Dispose controllers and focus nodes to avoid memory leaks.
    digitTxtCtrl.dispose();
    amountTxtCtrl.dispose();
    digitFn.dispose();
    amountFn.dispose();
    return super.close();
  }
}
