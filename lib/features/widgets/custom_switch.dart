import 'package:shwebo2d_v2/core_exp.dart';

class CustomSwitch extends StatefulWidget {
  const CustomSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.activeText,
    required this.deActiveText,
    required this.activeColor,
    required this.deActiveColor,
    required this.activeTextColor,
    required this.deActiveTextColor,
    this.width = 96.0,
    this.height = 35.0,
    this.radius = 4.0,
  });

  final bool? value;
  final ValueChanged<bool> onChanged;
  final Color? activeColor, deActiveColor, activeTextColor, deActiveTextColor;
  final double width, height, radius;
  final String? activeText, deActiveText;

  @override
  State<CustomSwitch> createState() => _CustomSwitchState();
}

class _CustomSwitchState extends State<CustomSwitch>
    with SingleTickerProviderStateMixin {
  late Animation _animation;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 60),
    );
    _animation =
        AlignmentTween(
          begin: widget.value! ? Alignment.centerRight : Alignment.centerLeft,
          end: widget.value! ? Alignment.centerLeft : Alignment.centerRight,
        ).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.linear),
        );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return GestureDetector(
          onTap: () {
            if (_animationController.isCompleted) {
              _animationController.reverse();
            } else {
              _animationController.forward();
            }
            widget.value == false
                ? widget.onChanged(true)
                : widget.onChanged(false);
          },
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius),
              color: _animation.value == Alignment.centerLeft
                  ? widget.deActiveColor
                  : widget.activeColor,
              // border: Border.all(width: 2, color: primaryColor),
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 2.0, bottom: 2.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Visibility(
                    visible: _animation.value == Alignment.centerRight,
                    child: Container(
                      width: widget.width / 2 - 3,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: _text(widget.activeText!, widget.activeTextColor!),
                    ),
                  ),
                  Align(
                    alignment: _animation.value,
                    child: Container(
                      width: widget.width / 2 - 5,
                      height: widget.width - 2,
                      decoration: BoxDecoration(
                        shape: BoxShape.rectangle,
                        color: widget.activeTextColor,
                        borderRadius: BorderRadius.circular(widget.radius),
                      ),
                      child: Center(
                        child: _text(
                          _animation.value == Alignment.centerRight
                              ? widget.deActiveText!
                              : widget.activeText!,
                          widget.deActiveTextColor!,
                        ),
                      ),
                    ),
                  ),
                  Visibility(
                    visible: _animation.value == Alignment.centerLeft,
                    child: Container(
                      width: widget.width / 2 - 3,
                      alignment: Alignment.center,
                      child: _text(
                        widget.deActiveText!,
                        widget.activeTextColor!,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Text _text(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 16.0,
        color: color,
        fontWeight: FontWeight.w900,
        fontFamily: 'Pyidaungsu',
      ),
    );
  }
}
