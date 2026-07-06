import 'package:flutter/material.dart';
import 'package:shwebo2d_v2/core/_exp.dart';
import 'package:shwebo2d_v2/features/ranking/presentation/widgets/podium_block.dart';
import 'package:shwebo2d_v2/features/ranking/presentation/widgets/podium_block_ribbon.dart';
import 'package:shwebo2d_v2/features/ranking/presentation/widgets/podium_ribbon.dart';

enum RankingStatus { twoD, threeD }

class RankingView extends StatefulWidget {
  const RankingView({super.key, required this.status});
  final RankingStatus status;

  @override
  State<RankingView> createState() => _RankingViewState();
}

class _RankingViewState extends State<RankingView> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          verticalHeight8,
          // _podiumRibbon(),
          // verticalHeight8,
          // _podium(),
          // verticalHeight8,
          _podiumRibbonBlock(),
        ],
      ),
    );
  }

  Widget _podium() {
    final width = context.width;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        PodiumBlock(
          width: width * 0.3 - 4,
          height: 110,
          color: primaryColor,
          label: "2",
          rank: 2,
        ),
        horizontalWidth4,
        PodiumBlock(
          width: width * 0.3,
          height: 140,
          color: primaryColor,
          label: "1",
          rank: 1,
        ),
        horizontalWidth4,
        PodiumBlock(
          width: width * 0.3 - 4,
          height: 100,
          color: primaryColor,
          label: "3",
          rank: 3,
        ),
      ],
    );
  }

  Widget _podiumRibbon() {
    final width = context.width;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PodiumRibbon(
          width: width * 0.3 - 4,
          height: 160,
          color: primaryColor,
          label: "2",
          rank: 2,
        ),
        horizontalWidth8,
        PodiumRibbon(
          width: width * 0.3,
          height: 180,
          color: primaryColor,
          label: "1",
          rank: 1,
        ),
        horizontalWidth8,
        PodiumRibbon(
          width: width * 0.3 - 4,
          height: 140,
          color: primaryColor,
          label: "3",
          rank: 3,
        ),
      ],
    );
  }

  Widget _podiumRibbonBlock() {
    final width = context.width;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        PodiumBlockRibbon(
          width: width * 0.3 - 4,
          height: 160,
          color: primaryColor,
          label: "2",
          rank: 2,
        ),
        horizontalWidth8,
        PodiumBlockRibbon(
          width: width * 0.3,
          height: 180,
          color: primaryColor,
          label: "1",
          rank: 1,
        ),
        horizontalWidth8,
        PodiumBlockRibbon(
          width: width * 0.3 - 4,
          height: 140,
          color: primaryColor,
          label: "3",
          rank: 3,
        ),
      ],
    );
  }
}
