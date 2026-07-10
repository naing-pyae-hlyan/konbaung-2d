import 'package:avatar_plus/avatar_plus.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/data/models/winners_resp.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_cubit.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_state.dart';
import 'package:shwebo2d_v2/features/information/presentation/widgets/switch2d3d.dart';

class LuckyWinnerScreen extends StatefulWidget {
  const LuckyWinnerScreen({super.key});

  @override
  State<LuckyWinnerScreen> createState() => _LuckyWinnerScreenState();
}

class _LuckyWinnerScreenState extends State<LuckyWinnerScreen> {
  late InfoCubit infoCubit;
  final switchIs2DListener = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();
    infoCubit = context.read<InfoCubit>();
    doAfterBuild(() {
      infoCubit.fetchWinners();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(
        title: appName,
        automaticallyImplyLeading: true,
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Switch2d3d(
                onSelectedTab: (bool is2D) {
                  switchIs2DListener.value = is2D;
                },
              ),
            ),
            verticalHeight16,
            BlocBuilder<InfoCubit, InfoState>(
              buildWhen: (previous, current) => current is InfoWinnersState,
              builder: (context, state) {
                if (state is InfoWinnersLoading) {
                  return MyLinearProgressBar();
                }
                if (state is InfoWinnersFail) {
                  if (state.err.code == 401) {
                    MyAlertDialog.showErrorDialog(context, err: state.err);
                    return emptyUI;
                  }
                  return Center(child: normalText(state.err.message));
                }

                if (state is InfoWinnersLoaded) {
                  final WinnersData? data = state.resp.data;
                  return ValueListenableBuilder(
                    valueListenable: switchIs2DListener,
                    builder: (_, bool is2D, _) {
                      return _buildWinners(
                        (is2D ? data?.winner2D : data?.winner3D) ?? [],
                      );
                    },
                  );
                }
                return emptyUI;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWinners(List<WinnerData> winners) {
    if (winners.isEmpty) {
      return Container(
        width: context.width - 16,
        alignment: Alignment.center,
        child: Center(
          child: normalText('အချက်လက်များရှာမတွေ့ပါ။', textColor: primaryColor),
        ),
      );
    }
    return Expanded(
      child: ListView.separated(
        itemCount: winners.length,
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(),
        separatorBuilder: (_, _) => verticalHeight12,
        itemBuilder: (_, index) => _buildWinnerTile(winners[index], index),
      ),
    );
  }

  Widget _buildWinnerTile(WinnerData winner, int index) {
    Color badgeColor = Colors.grey;
    String count = "${index + 1}";
    if (index == 0) {
      badgeColor = goldColor;
      count += "st";
    } else if (index == 1) {
      count += "nd";
      badgeColor = silverColor;
    } else if (index == 2) {
      count += "rd";
      badgeColor = bronzeColor;
    }
    return MyCard(
      margin: EdgeInsets.zero,
      child: ListTile(
        dense: true,
        leading: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            color: badgeColor,
          ),
          width: 36,
          height: 36,
          child: Center(
            child: normalText(
              count,
              textColor: index > 2 ? Colors.white : Colors.black,
            ),
          ),
        ),
        title: Row(
          children: [
            Icon(Bootstrap.telephone, size: 16, color: descriptionColor),
            horizontalWidth8,
            normalText(winner.phone),
          ],
        ),
        subtitle: Row(
          children: [
            Icon(Bootstrap.trophy, size: 16, color: descriptionColor),
            horizontalWidth8,
            normalText(
              winner.amount.toCurrencyFormat(),
              textColor: currencyGreen,
              fontWeight: FontWeight.bold,
            ).withDia(),
          ],
        ),
        trailing: Container(
          decoration: BoxDecoration(
            border: Border.all(width: 2, color: disableColor),
            borderRadius: BorderRadius.circular(36),
            color: blueBackgroundColor,
          ),
          child: AvatarPlus(
            winner.phone ?? "",
            trBackground: true,
            height: 36,
            width: 36,
          ),
        ),
      ),
    );
  }
}
