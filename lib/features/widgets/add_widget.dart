import 'package:dotted_border/dotted_border.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class AddDotBorder extends StatelessWidget {
  final String? label;
  final Function() onTap;
  const AddDotBorder({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: scaffoldBackgroundColor,
      surfaceTintColor: scaffoldBackgroundColor,
      shadowColor: purpleBackgroundColor,
      borderRadius: BorderRadius.circular(defaultRadius),
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          padding: EdgeInsets.all(16),
          color: Colors.grey,
          strokeWidth: 1,
          radius: Radius.circular(defaultRadius),
          dashPattern: [10, 5],
        ),
        child: SizedBox(
          width: double.maxFinite,
          // padding: EdgeInsets.all(16),
          child: Column(
            children: [
              IconButton(
                onPressed: onTap,
                icon: Icon(Bootstrap.plus_circle, color: Colors.grey, size: 36),
              ),
              verticalHeight8,
              normalText(label, fontWeight: FontWeight.bold),
            ],
          ),
        ),
      ),
    );
  }
}
