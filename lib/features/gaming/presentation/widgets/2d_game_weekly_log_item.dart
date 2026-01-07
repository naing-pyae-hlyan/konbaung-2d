import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/2d_game_log_item.dart';

class GameWeeklyLogItem2D extends StatefulWidget {
  final GameData gameData;
  final int za2D;
  final bool isLast;
  const GameWeeklyLogItem2D({
    super.key,
    required this.gameData,
    required this.za2D,
    this.isLast = false,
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

    return MyCard(
      margin: widget.isLast ? EdgeInsets.only(bottom: 24) : EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          verticalHeight8,
          BuildLogDateHeader(date: date, key: widget.key),
          verticalHeight8,
          Container(
            color: blueBackgroundColor,
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                headerText("ရက်စွဲ", fontSize: 13, fontFamily: "Pyidaungsu"),
                Expanded(
                  flex: 2,
                  child: headerText(
                    "ထိုးကြေး",
                    fontSize: 13,
                    fontFamily: "Pyidaungsu",
                    textAlign: TextAlign.end,
                  ),
                ),

                SizedBox(
                  width: _width * 0.25,
                  child: headerText(
                    "ဂဏန်းများ",
                    fontSize: 13,
                    fontFamily: "Pyidaungsu",
                    textAlign: TextAlign.end,
                  ),
                ),
                SizedBox(
                  width: _width * 0.25,
                  child: headerText(
                    "ပေါက်သီး",
                    fontSize: 13,
                    fontFamily: "Pyidaungsu",
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
          verticalHeight4,

          ..._grouped.entries.map((val) {
            String date = val.key.parseToDate.ddMMME; // ရက်စွဲ
            List<GameLogDataModel> morningBets =
                val.value['morning'] ?? []; // မနက်ပိုင်းစာရင်း
            List<GameLogDataModel> eveningBets =
                val.value['evening'] ?? []; // ညနေပိုင်းစာရင်း
            return Column(
              children: [
                ...morningBets.map((data) {
                  return BuildBetLogItem2(
                    data: data,
                    screenWidth: _width,
                    za: widget.za2D,
                  );
                }),
                ...eveningBets.map((data) {
                  return normalText(data.totalAmount.toCurrencyFormat());
                }),
              ],
            );
          }),
          BuildTotalLogItem(
            gameData: widget.gameData,
            za: widget.za2D,
            width: _width,
            key: widget.key,
            date: date,
          ),
        ],
      ),
    );
  }
}
