import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/game_log_2d_details_screen.dart';

class GameLogItem2D extends StatefulWidget {
  final GameData gameData;
  final int za2D;
  final bool isLast;
  const GameLogItem2D({
    super.key,
    required this.gameData,
    required this.za2D,
    this.isLast = false,
  });

  @override
  State<GameLogItem2D> createState() => _GameLogItem2DState();
}

class _GameLogItem2DState extends State<GameLogItem2D> {
  double _width = 0;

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
            label1: "အချိန်",
            label2: "ထိုးကြေး",
            label3: "ဂဏန်းများ",
            label4: "ပေါက်သီး",
          ),
          verticalHeight4,
          ...widget.gameData.eveningList.map((data) {
            return _buildLog(data: data);
          }),
          ...widget.gameData.morningList.map((data) {
            return _buildLog(data: data);
          }),
          verticalHeight8,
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

  Widget _buildLog({required GameLogDataModel data}) {
    final date = data.date.formatHHmmAAA;
    final isWin = data.p == 1;

    return Clickable(
      onTap: () {
        context.push(GameLog2DDetailsScreen(data: data, za: widget.za2D));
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
                data.totalAmount.toCurrencyFormat(),
                textAlign: TextAlign.end,
                fontWeight: isWin ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            SizedBox(
              width: _width * 0.25,
              child: normalText(
                "${data.logs.length} ကွက်",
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
                      text: isWin ? "P" : "-",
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

class BuildLogDateHeader extends StatelessWidget {
  final String date;
  final IconData? icon;
  const BuildLogDateHeader({super.key, required this.date, this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        horizontalWidth8,
        Icon(icon ?? Bootstrap.calendar2, size: 20, color: primaryColor),
        horizontalWidth8,
        Flexible(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: normalText(
              date,
              fontSize: 15,
              wordSpacing: 0.5,
              fontWeight: FontWeight.bold,
              // textColor: primaryColor,
            ),
          ),
        ),
      ],
    );
  }
}

class BetLogTitle extends StatelessWidget {
  final String label1;
  final String label2;
  final String label3;
  final String label4;
  const BetLogTitle({
    super.key,
    required this.label1,
    required this.label2,
    required this.label3,
    required this.label4,
  });

  @override
  Widget build(BuildContext context) {
    final width = context.width;
    return Container(
      color: blueBackgroundColor,
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          headerText(label1, fontSize: 13, fontFamily: "Pyidaungsu"),
          Expanded(
            flex: 2,
            child: headerText(
              label2,
              fontSize: 13,
              fontFamily: "Pyidaungsu",
              textAlign: TextAlign.end,
            ),
          ),

          SizedBox(
            width: width * 0.25,
            child: headerText(
              label3,
              fontSize: 13,
              fontFamily: "Pyidaungsu",
              textAlign: TextAlign.end,
            ),
          ),
          SizedBox(
            width: width * 0.25,
            child: headerText(
              label4,
              fontSize: 13,
              fontFamily: "Pyidaungsu",
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class BuildTotalLogItem extends StatelessWidget {
  final GameData gameData;
  final int za;
  final double width;
  final bool is3D;
  const BuildTotalLogItem({
    super.key,
    required this.gameData,
    required this.za,
    required this.width,
    this.is3D = false,
  });

  @override
  Widget build(BuildContext context) {
    final totalAmount = sumInt(gameData.eBetAmount, gameData.mBetAmount);
    int yawkyay = sumInt(gameData.mWin, gameData.eWin) * za;
    if (is3D) {
      final yawkyayR = parseInt(gameData.mWinR) * 10; // 10ဆ (တွတ်)
      yawkyay = yawkyay + yawkyayR;
    }
    final charge = sumInt(gameData.eCharge, gameData.mCharge);
    final balance = yawkyay - charge;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: successBackgroundColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(defaultRadius),
          bottomRight: Radius.circular(defaultRadius),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CommonHeaderCell(
                text: "ထိုးကြေး",
                width: width * 0.25,
                alignment: Alignment.centerLeft,
              ),
              CommonHeaderCell(
                text: "လျော်ကြေး",
                width: width * 0.25,
                alignment: Alignment.centerLeft,
              ),
              CommonHeaderCell(
                text: "သင့်ငွေ",
                width: width * 0.25,
                alignment: Alignment.centerRight,
              ),
              CommonHeaderCell(
                text: "အမြတ်",
                width: width * 0.25,
                alignment: Alignment.centerRight,
              ),
            ],
          ),
          verticalHeight4,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CommonHeaderCell(
                text: totalAmount.toCurrencyFormat(),
                width: width * 0.25,
                alignment: Alignment.centerLeft,
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.start,
                fontSize: 15,
              ),
              CommonHeaderCell(
                text: yawkyay > 0 ? "+${yawkyay.toCurrencyFormat()}" : "0",
                width: width * 0.25,
                alignment: Alignment.centerLeft,
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.start,
                textColor: currencyGreen,
                fontSize: 15,
              ),
              CommonHeaderCell(
                text: balance.toCurrencyFormat(needPlusSign: true),
                width: width * 0.25,
                alignment: Alignment.centerRight,
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.end,
                textColor: balance >= 0 ? currencyGreen : currencyRed,
                fontSize: 15,
              ),
              CommonHeaderCell(
                text: balance > 0 ? balance.toCurrencyFormat() : "0",
                width: width * 0.25,
                alignment: Alignment.centerRight,
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.end,
                fontSize: 15,
                textColor: currencyGreen,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
