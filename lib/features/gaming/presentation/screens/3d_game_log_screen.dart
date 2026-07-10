import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/presentation/widgets/account_info.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/3d_game_log_item.dart';

class GameLogScreen3D extends StatefulWidget {
  const GameLogScreen3D({super.key});

  @override
  State<GameLogScreen3D> createState() => _GameLogScreen3DState();
}

class _GameLogScreen3DState extends State<GameLogScreen3D> {
  late AuthCubit authCubit;
  int za3D = defaultZa3D;
  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
    za3D = authCubit.za3D;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(
        title: "3D ထိုးစာရင်းများ",
        centerTitle: false,
        automaticallyImplyLeading: true,
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (_, auth) {
          // Non-Login User
          if (authCubit.alreadyLogin == false) return emptyUI;

          return FutureBuilder(
            future: context.read<GameCubit>().placeGameLog(is2D: false),
            builder: (_, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return MyLinearProgressBar();
              }
              if (snapshot.data is GameLogResp) {
                final List<GameData> data =
                    (snapshot.data as GameLogResp).data ?? [];

                return ListView.separated(
                  itemCount: data.length,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  separatorBuilder: (_, i) => verticalHeight16,
                  itemBuilder: (_, index) => GameLogItem3D(
                    gameData: data[index],
                    za3D: za3D,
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
