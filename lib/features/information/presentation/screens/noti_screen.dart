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
  late final InfoCubit infoCubit;

  @override
  void initState() {
    super.initState();
    infoCubit = context.read<InfoCubit>();
    doAfterBuild(() {
      if (mounted) infoCubit.fetchNoti();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.mainTab,
      child: Scaffold(
        appBar: appPageBar(context, title: 'အသိပေးချက်များ'),
        body: SafeArea(
          top: false,
          child: BlocBuilder<InfoCubit, InfoState>(
            buildWhen: (_, state) => state is InfoNotiState,
            builder: _buildNotifications,
          ),
        ),
      ),
    );
  }

  Widget _buildNotifications(BuildContext context, InfoState state) {
    if (state is! InfoNotiState || state is InfoNotiLoading) {
      return const Padding(
        padding: appPagePadding,
        child: Align(
          alignment: Alignment.topCenter,
          child: LinearProgressIndicator(
            semanticsLabel: 'အသိပေးချက်များ ရယူနေပါသည်',
          ),
        ),
      );
    }

    final notifications = state is InfoNotiLoaded
        ? state.notiList ?? const <NotiData>[]
        : const <NotiData>[];
    if (notifications.isEmpty) {
      return _buildStatus(context, failed: state is InfoNotiFailed);
    }

    return ListView.separated(
      padding: appPagePadding,
      itemCount: notifications.length,
      separatorBuilder: (_, _) => verticalHeight12,
      itemBuilder: (_, index) => _NotificationCard(data: notifications[index]),
    );
  }

  Widget _buildStatus(BuildContext context, {required bool failed}) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: appPagePadding,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                headerText(
                  failed ? 'အသိပေးချက်များ ရယူ၍မရပါ။' : 'အသိပေးချက် မရှိသေးပါ။',
                  fontSize: AppFontSize.heading,
                  textColor: scheme.onSurface,
                  fontFamily: AppTheme.fontFamily,
                  maxLine: null,
                  textScaler: null,
                ),
                if (failed) ...[
                  verticalHeight12,
                  OutlinedButton.icon(
                    onPressed: infoCubit.fetchNoti,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.refresh_rounded),
                    label: headerText(
                      'ပြန်စမ်းမည်',
                      fontSize: AppFontSize.label,
                      textColor: scheme.primary,
                      fontFamily: AppTheme.fontFamily,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.data});

  final NotiData data;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final title = data.title?.trim();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: primaryTonalColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SizedBox.square(
                    dimension: 48,
                    child: Icon(
                      Icons.notifications_none_rounded,
                      color: scheme.primary,
                    ),
                  ),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: headerText(
                      title?.isNotEmpty == true ? title : 'အသိပေးချက်',
                      fontSize: AppFontSize.heading,
                      textColor: scheme.onSurface,
                      fontFamily: AppTheme.fontFamily,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ),
                ),
              ],
            ),
            if (data.body?.trim().isNotEmpty == true)
              normalText(
                data.body,
                fontSize: AppFontSize.body,
                textColor: scheme.onSurface,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            if (data.createdAt != null)
              normalText(
                data.createdAt.ddMMMyyyyHHmm,
                fontSize: AppFontSize.caption,
                textColor: scheme.onSurfaceVariant,
                textAlign: TextAlign.end,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
          ],
        ),
      ),
    );
  }
}
