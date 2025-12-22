import 'package:shwebo2d_v2/core_exp.dart';

class LabeledCheckbox extends StatelessWidget {
  const LabeledCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final Function onChanged;
  @override
  Widget build(BuildContext context) {
    return Clickable(
      onTap: () {
        onChanged(!value);
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Checkbox(
            value: value,
            checkColor: Colors.white,
            activeColor: primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            onChanged: (bool? newValue) {
              onChanged(newValue);
            },
          ),
          normalText(label),
        ],
      ),
    );
  }
}
