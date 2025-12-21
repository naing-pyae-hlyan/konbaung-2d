import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_bet_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_copy_paste_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_quick_select_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_dialog_kyway.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_dialog_limitted.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_input.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keypad.dart';

void showKeyboard2D(BuildContext context) {
  showModalBottomSheet(
    context: context,
    barrierColor: Colors.black54,
    isDismissible: true,
    isScrollControlled: true,
    enableDrag: false,
    backgroundColor: Colors.white,

    builder: (ctx) {
      // BlocProvider will close the cubit automatically when the sheet is dismissed.
      return Wrap(children: [const Keyboard2D()]);
    },
  );
}

class Keyboard2D extends StatefulWidget {
  const Keyboard2D({super.key});

  @override
  State<Keyboard2D> createState() => _Keyboard2DState();
}

class _Keyboard2DState extends State<Keyboard2D> {
  late double _width;
  late KeyboardCubit _kbCubit;
  late BetUICubit _betUICubit;

  @override
  void initState() {
    super.initState();
    _kbCubit = context.read<KeyboardCubit>();
    _betUICubit = context.read<BetUICubit>();
    _kbCubit.start(KeyboardCubitEnum.TWO);
  }

  @override
  void dispose() {
    // Don't close the cubit here: the BlocProvider that created it will close it
    // automatically when the sheet is dismissed. Just call super.dispose().
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _width = context.width;
    return SafeArea(
      child: Container(
        width: _width,
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(defaultRadius),
            topRight: Radius.circular(defaultRadius),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 4,
              width: 96,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(defaultRadius),
                color: primaryColor,
              ),
            ),
            verticalHeight16,
            // Input Number & Amount
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                KeyboardInputField(
                  controller: _kbCubit.digitTxtCtrl,
                  fn: _kbCubit.digitFn,
                  width: _width * 0.45 + 8,
                  hintText: "ဂဏန်း",
                  errorCode: -1,
                ),
                horizontalWidth8,
                KeyboardInputField(
                  controller: _kbCubit.amountTxtCtrl,
                  fn: _kbCubit.amountFn,
                  width: _width * 0.45 + 8,
                  hintText: "ပမာဏ",
                  errorCode: -2,
                ),
              ],
            ),
            verticalHeight12,

            // ခွေ & ပြည့်ဂဏန်း
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Keypad(
                  text: "ခွေ",
                  hugeFontSize: true,
                  width: _width / 2 - 10,
                  textIsBurmese: true,
                  onTap: () {
                    BetKywayDialog.show(
                      context,
                      kbEnum: KeyboardCubitEnum.TWO,
                      onPressedKhway: (BetModelGroup group) {
                        _betUICubit.insert(group);

                        context.pop(rootNavigator: true);
                      },
                    );
                  },
                ),
                Keypad(
                  text: "ပြည့်ဂဏန်း",
                  hugeFontSize: true,
                  width: _width / 2 - 10,
                  bgColor: Colors.indigo,
                  textIsBurmese: true,
                  onTap: () {
                    BetLimittedDialog.show(context);
                  },
                ),
              ],
            ),
            verticalHeight4,

            // KeyCaps
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ActionKeypads(
                  text1: 'အမြန်',
                  text2: '7',
                  text3: '4',
                  text4: '1',
                  text5: '0',
                  onTap1: () {
                    context.push(
                      QuickSelectScreen(
                        onSelectedLotaya:
                            (List<BetModelGroup> quickSelectGroups) {
                              _betUICubit.insertMultiple(quickSelectGroups);
                            },
                      ),
                    );
                  },
                  onTap2: () => _kbCubit.setDigit("7"),
                  onTap3: () => _kbCubit.setDigit("4"),
                  onTap4: () => _kbCubit.setDigit("1"),
                  onTap5: () => _kbCubit.setDigit("0"),
                  isNumber1: false,
                  hugeFontSize1: true,
                  color1: darkBlue,
                  textIsMM1: true,
                ),
                ActionKeypads(
                  icon1: Bootstrap.asterisk,
                  text2: '8',
                  text3: '5',
                  text4: '2',
                  text5: '00',
                  onTap1: () => _kbCubit.setDigit("*"),
                  onTap2: () => _kbCubit.setDigit("8"),
                  onTap3: () => _kbCubit.setDigit("5"),
                  onTap4: () => _kbCubit.setDigit("2"),
                  onTap5: () => _kbCubit.setDigit("00"),
                  isNumber1: false,
                  smallIconSize1: true,
                ),
                ActionKeypads(
                  icon1: Bootstrap.clipboard,
                  text2: '9',
                  text3: '6',
                  text4: '3',
                  text5: '000',
                  onTap1: () {
                    context.push(const CopyPasteScreen2D());
                  },
                  onTap2: () => _kbCubit.setDigit("9"),
                  onTap3: () => _kbCubit.setDigit("6"),
                  onTap4: () => _kbCubit.setDigit("3"),
                  onTap5: () => _kbCubit.setDigit("000"),
                  isNumber1: false,
                ),
                ControlKeypads(
                  iconDel: Bootstrap.backspace,
                  textR: "R",
                  textSlash: "/",
                  textEnter: "ENTER",
                  onPressedDel: () => _kbCubit.onPressedDel(),
                  onPressedR: () => _kbCubit.onPressedR(),
                  onPressedSlash: () => _kbCubit.onPressedSlash(),
                  onPressedEnter: () => _kbCubit.onPressedEnter(
                    enterCallback: (BetModelGroup group) {
                      _betUICubit.insert(group);
                    },
                  ),
                ),
              ],
            ),
            verticalHeight16,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Keypad(
                  text: "ထိုးမည်",
                  width: _width * 0.7 + 8,
                  onTap: () {
                    _kbCubit.onPressedBet(
                      enterCallback: (group) {
                        _betUICubit.insert(group);
                      },
                      next: () {
                        if (_betUICubit.betList.isEmpty) {
                          _kbCubit.onPressedEnter(
                            enterCallback: (group) {
                              _betUICubit.insert(group);
                            },
                          );
                        } else {
                          // close current menuBottonSheet
                          context.pop(rootNavigator: true);
                          context.push(const BetScreen2D());
                        }
                      },
                    );
                  },
                ),
                Keypad(
                  icon: Bootstrap.keyboard,
                  onTap: () {
                    context.pop(rootNavigator: true);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
