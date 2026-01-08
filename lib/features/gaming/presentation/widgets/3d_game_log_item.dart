import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/game_log_2d_3d_weekly_details_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/2d_game_log_item.dart';

class GameLogItem3D extends StatefulWidget {
  final GameData gameData;
  final int za3D;
  final bool isLast;
  const GameLogItem3D({
    super.key,
    required this.gameData,
    required this.za3D,
    this.isLast = false,
  });

  @override
  State<GameLogItem3D> createState() => _GameLogItem3DState();
}

class _GameLogItem3DState extends State<GameLogItem3D> {
  double _width = 0;
  late Map<String, Map<String, List<GameLogDataModel>>> _grouped;

  @override
  void initState() {
    super.initState();
    _grouped = widget.gameData.groupBetsByDate();
  }

  @override
  void didUpdateWidget(covariant GameLogItem3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.gameData, widget.gameData)) {
      _grouped = widget.gameData.groupBetsByDate();
    }
  }

  @override
  Widget build(BuildContext context) {
    _width = context.width;
    String date = widget.gameData.date.parseToDate.ddMMMyyyyEE;

    return MyCard(
      margin: widget.isLast ? EdgeInsets.only(bottom: 24) : EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          verticalHeight8,
          BuildLogDateHeader(date: date, key: widget.key),
          verticalHeight8,
          const BetLogTitle(
            label1: "ရက်စွဲ",
            label2: "ထိုးကြေး",
            label3: "ဂဏန်းများ",
            label4: "ပေါက်သီး",
          ),
          verticalHeight4,
          ..._grouped.entries.map((val) {
            final grouped = val.value['morning'] ?? [];
            if (grouped.isEmpty) return emptyUI;
            return _build3dLog(
              grouped: grouped,
              date: val.key.parseToDate.ddMMMyyyy,
            );
          }),

          verticalHeight8,
          BuildTotalLogItem(
            gameData: widget.gameData,
            za: widget.za3D,
            width: _width,
            key: widget.key,
            is3D: true,
          ),
        ],
      ),
    );
  }

  Widget _build3dLog({
    required String date,
    required List<GameLogDataModel> grouped,
  }) {
    bool isP = false;
    bool isR = false;
    int totalAmount = 0;
    final count = grouped.fold<int>(0, (previousValue, element) {
      totalAmount += element.totalBetAmount ?? 0;
      if (element.p == 1) {
        isP = true;
      }
      if (element.r == 1) {
        isR = true;
      }
      return previousValue + (element.logs.length);
    });
    bool isWin = isP || isR;

    return Clickable(
      onTap: () {
        context.push(
          GameLog2DWeeklyAnd3DDetailsScreen(
            title: "3D",
            logs: grouped,
            za: widget.za3D,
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
              fontWeight: isWin ? FontWeight.bold : FontWeight.normal,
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
                      text: isP
                          ? "P"
                          : isR
                          ? "R"
                          : "-",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 13,
                        fontWeight: isWin ? FontWeight.bold : FontWeight.normal,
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
