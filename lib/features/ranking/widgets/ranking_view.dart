import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/data/models/winners_resp.dart';
import 'package:shwebo2d_v2/features/ranking/widgets/podium_block_ribbon.dart';

class RankingView extends StatefulWidget {
  final List<WinnerData> winners;
  const RankingView({super.key, required this.winners});

  @override
  State<RankingView> createState() => _RankingViewState();
}

class _RankingViewState extends State<RankingView> {
  late ScrollController scrollController;
  @override
  void initState() {
    scrollController = ScrollController();
    super.initState();
  }

  @override
  void didUpdateWidget(covariant RankingView oldWidget) {
    super.didUpdateWidget(oldWidget);
    doAfterBuild(() {
      scrollController.jumpTo(0.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    // API order preserved; display at most the first 100 winners.
    final limited = widget.winners.length > 100
        ? widget.winners.sublist(0, 100)
        : widget.winners;
    final one = limited.isNotEmpty ? limited[0] : WinnerData();
    final two = limited.length > 1 ? limited[1] : WinnerData();
    final three = limited.length > 2 ? limited[2] : WinnerData();
    final listCount = limited.length > 3 ? limited.length - 3 : 0;
    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 0),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          _podiumRibbonBlock(one: one, two: two, three: three),
          verticalHeight48,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(listCount, (index) {
              final winnerIndex = index + 3;
              if (index < 3) return emptyUI;
              return _buildListTile(limited[winnerIndex], winnerIndex);
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildListTile(WinnerData winner, int index) => Container(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: rubyColor3, width: 1)),
    ),
    margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 2),
    padding: const EdgeInsets.fromLTRB(0, 4, 12, 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: normalText(
              "${index + 1}",
              fontFamily: "SuperMario",
              fontSize: 24,
              textColor: rubyColor3,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        CircularProfile(
          url: winner.profileUrl,
          size: 36,
          borderColor: rubyColor3,
          bgColor: Colors.white,
          errorWidget: Icon(Icons.person, size: 28, color: rubyColor3),
        ),
        horizontalWidth8,
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (winner.name?.isNotEmpty == true)
                headerText(
                  winner.name,
                  textColor: rubyColor3,
                  fontWeight: FontWeight.w500,
                ),
              normalText(winner.phone, textColor: rubyColor3),
            ],
          ),
        ),
        horizontalWidth4,
        headerText(
          winner.amount.toCurrencyFormat(),
          textColor: rubyColor3,
          fontSize: 18,
        ).withDia(size: 18, color: rubyColor3),
      ],
    ),
  );

  Widget _podiumRibbonBlock({
    required WinnerData one,
    required WinnerData two,
    required WinnerData three,
  }) {
    final width = context.width;
    return Container(
      color: Colors.amber,
      padding: const EdgeInsets.fromLTRB(12, 24, 12, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          PodiumBlockRibbon(
            winner: two,
            width: width * 0.33 - 12,
            height: 110,
            color: primaryColor,
            label: "2",
            rank: 2,
          ),
          PodiumBlockRibbon(
            winner: one,
            width: width * 0.33 - 4,
            height: 130,
            color: primaryColor,
            label: "1",
            rank: 1,
          ),
          PodiumBlockRibbon(
            winner: three,
            width: width * 0.33 - 12,
            height: 105,
            color: primaryColor,
            label: "3",
            rank: 3,
          ),
        ],
      ),
    );
  }

  //
}
