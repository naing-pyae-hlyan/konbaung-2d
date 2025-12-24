import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/data/models/noti_resp.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_cubit.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_state.dart';

class NotiScreen extends StatefulWidget {
  const NotiScreen({super.key});

  @override
  State<NotiScreen> createState() => _NotiScreenState();
}

class _NotiScreenState extends State<NotiScreen> {
  late InfoCubit infoCubit;

  @override
  void initState() {
    super.initState();
    infoCubit = context.read<InfoCubit>();
    doAfterBuild(() {
      infoCubit.fetchNoti();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: MyAppBar(
        title: "Notifications",
        centerTitle: false,
        automaticallyImplyLeading: true,
      ),
      body: BlocBuilder<InfoCubit, InfoState>(
        buildWhen: (previous, current) => current is InfoNotiState,
        builder: (_, state) {
          if (state is InfoNotiLoading) {
            return MyLinearProgressBar();
          }
          final List<NotiData> notiList = state.notiList ?? [];
          if (notiList.isEmpty) {
            return Center(child: normalText("အချက်အလက်များမရှိသေးပါ။"));
          }
          return RawScrollbar(
            thickness: 4,
            thumbVisibility: true,
            thumbColor: primaryColor,
            radius: Radius.circular(16),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: notiList.length + 1,
              separatorBuilder: (_, _) => const MyDivider(),
              itemBuilder: (_, index) {
                if (notiList.length == index) return emptyUI;
                return _buildNotiItem(notiList[index]);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotiItem(NotiData data) => Container(
    padding: const EdgeInsets.all(8.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        headerText(data.title, maxLine: 4),
        verticalHeight4,
        normalText(data.body, maxLine: 100),

        if (data.createdAt != null) ...[
          verticalHeight4,
          Align(
            alignment: Alignment.centerRight,
            child: normalText(
              data.createdAt.ddMMMyyyyHHmm,
              textAlign: TextAlign.end,
              fontSize: 12,
              textColor: descriptionColor,
            ),
          ),
        ],
      ],
    ),
  );
}
