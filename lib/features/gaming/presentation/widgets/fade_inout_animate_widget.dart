import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_state.dart';

class FadeInoutAnimateWidget extends StatefulWidget {
  final Widget child1;
  final Widget child2;
  const FadeInoutAnimateWidget({
    super.key,
    required this.child1,
    required this.child2,
  });

  @override
  State<FadeInoutAnimateWidget> createState() => _FadeInoutAnimateWidgetState();
}

class _FadeInoutAnimateWidgetState extends State<FadeInoutAnimateWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Controller drives opacity between 0..1. We start stopped (value = 1)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _controller.value = 1.0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use BlocListener to start/stop the animation when LiveAnimateState changes.
    return BlocConsumer<LiveCubit, LiveState>(
      listenWhen: (previous, current) => current is LiveAnimateState,
      buildWhen: (previous, current) => current is LiveAnimateState,
      listener: (_, state) {
        if (state is LiveAnimateStart) {
          if (!_controller.isAnimating) {
            _controller.repeat(reverse: true);
          }
        } else if (state is LiveAnimateStop) {
          if (_controller.isAnimating) {
            _controller.stop();
          }
          // Ensure child1 is fully visible when animation stops
          _controller.value = 1.0;
        }
      },
      builder: (_, state) {
        if (state is LiveAnimateStop) {
          return widget.child1;
        }
        return AnimatedBuilder(
          animation: _controller,
          builder: (_, _) {
            final double v = _controller.value;
            return Stack(
              alignment: Alignment.center,
              children: [
                Opacity(opacity: 1 - v, child: widget.child1),
                Opacity(opacity: v, child: widget.child2),
              ],
            );
          },
        );
      },
    );
  }
}
