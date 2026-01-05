import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';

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
          const MyDivider(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BuildBetLogContainer(
                title: "မနက် (Morning)",
                isLeft: true,
                logs: widget.gameData.morningList,
                width: _width,
              ),
              BuildBetLogContainer(
                title: "ညနေ (Evening)",
                isLeft: false,
                logs: widget.gameData.eveningList,
                width: _width,
              ),
            ],
          ),
          verticalHeight16,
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

class BuildLogDateHeader extends StatelessWidget {
  final String date;
  const BuildLogDateHeader({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        horizontalWidth8,
        Icon(Bootstrap.calendar2, size: 20, color: primaryColor),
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

class BuildTotalLogItem extends StatelessWidget {
  final String date;
  final GameData gameData;
  final int za;
  final double width;
  final bool is3D;
  const BuildTotalLogItem({
    super.key,
    required this.date,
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
          normalText(date, fontSize: 10, textColor: Colors.grey),
          verticalHeight4,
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
                text: "-${charge.toCurrencyFormat()}",
                width: width * 0.25,
                alignment: Alignment.centerRight,
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.end,
                textColor: currencyRed,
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

class BuildBetLogContainer extends StatelessWidget {
  final List<GameLogDataModel> logs;
  final double width;
  final String title;
  final bool isLeft;
  final bool is3D;
  const BuildBetLogContainer({
    super.key,
    required this.logs,
    required this.width,
    required this.title,
    this.isLeft = false,
    this.is3D = false,
  });

  @override
  Widget build(BuildContext context) {
    final widget = Container(
      width: is3D ? width : width * 0.5,
      margin:
          //  is3D
          //     ? null
          EdgeInsets.only(left: isLeft ? 2 : 1, right: isLeft ? 1 : 2),
      child: Column(
        crossAxisAlignment: is3D
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(left: is3D ? 4 : 0),
            child: headerText(title, fontSize: 14),
          ),
          verticalHeight4,
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: blueBackgroundColor),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                normalText("အချိန်"),
                if (is3D) ...[
                  horizontalWidth32,
                  Expanded(child: normalText("ဂဏန်း")),
                ] else
                  normalText("ဂဏန်း"),
                normalText("ပမာဏ"),
              ],
            ),
          ),
          if (logs.isEmpty) ...[
            verticalHeight8,
            normalText(
              "No Data",
              fontSize: 13,
              textAlign: TextAlign.center,
              textColor: descriptionColor,
            ),
          ] else
            verticalHeight8,
          ...logs.map((data) => BuildBetLogItem(data: data)),
        ],
      ),
    );

    if (is3D) {
      return widget;
    } else {
      return Expanded(child: widget);
    }
  }
}

class BuildBetLogItem extends StatelessWidget {
  final GameLogDataModel data;
  const BuildBetLogItem({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, right: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          normalText("(${data.date.formatHHmm})", textColor: descriptionColor),
          horizontalWidth16,
          Expanded(
            child: Column(
              children: data.logs.map((GameBetModel model) {
                final isWin = model.p == 1;
                final isWinR = model.r == 1;
                final winwin = isWin || isWinR;
                String number = model.number ?? "";
                if (isWin) {
                  number = "$number P";
                } else if (isWinR) {
                  number = "$number R";
                }
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: normalText(
                        number,
                        fontWeight: winwin ? FontWeight.bold : FontWeight.w500,
                        textColor: winwin ? currencyGreen : null,
                      ),
                    ),
                    horizontalWidth8,
                    normalText(
                      model.amount.toCurrencyFormat(),
                      fontWeight: winwin ? FontWeight.bold : FontWeight.w500,
                      textColor: winwin ? currencyGreen : null,
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
