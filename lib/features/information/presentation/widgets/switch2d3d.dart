import 'package:shwebo2d_v2/core_exp.dart';

class SwitchAction {
  String label;
  bool selected;
  SwitchAction({required this.label, required this.selected});
}

class Switch2d3d extends StatefulWidget {
  final Function(bool) onSelectedTab;
  const Switch2d3d({super.key, required this.onSelectedTab});

  @override
  State<Switch2d3d> createState() => _Switch2d3dState();
}

class _Switch2d3dState extends State<Switch2d3d> {
  final List<SwitchAction> actions = [];

  @override
  void initState() {
    super.initState();
    actions.clear();
    actions.addAll([
      SwitchAction(label: "2D", selected: true),
      SwitchAction(label: "3D", selected: false),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(defaultRadius + 2),
        color: Colors.white,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(actions.length, (i) {
          return _buildItem(
            actions[i],
            onTap: () {
              if (actions[i].selected) return;
              setState(() {
                for (final ac in actions) {
                  ac.selected = false;
                }
                actions[i].selected = true;
              });
              widget.onSelectedTab(actions[i].label == "2D");
            },
          );
        }),
      ),
    );
  }

  Widget _buildItem(SwitchAction action, {required Function() onTap}) =>
      Clickable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            // borderRadius: BorderRadius.circular(defaultRadius),
            color: action.selected ? darkBlue : Colors.white,
            // border: Border.all(color: darkBlue),
          ),
          child: normalText(
            action.label,
            textColor: action.selected ? Colors.white : primaryColor,
          ),
        ),
      );
}
