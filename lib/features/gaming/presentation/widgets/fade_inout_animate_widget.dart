import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

class _FadeInoutAnimateWidgetState extends State<FadeInoutAnimateWidget> {
  double opacity = 1.0;

  void _changeOpacity() {
    Future.delayed(Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          opacity = opacity == 0.0 ? 1.0 : 0.0;
          _changeOpacity();
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _changeOpacity();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LiveCubit, LiveState>(
      buildWhen: (previous, current) => current is LiveAnimateState,
      builder: (_, state) {
        if (state is LiveAnimateStart) {
          return _buildAnimatedWidget();
        }
        return widget.child1;
      },
    );
  }

  Widget _buildAnimatedWidget() => Stack(
    alignment: Alignment.center,
    children: [
      AnimatedOpacity(
        opacity: opacity,
        duration: const Duration(seconds: 1),
        child: widget.child1,
      ),
      AnimatedOpacity(
        opacity: opacity == 1 ? 0 : 1,
        duration: const Duration(seconds: 1),
        child: widget.child2,
      ),
    ],
  );
}
