import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/2d_game_log_item.dart';

class GameLogItem3D extends StatefulWidget {
  final GameData gameData;
  final int za3D;
  const GameLogItem3D({super.key, required this.gameData, required this.za3D});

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
          verticalHeight8,

          ..._grouped.entries.map((val) {
            String date = val.key.parseToDate.ddMMMEE;
            List<GameLogDataModel> bets = val.value['morning'] ?? [];
            return Column(
              children: [
                BuildBetLogContainer(
                  title: date,
                  logs: bets,
                  width: _width,
                  is3D: true,
                ),
                const MyDivider(),
              ],
            );
          }),

          verticalHeight16,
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
}
