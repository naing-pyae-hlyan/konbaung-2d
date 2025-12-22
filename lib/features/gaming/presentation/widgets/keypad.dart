import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class Keypad extends StatelessWidget {
  final String? text;
  final IconData? icon;
  final bool isNumber;
  final double height;
  final bool hugeFontSize;
  final bool smallIconSize;
  final Color? bgColor;
  final double? width;
  final bool textIsBurmese;
  final Function() onTap;
  const Keypad({
    super.key,
    this.text,
    this.icon,
    this.bgColor,
    this.width,
    this.height = 44,
    this.isNumber = false,
    this.hugeFontSize = false,
    this.smallIconSize = false,
    this.textIsBurmese = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = bgColor ?? (isNumber ? Colors.white : primaryColor);

    return InkWell(
      onTap: () async {
        try {
          await HapticFeedback.vibrate();
        } catch (_) {}
        onTap();
      },
      borderRadius: BorderRadius.circular(defaultRadius),
      child: Container(
        width: width ?? (context.width / 4 - 8),
        height: height,
        decoration: BoxDecoration(
          border: Border.all(color: bgColor ?? primaryColor),
          borderRadius: BorderRadius.circular(defaultRadius),
          color: backgroundColor,
        ),
        alignment: Alignment.center,
        child: (text != null && icon == null)
            ? headerText(
                text,
                fontSize: hugeFontSize
                    ? (textIsBurmese ? 16 : 22)
                    : (isNumber ? 22 : 18),
                textColor: isNumber ? primaryColor : Colors.white,
                fontWeight: FontWeight.w500,
              )
            : Icon(icon, color: Colors.white, size: smallIconSize ? 10 : 28),
      ),
    );
  }
}

Widget ActionKeypads({
  String? text1,
  IconData? icon1,
  required String text2,
  required String text3,
  required String text4,
  required String text5,
  required Function() onTap1,
  required Function() onTap2,
  required Function() onTap3,
  required Function() onTap4,
  required Function() onTap5,
  bool isNumber1 = true,
  bool isNumber2 = true,
  bool isNumber3 = true,
  bool isNumber4 = true,
  bool isNumber5 = true,
  bool hugeFontSize1 = false,
  bool smallIconSize1 = false,
  Color? color1,
  bool textIsMM1 = false,
}) => Column(
  mainAxisAlignment: MainAxisAlignment.start,
  children: [
    Keypad(
      text: text1,
      icon: icon1,
      onTap: onTap1,
      isNumber: isNumber1,
      hugeFontSize: hugeFontSize1,
      bgColor: color1,
      textIsBurmese: textIsMM1,
      smallIconSize: smallIconSize1,
    ),
    verticalHeight4,
    Keypad(text: text2, onTap: onTap2, isNumber: isNumber2),
    verticalHeight4,
    Keypad(text: text3, onTap: onTap3, isNumber: isNumber3),
    verticalHeight4,
    Keypad(text: text4, onTap: onTap4, isNumber: isNumber4),
    verticalHeight4,
    Keypad(text: text5, onTap: onTap5, isNumber: isNumber5),
  ],
);

Widget ControlKeypads({
  IconData? iconDel,
  required String textR,
  required String textSlash,
  required String textEnter,
  required Function() onPressedDel,
  required Function() onPressedR,
  required Function() onPressedSlash,
  required Function() onPressedEnter,
}) => Column(
  mainAxisAlignment: MainAxisAlignment.start,
  children: [
    Keypad(icon: iconDel, isNumber: false, onTap: onPressedDel),
    verticalHeight4,
    Keypad(
      text: textR,
      hugeFontSize: true,
      bgColor: yellowColor,
      onTap: onPressedR,
    ),
    verticalHeight4,
    Keypad(text: textSlash, onTap: onPressedSlash),
    verticalHeight4,
    Keypad(text: textEnter, height: 92, onTap: onPressedEnter),
  ],
);
