import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';

class GameLog2DWeeklyDetailsScreen extends StatelessWidget {
  final List<GameLogDataModel> logs;
  final int za;
  final int totalAmount;
  final String date;
  const GameLog2DWeeklyDetailsScreen({
    super.key,
    required this.logs,
    required this.za,
    required this.totalAmount,
    required this.date,
  });

  String winText(int? p, int? r) {
    return (p == 1)
        ? 'P'
        : (r == 1)
        ? 'R'
        : '';
  }

  int yawKyay(List<GameBetModel> games) {
    return games.fold<int>(0, (previousValue, model) {
      if (model.p == 1) {
        return previousValue + ((model.amount ?? 0) * za);
      } else if (model.r == 1) {
        return previousValue + ((model.amount ?? 0) * za);
      } else {
        return previousValue;
      }
    });
    // return logs.fold<int>(0, (previousValue, model) {
    //   if (model.p == 1) {
    //     return previousValue + ((model.amount ?? 0) * za);
    //   } else if (model.r == 1) {
    //     return previousValue + ((model.amount ?? 0) * za);
    //   } else {
    //     return previousValue;
    //   }
    // });
  }

  @override
  Widget build(BuildContext context) {
    final width = context.width;
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: MyAppBar(
        title: "2D(Weekly)",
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
                final log = logs[index];
                final yawkyay = yawKyay(log.logs);
                // final isWin = log.p == 1 || log.r == 1;
                return MyCard(
                  color: descriptionColor,
                  margin: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: headerText(
                          log.date.formatHHmmAAA,
                          textColor: Colors.white,
                        ),
                      ),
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
                                      ? hintColor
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
                                    winText(model.p, model.r),
                                    fontSize: 14,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: descriptionColor,
                              width: 0.7,
                            ),
                          ),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(defaultRadius),
                            bottomRight: Radius.circular(defaultRadius),
                          ),
                          color: hintColor,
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
                                  "-${(log.totalBetAmount! - yawkyay).toCurrencyFormat()}",
                                  textColor: currencyRed,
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

  // Widget _buildTotal() => Padding(
  //   padding: const EdgeInsets.symmetric(horizontal: 8),
  //   child: MyCard(
  //     child: Padding(
  //       padding: const EdgeInsets.all(8.0),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: [
  //               headerText(
  //                 "စုစုပေါင်းထိုးကြေး",
  //                 fontSize: 13,
  //                 fontFamily: "Pyidaungsu",
  //               ),
  //               headerText(
  //                 data.totalBetAmount.toCurrencyFormat(),
  //                 fontSize: 14,
  //               ).withDia(),
  //             ],
  //           ),
  //           if ((data.commession ?? 0) > 0) ...[
  //             verticalHeight4,
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 headerText(
  //                   "ကော်မရှင်",
  //                   fontSize: 13,
  //                   fontFamily: "Pyidaungsu",
  //                 ),
  //                 headerText(
  //                   data.commession.toCurrencyFormat(),
  //                   fontSize: 14,
  //                 ).withDia(),
  //               ],
  //             ),
  //           ],
  //           verticalHeight4,
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: [
  //               headerText("လျော်ကြေး", fontSize: 13, fontFamily: "Pyidaungsu"),
  //               headerText(
  //                 yawkyay().toCurrencyFormat(needPlusSign: true),
  //                 fontSize: 14,
  //                 textColor: currencyGreen,
  //               ).withDia(),
  //             ],
  //           ),
  //           verticalHeight4,
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: [
  //               headerText("သင့်ငွေ", fontSize: 13, fontFamily: "Pyidaungsu"),
  //               headerText(
  //                 "-${(data.totalBetAmount! - yawkyay()).toCurrencyFormat()}",
  //                 fontSize: 14,
  //                 textColor: currencyRed,
  //               ).withDia(),
  //             ],
  //           ),
  //           if (data.note?.isNotEmpty == true) ...[
  //             verticalHeight4,
  //             Row(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 headerText(
  //                   "မှတ်ချက်",
  //                   fontSize: 13,
  //                   fontFamily: "Pyidaungsu",
  //                 ),
  //                 Flexible(
  //                   child: normalText(
  //                     "Et ullamco elit ipsum consectetur voluptate commodo voluptate sint sint duis dolor anim do.",
  //                     // data.note,
  //                     fontSize: 13,
  //                     textAlign: TextAlign.end,
  //                     height: 1,
  //                     wordSpacing: 1,
  //                     letterSpacing: 1,
  //                     maxLine: 4,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ],
  //         ],
  //       ),
  //     ),
  //   ),
  // );
}
