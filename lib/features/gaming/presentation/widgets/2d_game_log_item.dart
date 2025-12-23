import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';

class GameLogItem2D extends StatefulWidget {
  final GameData gameData;
  final bool isWeekly;
  final int cor2D;
  final int za2D;
  const GameLogItem2D({
    super.key,
    required this.gameData,
    required this.isWeekly,
    required this.cor2D,
    required this.za2D,
  });

  @override
  State<GameLogItem2D> createState() => _GameLogItem2DState();
}

class _GameLogItem2DState extends State<GameLogItem2D> {
  double _width = 0;

  @override
  Widget build(BuildContext context) {
    _width = context.width;
    late String date;
    if (widget.isWeekly) {
      List<String> dateList = widget.gameData.date!.split('to');
      date =
          '${DateTime.parse(dateList[0].replaceAll(' ', '')).ddMMMyyyyEE} to ${DateTime.parse(dateList[1].replaceAll(' ', '')).ddMMMyyyyEE}';
    } else {
      date = DateTime.parse(widget.gameData.date!).ddMMMyyyyEE;
    }

    return Card(
      margin: EdgeInsets.zero,
      elevation: 4,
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
          Row(
            children: [
              horizontalWidth8,
              Icon(Bootstrap.calendar2, size: 20, color: darkBlue),
              horizontalWidth8,
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: normalText(
                  date,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  textColor: darkBlue,
                ),
              ),
            ],
          ),
          const MyDivider(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBetLogContainer(
                title: "မနက် (Morning)",
                isLeft: true,
                logs: widget.gameData.morningList,
              ),
              _buildBetLogContainer(
                title: "ညနေ (Evening)",
                isLeft: false,
                logs: widget.gameData.eveningList,
              ),
            ],
          ),
          verticalHeight16,
          _buildTotalBetLogItem(),
        ],
      ),
    );
  }

  Widget _buildBetLogContainer({
    required String title,
    required bool isLeft,
    required List<GameLogDataModel> logs,
  }) => Expanded(
    child: Container(
      width: _width * 0.5,
      margin: EdgeInsets.only(left: isLeft ? 0 : 4, right: isLeft ? 4 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          headerText(title),
          verticalHeight4,
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: hintColor, // Header background color
              border: Border(bottom: BorderSide(color: hintColor, width: 0.5)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                normalText("အချိန်"),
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
          ...logs.map((GameLogDataModel data) => _buildBetLogItem(data)),
        ],
      ),
    ),
  );

  Widget _buildBetLogItem(GameLogDataModel data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          normalText("(${data.date.formatHHmm})", textColor: descriptionColor),
          horizontalWidth16,
          Expanded(
            child: Column(
              children: data.logs.map((GameBetModel model) {
                final isWin = data.p == 1;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: normalText(
                        model.number,
                        fontWeight: isWin ? FontWeight.bold : FontWeight.w500,
                        textColor: isWin ? currencyGreen : null,
                      ),
                    ),
                    horizontalWidth8,
                    normalText(
                      model.amount.toCurrencyFormat(),
                      fontWeight: isWin ? FontWeight.bold : FontWeight.w500,
                      textColor: isWin ? currencyGreen : null,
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

  Widget _buildTotalBetLogItem() {
    final totalAmount = sumInt(
      widget.gameData.eBetAmount,
      widget.gameData.mBetAmount,
    );
    final yawkyay =
        sumInt(widget.gameData.eWin, widget.gameData.mWin) * widget.za2D;
    final charge = sumInt(widget.gameData.eCharge, widget.gameData.mCharge);
    final balance = yawkyay - charge;
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: hintColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(defaultRadius),
          bottomRight: Radius.circular(defaultRadius),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CommonHeaderCell(
                text: "ထိုးကြေး",
                width: _width * 0.25,
                alignment: Alignment.centerLeft,
              ),
              CommonHeaderCell(
                text: "လျော်ကြေး",
                width: _width * 0.25,
                alignment: Alignment.centerLeft,
              ),
              CommonHeaderCell(
                text: "သင့်ငွေ",
                width: _width * 0.25,
                alignment: Alignment.centerRight,
              ),
              CommonHeaderCell(
                text: "အမြတ်",
                width: _width * 0.25,
                alignment: Alignment.centerRight,
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CommonHeaderCell(
                text: totalAmount.toCurrencyFormat(),
                width: _width * 0.25,
                alignment: Alignment.centerLeft,
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.start,
                fontSize: 16,
              ),
              CommonHeaderCell(
                text: yawkyay > 0 ? "+${yawkyay.toCurrencyFormat()}" : "0",
                width: _width * 0.25,
                alignment: Alignment.centerLeft,
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.start,
                textColor: currencyGreen,
                fontSize: 16,
              ),
              CommonHeaderCell(
                text: "-${charge.toCurrencyFormat()}",
                width: _width * 0.25,
                alignment: Alignment.centerRight,
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.end,
                textColor: currencyRed,
                fontSize: 16,
              ),
              CommonHeaderCell(
                text: balance > 0 ? balance.toCurrencyFormat() : "0",
                width: _width * 0.25,
                alignment: Alignment.centerRight,
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.end,
                fontSize: 16,
                textColor: currencyGreen,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
