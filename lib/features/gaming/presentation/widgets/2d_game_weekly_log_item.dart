import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/game_log_2d_weekly_details_screen.dart';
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

    return MyCard(
      margin: widget.isLast ? EdgeInsets.only(bottom: 24) : EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          verticalHeight8,
          BuildLogDateHeader(date: widget.gameData.date ?? "", key: widget.key),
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
            final grouped = val.value['morning'] ?? [];
            if (grouped.isEmpty) return emptyUI;
            return _buildWeeklyLog(
              grouped: grouped,
              date: val.key.parseToDate.ddMMMyyyy,
            );
          }),

          ..._grouped.entries.map((val) {
            final grouped = val.value['evening'] ?? [];
            if (grouped.isEmpty) return emptyUI;
            return _buildWeeklyLog(
              grouped: grouped,
              date: val.key.parseToDate.ddMMMyyyy,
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

  Widget _buildWeeklyLog({
    required String date,
    required List<GameLogDataModel> grouped,
  }) {
    bool isP = false;
    int totalAmount = 0;
    final count = grouped.fold<int>(0, (previousValue, element) {
      totalAmount += element.totalBetAmount ?? 0;
      if (element.p == 1) {
        isP = true;
      }
      return previousValue + (element.logs.length);
    });

    return Clickable(
      onTap: () {
        context.push(
          GameLog2DWeeklyDetailsScreen(
            logs: grouped,
            za: widget.za2D,
            totalAmount: totalAmount,
            date: date,
          ),
        );
      },
      borderRadius: BorderRadius.zero,
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: hintColor, width: 0.3)),
        ),
        margin: const EdgeInsets.only(bottom: 1),
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 7),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            normalText(
              date,
              fontWeight: isP ? FontWeight.bold : FontWeight.normal,
              fontSize: 12,
              wordSpacing: 1,
              letterSpacing: 1,
            ),
            Expanded(
              flex: 2,
              child: normalText(
                totalAmount.toCurrencyFormat(),
                textAlign: TextAlign.end,
                fontWeight: isP ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            SizedBox(
              width: _width * 0.25,
              child: normalText(
                "$count ကွက်",
                textAlign: TextAlign.end,
                fontSize: 13,
                fontFamily: "Pyidaungsu",
              ),
            ),
            SizedBox(
              width: _width * 0.25,
              child: RichText(
                textAlign: TextAlign.end,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: isP ? "P" : "-",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 13,
                        fontWeight: isP ? FontWeight.bold : FontWeight.normal,
                        fontFamily: "Roboto",
                      ),
                    ),
                    TextSpan(
                      text: "  (နှိပ်ရန်)",
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 13,
                        fontFamily: "Pyidaungsu",
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
