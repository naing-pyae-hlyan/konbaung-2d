import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/2d_game_log_item.dart';

class GameLog2DWeeklyAnd3DDetailsScreen extends StatelessWidget {
  final String title;
  final List<GameLogDataModel> logs;
  final int za;
  final int totalAmount;
  final String date;
  const GameLog2DWeeklyAnd3DDetailsScreen({
    super.key,
    required this.title,
    required this.logs,
    required this.za,
    required this.totalAmount,
    required this.date,
  });

  int yawKyay(List<GameBetModel> games) {
    return games.fold<int>(0, (previousValue, model) {
      if (model.p == 1) {
        return previousValue + ((model.amount ?? 0) * za);
      } else if (model.r == 1) {
        return previousValue + ((model.amount ?? 0) * 10);
      } else {
        return previousValue;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = context.width;
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: MyAppBar(
        title: title,
        automaticallyImplyLeading: true,
        centerTitle: false,
        actions: [normalText(date, textColor: Colors.white)],
      ),
      body: Column(
        children: [
          _buildHeader(width),
          verticalHeight4,
          Expanded(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: logs.length,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              separatorBuilder: (_, _) => verticalHeight16,
              itemBuilder: (_, index) {
                final GameLogDataModel log = logs[index];
                final yawkyay = yawKyay(log.logs);
                return MyCard(
                  margin: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      verticalHeight8,
                      BuildLogDateHeader(
                        date: log.date.formatHHmmAAA,
                        icon: Bootstrap.clock_history,
                      ),
                      verticalHeight8,
                      Column(
                        children: List.generate(log.logs.length, (index) {
                          final model = log.logs[index];
                          final isWin = model.p == 1;
                          final isWinR = model.r == 1;
                          final winwin = isWin || isWinR;

                          return Container(
                            color: isWin
                                ? successColor
                                : (index.isOdd
                                      ? Colors.white
                                      : scaffoldBackgroundColor),
                            padding: const EdgeInsets.symmetric(
                              vertical: 4.0,
                              horizontal: 16,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: normalText(
                                    model.number ?? "",
                                    fontWeight: winwin
                                        ? FontWeight.bold
                                        : FontWeight.w500,

                                    textAlign: TextAlign.start,
                                  ),
                                ),
                                horizontalWidth8,
                                Expanded(
                                  flex: 2,
                                  child: normalText(
                                    model.amount.toCurrencyFormat(),
                                    fontWeight: winwin
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    textAlign: TextAlign.end,
                                  ),
                                ),
                                SizedBox(
                                  width: width * 0.25,
                                  child: normalText(
                                    model.p == 1 ? "P" : "-",
                                    fontSize: 14,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                      if (log.note?.isNotEmpty == true) ...[
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: normalText(
                            "မှတ်ချက်။ ${log.note}",
                            fontSize: 12,
                            textAlign: TextAlign.start,
                            height: 1,
                            wordSpacing: 1,
                            letterSpacing: 1,
                            maxLine: 4,
                            fontFamily: "Pyidaungsu",
                          ),
                        ),
                      ],
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(defaultRadius),
                            bottomRight: Radius.circular(defaultRadius),
                          ),
                          color: successBackgroundColor,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 16,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              children: [
                                headerText(
                                  "ထိုးကြေး",
                                  fontSize: 14,
                                  fontFamily: "Pyidaungsu",
                                ),
                                verticalHeight4,
                                headerText(
                                  log.totalBetAmount.toCurrencyFormat(),
                                  fontSize: 14,
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                headerText(
                                  "လျော်ကြေး",
                                  fontSize: 14,
                                  fontFamily: "Pyidaungsu",
                                ),
                                verticalHeight4,
                                headerText(
                                  yawkyay.toCurrencyFormat(needPlusSign: true),
                                  fontSize: 14,
                                  textColor: currencyGreen,
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                headerText(
                                  "သင့်ငွေ",
                                  fontSize: 14,
                                  fontFamily: "Pyidaungsu",
                                ),
                                verticalHeight4,
                                headerText(
                                  (yawkyay - log.totalBetAmount!)
                                      .toCurrencyFormat(needPlusSign: true),
                                  textColor:
                                      (yawkyay - log.totalBetAmount!) >= 0
                                      ? currencyGreen
                                      : currencyRed,
                                  fontSize: 14,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          // _buildTotal(),
          verticalHeight24,
        ],
      ),
    );
  }

  Widget _buildHeader(double width) => Container(
    color: hintColor,
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // headerText("အချိန်", fontSize: 13, fontFamily: "Pyidaungsu"),
        Expanded(
          child: headerText(
            "ဂဏန်းများ",
            fontSize: 14,
            fontFamily: "Pyidaungsu",
            textAlign: TextAlign.start,
          ),
        ),
        Expanded(
          child: headerText(
            "ထိုးကြေး",
            fontSize: 14,
            fontFamily: "Pyidaungsu",
            textAlign: TextAlign.end,
          ),
        ),
        SizedBox(
          width: width * 0.25,
          child: headerText(
            "ပေါက်သီး",
            fontSize: 14,
            fontFamily: "Pyidaungsu",
            textAlign: TextAlign.end,
          ),
        ),
      ],
    ),
  );
}
