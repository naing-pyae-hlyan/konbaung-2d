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
        title: "အသိပေးချက်များ",
        centerTitle: false,
        automaticallyImplyLeading: true,
      ),
      body: BlocBuilder<InfoCubit, InfoState>(
        buildWhen: (previous, current) => current is InfoNotiState,
        builder: (_, state) {
          if (state is InfoNotiLoading) {
            return MyLinearProgressBar();
          }
          final List<NotiData> notiList = [];

          if (state is InfoNotiLoaded) {
            notiList.addAll(state.notiList ?? []);

            if (notiList.isEmpty) {
              return Center(child: normalText("အချက်အလက်များမရှိသေးပါ။"));
            }
            return RawScrollbar(
              thickness: 4,
              thumbVisibility: true,
              thumbColor: primaryColor,
              radius: Radius.circular(16),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: notiList.length,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemBuilder: (_, index) {
                  return Container(
                    margin: index == 0 ? const EdgeInsets.only(top: 8) : null,
                    child: _buildNotiItem(notiList[index], index),
                  );
                },
              ),
            );
          }

          return emptyUI;
        },
      ),
    );
  }

  Widget _buildNotiItem(NotiData data, int index) => Container(
    padding: const EdgeInsets.all(16),
    margin: const EdgeInsets.symmetric(vertical: 4),
    decoration: BoxDecoration(
      border: Border.all(color: blueBackgroundColor),
      color: Colors.white,
      borderRadius: BorderRadius.circular(defaultRadius),
    ),
    // color: index.isOdd ? blueBackgroundColor : scaffoldBackgroundColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        headerText(
          data.title,
          maxLine: 4,
          fontSize: 14,
          fontFamily: "Pyidaungsu",
        ),
        verticalHeight4,
        normalText(
          data.body,
          maxLine: 100,
          fontSize: 13,
          fontFamily: "Pyidaungsu",
        ),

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
