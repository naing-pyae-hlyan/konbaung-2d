import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_cubit.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_state.dart';
import 'package:shwebo2d_v2/features/ranking/widgets/ranking_view.dart';

class HomeRankingScreen extends StatefulWidget {
  const HomeRankingScreen({super.key});

  @override
  State<HomeRankingScreen> createState() => _HomeRankingScreenState();
}

class _HomeRankingScreenState extends State<HomeRankingScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final InfoCubit _infoCubit;

  @override
  void initState() {
    super.initState();
    _infoCubit = context.read<InfoCubit>();
    _tabController = TabController(length: 2, vsync: this);
    doAfterBuild(() {
      if (mounted) _infoCubit.fetchWinners();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.mainTab;
    final scheme = theme.colorScheme;
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: appPageBar(context, title: 'ကံထူးရှင်များ'),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Material(
                color: scheme.surfaceContainerLowest,
                child: TabBar(
                  controller: _tabController,
                  labelColor: scheme.primary,
                  unselectedLabelColor: scheme.onSurfaceVariant,
                  dividerColor: scheme.outlineVariant,
                  indicatorColor: scheme.primary,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.normal,
                  ),
                  labelPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.small,
                  ),
                  tabs: [
                    for (final label in [
                      '2D ကံထူးရှင်များ',
                      '3D ကံထူးရှင်များ',
                    ])
                      Builder(
                        builder: (context) {
                          final labelStyle = DefaultTextStyle.of(context).style;
                          return ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: kMinInteractiveDimension,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.small,
                              ),
                              child: Center(
                                heightFactor: 1,
                                child: normalText(
                                  label,
                                  fontSize: AppFontSize.label,
                                  fontFamily: AppTheme.fontFamily,
                                  fontWeight: labelStyle.fontWeight,
                                  textColor: labelStyle.color,
                                  textAlign: TextAlign.center,
                                  maxLine: null,
                                  textScaler: null,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
              Expanded(
                child: BlocConsumer<InfoCubit, InfoState>(
                  buildWhen: (_, state) => state is InfoWinnersState,
                  listenWhen: (_, state) =>
                      state is InfoWinnersFail && state.err.code == 401,
                  listener: (context, state) {
                    if (state is InfoWinnersFail) {
                      MyAlertDialog.showErrorDialog(context, err: state.err);
                    }
                  },
                  builder: _buildRankings,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRankings(BuildContext context, InfoState state) {
    if (state is InfoWinnersLoaded) {
      final data = state.resp.data;
      return TabBarView(
        controller: _tabController,
        children: [
          RankingView(
            key: const PageStorageKey('ranking-2d'),
            winners: data?.winner2D ?? [],
          ),
          RankingView(
            key: const PageStorageKey('ranking-3d'),
            winners: data?.winner3D ?? [],
          ),
        ],
      );
    }
    if (state is InfoWinnersFail) {
      if (state.err.code == 401) return emptyUI;
      final scheme = Theme.of(context).colorScheme;
      final message = state.err.message?.trim();
      return ListView(
        padding: appPagePadding,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.medium,
                children: [
                  headerText(
                    'ကံထူးရှင်စာရင်း ရယူ၍မရပါ။',
                    fontSize: AppFontSize.heading,
                    fontFamily: AppTheme.fontFamily,
                    textColor: scheme.onSurface,
                    maxLine: null,
                    textScaler: null,
                  ),
                  if (message?.isNotEmpty == true)
                    normalText(
                      message,
                      fontSize: AppFontSize.body,
                      fontFamily: AppTheme.fontFamily,
                      textColor: scheme.onSurfaceVariant,
                      maxLine: null,
                      textScaler: null,
                    ),
                  OutlinedButton.icon(
                    style: appActionButtonStyle,
                    onPressed: _infoCubit.fetchWinners,
                    icon: const Icon(Icons.refresh_rounded),
                    label: headerText(
                      'ပြန်စမ်းမည်',
                      fontSize: AppFontSize.label,
                      fontFamily: AppTheme.fontFamily,
                      textColor: scheme.primary,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return const Padding(
      padding: appPagePadding,
      child: Align(
        alignment: Alignment.topCenter,
        child: LinearProgressIndicator(
          semanticsLabel: 'ကံထူးရှင်စာရင်း ရယူနေပါသည်',
        ),
      ),
    );
  }
}
