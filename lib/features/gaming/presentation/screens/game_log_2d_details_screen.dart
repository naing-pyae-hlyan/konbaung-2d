import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';

class GameLog2DDetailsScreen extends StatelessWidget {
  final GameLogDataModel data;
  final int za;
  const GameLog2DDetailsScreen({
    super.key,
    required this.data,
    required this.za,
  });

  String winText(int? p, int? r) {
    return (p == 1)
        ? 'P'
        : (r == 1)
        ? 'R'
        : '';
  }

  int get yawkyay {
    return data.logs.fold<int>(0, (previousValue, model) {
      if (model.p == 1) {
        return previousValue + ((model.amount ?? 0) * za);
      } else if (model.r == 1) {
        return previousValue + ((model.amount ?? 0) * za);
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
        title: "2D",
        automaticallyImplyLeading: true,
        centerTitle: false,
        actions: [normalText(data.date.ddMMMyyyyHHmm, textColor: Colors.white)],
      ),
      body: Column(
        children: [
          _buildHeader(width),
          verticalHeight4,
          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: data.logs.length,
              itemBuilder: (_, index) {
                final log = data.logs[index];
                final isWin = log.p == 1 || log.r == 1;
                return Container(
                  color: isWin
                      ? successColor
                      : (index.isOdd ? hintColor : scaffoldBackgroundColor),
                  padding: const EdgeInsets.symmetric(
                    vertical: 4.0,
                    horizontal: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: normalText(
                          log.number,
                          fontSize: 13,
                          textAlign: TextAlign.start,
                          fontWeight: isWin
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      Expanded(
                        child: normalText(
                          log.amount.toCurrencyFormat(),
                          fontSize: 13,
                          textAlign: TextAlign.end,
                          fontWeight: isWin
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      SizedBox(
                        width: width * 0.25,
                        child: normalText(
                          winText(log.p, log.r),
                          fontSize: 13,
                          textAlign: TextAlign.end,
                          fontWeight: isWin
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          _buildTotal(),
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

  Widget _buildTotal() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: MyCard(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                headerText(
                  "စုစုပေါင်းထိုးကြေး",
                  fontSize: 13,
                  fontFamily: "Pyidaungsu",
                ),
                headerText(
                  data.totalBetAmount.toCurrencyFormat(),
                  fontSize: 14,
                ).withDia(),
              ],
            ),
            if ((data.commession ?? 0) > 0) ...[
              verticalHeight4,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  headerText(
                    "ကော်မရှင်",
                    fontSize: 13,
                    fontFamily: "Pyidaungsu",
                  ),
                  headerText(
                    data.commession.toCurrencyFormat(),
                    fontSize: 14,
                  ).withDia(),
                ],
              ),
            ],
            verticalHeight4,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                headerText("လျော်ကြေး", fontSize: 13, fontFamily: "Pyidaungsu"),
                headerText(
                  yawkyay.toCurrencyFormat(needPlusSign: true),
                  fontSize: 14,
                  textColor: currencyGreen,
                ).withDia(),
              ],
            ),
            verticalHeight4,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                headerText("သင့်ငွေ", fontSize: 13, fontFamily: "Pyidaungsu"),
                headerText(
                  (yawkyay - data.totalBetAmount!).toCurrencyFormat(
                    needPlusSign: true,
                  ),
                  fontSize: 14,
                  textColor: (yawkyay - data.totalBetAmount!) >= 0
                      ? currencyGreen
                      : currencyRed,
                ).withDia(),
              ],
            ),
            if (data.note?.isNotEmpty == true) ...[
              verticalHeight4,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  headerText(
                    "မှတ်ချက်",
                    fontSize: 13,
                    fontFamily: "Pyidaungsu",
                  ),
                  horizontalWidth16,
                  Flexible(
                    child: normalText(
                      data.note,
                      fontSize: 12,
                      textAlign: TextAlign.end,
                      height: 1,
                      wordSpacing: 1,
                      letterSpacing: 1,
                      maxLine: 4,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
