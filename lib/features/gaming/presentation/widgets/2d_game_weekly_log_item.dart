import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/2d_game_log_item.dart';

class GameWeeklyLogItem2D extends StatefulWidget {
  final GameData gameData;
  final int za2D;
  const GameWeeklyLogItem2D({
    super.key,
    required this.gameData,
    required this.za2D,
  });

  @override
  State<GameWeeklyLogItem2D> createState() => _GameWeeklyLogItem2DState();
}

class _GameWeeklyLogItem2DState extends State<GameWeeklyLogItem2D> {
  double _width = 0;
  late Map<String, Map<String, List<GameLogDataModel>>> _grouped;

  @override
  void initState() {
    super.initState();
    _grouped = widget.gameData.groupBetsByDate();
  }

  @override
  void didUpdateWidget(covariant GameWeeklyLogItem2D oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.gameData, widget.gameData)) {
      _grouped = widget.gameData.groupBetsByDate();
    }
  }

  @override
  Widget build(BuildContext context) {
    _width = context.width;
    final dates = widget.gameData.date?.split("to");
    final date =
        "${dates?[0].parseToDate.ddMMMyyyyEE} to ${dates?[1].parseToDate.ddMMMyyyyEE}";

    return Card(
      margin: EdgeInsets.zero,
      elevation: 4,
      shadowColor: purpleBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(defaultRadius),
      ),
      color: Colors.white,
      surfaceTintColor: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          verticalHeight8,
          BuildLogDateHeader(date: date, key: widget.key),
          const MyDivider(),
          ..._grouped.entries.map((val) {
            String date = val.key.parseToDate.ddMMME; // ရက်စွဲ
            List<GameLogDataModel> morningBets =
                val.value['morning'] ?? []; // မနက်ပိုင်းစာရင်း
            List<GameLogDataModel> eveningBets =
                val.value['evening'] ?? []; // ညနေပိုင်းစာရင်း
            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    BuildBetLogContainer(
                      title: "$date Morning",
                      isLeft: true,
                      logs: morningBets,
                      width: _width,
                    ),
                    BuildBetLogContainer(
                      title: "Evening",
                      isLeft: false,
                      logs: eveningBets,
                      width: _width,
                    ),
                  ],
                ),
                const MyDivider(),
              ],
            );
          }),
          BuildTotalLogItem(
            gameData: widget.gameData,
            za: widget.za2D,
            width: _width,
            key: widget.key,
          ),
        ],
      ),
    );
  }
}
