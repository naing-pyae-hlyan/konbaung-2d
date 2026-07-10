import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/2d_game_log_item.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/2d_game_weekly_log_item.dart';

class GameLogScreen2D extends StatefulWidget {
  final bool isWeekly;
  const GameLogScreen2D({super.key, this.isWeekly = false});

  @override
  State<GameLogScreen2D> createState() => _GameLogScreen2DState();
}

class _GameLogScreen2DState extends State<GameLogScreen2D> {
  late AuthCubit authCubit;
  int za2D = defaultZa2D;

  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
    za2D = authCubit.za2D;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(
        title: widget.isWeekly ? "အပါတ်စဥ် စာရင်းများ" : "2D ထိုးစာရင်းများ",
        centerTitle: false,
        automaticallyImplyLeading: true,
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        buildWhen: (previous, current) => current is ProfileDataState,
        builder: (_, auth) {
          // Non-Login User
          if (authCubit.alreadyLogin == false) return emptyUI;

          return FutureBuilder(
            future: context.read<GameCubit>().placeGameLog(
              is2D: true,
              isWeekly: widget.isWeekly,
            ),
            builder: (_, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return MyLinearProgressBar();
              }
              if (snapshot.data is GameLogResp) {
                final List<GameData> data =
                    (snapshot.data as GameLogResp).data ?? [];
                if (widget.isWeekly) {
                  return ListView.separated(
                    itemCount: data.length,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    separatorBuilder: (_, i) => verticalHeight16,
                    itemBuilder: (_, index) {
                      return GameWeeklyLogItem2D(
                        gameData: data[index],
                        za2D: za2D,
                        isLast: index == data.length - 1,
                      );
                    },
                  );
                }
                return ListView.separated(
                  itemCount: data.length,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  separatorBuilder: (_, i) => verticalHeight16,
                  itemBuilder: (_, index) => GameLogItem2D(
                    gameData: data[index],
                    za2D: za2D,
                    isLast: index == data.length - 1,
                  ),
                );
              }
              if (snapshot.data is ErrorResp) {
                ErrorResp err = snapshot.data;
                if (err.code == 401) {
                  MyAlertDialog.showErrorDialog(context, err: err);
                  return emptyUI;
                }
                if (err.code == 404) {
                  return Center(
                    child: normalText(
                      err.message ?? "အချက်အလက်များမရှိသေးပါ။",
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                return Center(
                  child: normalText(err.message, textAlign: TextAlign.center),
                );
              }
              return emptyUI;
            },
          );
        },
      ),
    );
  }
}
