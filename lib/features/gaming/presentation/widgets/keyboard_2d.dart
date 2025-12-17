import 'package:shwebo2d_v2/core_exp.dart';

void showKeyboard2D(BuildContext context) {
  showModalBottomSheet(
    context: context,
    barrierColor: Colors.transparent,
    isDismissible: true,
    isScrollControlled: true,
    enableDrag: false,
    builder: (ctx) {
      return Wrap(children: [Keyboard2d()]);
    },
  );
}

class Keyboard2d extends StatefulWidget {
  const Keyboard2d({super.key});

  @override
  State<Keyboard2d> createState() => _Keyboard2dState();
}

class _Keyboard2dState extends State<Keyboard2d> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        width: context.width,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(defaultRadius),
            topRight: Radius.circular(defaultRadius),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [verticalHeight4],
        ),
      ),
    );
  }
}
