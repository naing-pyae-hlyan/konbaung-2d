import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_header.dart';

class BetScreen2D extends StatefulWidget {
  const BetScreen2D({super.key});

  @override
  State<BetScreen2D> createState() => _BetScreen2DState();
}

class _BetScreen2DState extends State<BetScreen2D> {
  late BetUICubit _betUICubit;
  double screenWidth = 0;
  final _noteTxtCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _betUICubit = context.read<BetUICubit>();
  }

  @override
  Widget build(BuildContext context) {
    screenWidth = context.width;
    return Scaffold(
      appBar: MyBalanceAppBar(),
      body: Column(
        children: [
          // 1. Header
          BetHeader(screenWidth: screenWidth, addActionButtons: false),
          // 2. BetListView
          BlocBuilder<BetUICubit, BetUIState>(
            builder: (context, state) {
              final List<BetModelGroup> groups = _betUICubit.betList;
              return Flexible(
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        itemCount: 3,
                        separatorBuilder: (_, _) => emptyUI,
                        itemBuilder: (context, index) {
                          return emptyUI;
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
