import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/game_log_resp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/game_log_2d_3d_weekly_details_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/game_log_2d_details_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_history_amounts.dart';
import 'package:shwebo2d_v2/features/gaming/utils/bet_history_totals.dart';
import 'package:shwebo2d_v2/features/widgets/history_action_card.dart';

enum BetHistoryKind {
  daily2D('2D ထိုးစာရင်းများ'),
  weekly2D('အပတ်စဉ် စာရင်းများ'),
  threeD('3D ထိုးစာရင်းများ');

  const BetHistoryKind(this.title);

  final String title;

  bool get is3D => this == threeD;
  bool get isWeekly => this == weekly2D;
}

class BetHistoryList extends StatefulWidget {
  const BetHistoryList({super.key, required this.kind});

  final BetHistoryKind kind;

  @override
  State<BetHistoryList> createState() => _BetHistoryListState();
}

class _BetHistoryListState extends State<BetHistoryList> {
  Future<dynamic>? _request;
  ErrorResp? _reportedAuthError;

  @override
  void initState() {
    super.initState();
    _request = _fetchLogs();
  }

  Future<dynamic>? _fetchLogs() {
    if (!context.read<AuthCubit>().alreadyLogin) return null;
    return context.read<GameCubit>().placeGameLog(
      is2D: !widget.kind.is3D,
      isWeekly: widget.kind.is3D ? null : widget.kind.isWeekly,
    );
  }

  void _refresh() {
    setState(() {
      _reportedAuthError = null;
      _request = _fetchLogs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.mainTab,
      child: Scaffold(
        appBar: appPageBar(context, title: widget.kind.title),
        body: SafeArea(
          top: false,
          child: BlocListener<AuthCubit, AuthState>(
            listenWhen: (_, state) =>
                state is ProfileDataState || state is LoginSuccess,
            listener: (_, _) => _refresh(),
            child: _request == null
                ? emptyUI
                : FutureBuilder<dynamic>(
                    future: _request,
                    builder: _buildResults,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context, AsyncSnapshot<dynamic> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Padding(
        padding: appPagePadding,
        child: Align(
          alignment: Alignment.topCenter,
          child: LinearProgressIndicator(),
        ),
      );
    }

    final result = snapshot.data;
    final groups = result is GameLogResp ? result.data ?? [] : <GameData>[];
    if (groups.isEmpty) {
      final error = result is ErrorResp ? result : null;
      if (error != null && error.code == 401 && _reportedAuthError != error) {
        _reportedAuthError = error;
        MyAlertDialog.showErrorDialog(context, err: error);
      }
      final failed = snapshot.hasError || (error != null && error.code != 404);
      final scheme = Theme.of(context).colorScheme;
      return ListView(
        padding: appPagePadding,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  headerText(
                    error?.message ??
                        (failed
                            ? 'ထိုးစာရင်း ရယူ၍မရပါ။'
                            : 'ထိုးစာရင်း မရှိသေးပါ။'),
                    fontSize: AppFontSize.heading,
                    textColor: scheme.onSurface,
                    fontFamily: null,
                    maxLine: null,
                    textScaler: null,
                  ),
                  if (failed && error?.code != 401)
                    OutlinedButton.icon(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh_rounded),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      label: headerText(
                        'ထပ်မံ စမ်းသပ်မည်',
                        fontSize: AppFontSize.label,
                        textColor: scheme.primary,
                        fontFamily: null,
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

    final auth = context.read<AuthCubit>();
    return ListView.separated(
      padding: appPagePadding,
      itemCount: groups.length,
      separatorBuilder: (_, _) => verticalHeight24,
      itemBuilder: (_, index) => _BetHistoryGroup(
        group: groups[index],
        kind: widget.kind,
        multiplier: widget.kind.is3D ? auth.za3D : auth.za2D,
      ),
    );
  }
}

class _BetHistoryGroup extends StatelessWidget {
  const _BetHistoryGroup({
    required this.group,
    required this.kind,
    required this.multiplier,
  });

  final GameData group;
  final BetHistoryKind kind;
  final int multiplier;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reverseMultiplier = kind == BetHistoryKind.daily2D ? multiplier : 10;
    final totals = BetHistoryTotals.forGroup(
      group,
      multiplier: multiplier,
      reverseMultiplier: reverseMultiplier,
      is3D: kind.is3D,
    );
    final date = kind.isWeekly
        ? group.date
        : (group.date.parseToDate?.ddMMMyyyyEE ?? group.date);
    final byDate = kind == BetHistoryKind.daily2D
        ? null
        : group.groupBetsByDate();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (date?.isNotEmpty == true)
          headerText(
            date,
            fontSize: AppFontSize.heading,
            textColor: scheme.onSurface,
            fontFamily: null,
            maxLine: null,
            textScaler: null,
          ),
        if (byDate == null) ...[
          for (final log in group.eveningList)
            _dailyEntry(context, log, morning: false),
          for (final log in group.morningList)
            _dailyEntry(context, log, morning: true),
        ] else ...[
          for (final morning in [true, if (kind.isWeekly) false])
            ..._sessionEntries(context, byDate, morning: morning),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                headerText(
                  'စာရင်းချုပ်',
                  fontSize: AppFontSize.heading,
                  textColor: scheme.onSurface,
                  fontFamily: null,
                  maxLine: null,
                  textScaler: null,
                ),
                BetHistoryAmounts(totals: totals),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _sessionEntries(
    BuildContext context,
    Map<String, Map<String, List<GameLogDataModel>>> byDate, {
    required bool morning,
  }) {
    final session = morning ? 'morning' : 'evening';
    final entries = [
      for (final entry in byDate.entries)
        if (entry.value[session] case final logs? when logs.isNotEmpty)
          _groupedEntry(
            context,
            entry.key.parseToDate.ddMMMyyyy,
            logs,
            morning: morning,
          ),
    ];
    return [
      if (kind.isWeekly && entries.isNotEmpty)
        _weeklySessionHeader(context, morning: morning),
      ...entries,
    ];
  }

  Widget _weeklySessionHeader(BuildContext context, {required bool morning}) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = morning ? scheme.primary : onInfoSurfaceColor;
    return Semantics(
      header: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: morning ? primaryTonalColor : infoSurfaceColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: defaultPadding,
            vertical: 8,
          ),
          child: Row(
            spacing: 8,
            children: [
              Icon(_sessionIcon(morning), size: 20, color: foreground),
              Expanded(
                child: headerText(
                  morning ? 'မနက်ပိုင်း' : 'ညနေပိုင်း',
                  fontSize: AppFontSize.heading,
                  textColor: foreground,
                  fontFamily: null,
                  maxLine: null,
                  textScaler: null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _sessionIcon(bool morning) =>
      morning ? Icons.wb_sunny_outlined : Icons.nights_stay_outlined;

  Widget _dailyEntry(
    BuildContext context,
    GameLogDataModel log, {
    required bool morning,
  }) => _entry(
    context,
    label: log.date?.formatHHmmAAA ?? (morning ? 'မနက်ပိုင်း' : 'ညနေပိုင်း'),
    logs: [log],
    morning: morning,
    onTap: () =>
        context.push(GameLog2DDetailsScreen(data: log, za: multiplier)),
  );

  Widget _groupedEntry(
    BuildContext context,
    String date,
    List<GameLogDataModel> logs, {
    required bool morning,
  }) => _entry(
    context,
    label: date,
    logs: logs,
    morning: morning,
    onTap: () => context.push(
      GameLog2DWeeklyAnd3DDetailsScreen(
        title: kind.is3D ? '3D ထိုးစာရင်း အသေးစိတ်' : 'အပတ်စဉ် အသေးစိတ်',
        logs: logs,
        za: multiplier,
        date: date,
        is3D: kind.is3D,
      ),
    ),
  );

  Widget _entry(
    BuildContext context, {
    required String label,
    required List<GameLogDataModel> logs,
    required bool morning,
    required VoidCallback onTap,
  }) {
    final count = logs.fold(0, (total, log) => total + log.logs.length);
    final charge = logs.fold(0, (total, log) {
      final amounts = BetHistoryTotals.forLog(
        log,
        multiplier: multiplier,
        reverseMultiplier: kind == BetHistoryKind.daily2D ? multiplier : 10,
      );
      return total + amounts.charge;
    });
    final status = logs.any((log) => log.p == 1)
        ? 'ပေါက် (P)'
        : logs.any((log) => log.r == 1)
        ? 'တွတ် (R)'
        : null;
    final details = [
      if (kind == BetHistoryKind.daily2D) morning ? 'မနက်ပိုင်း' : 'ညနေပိုင်း',
      'ကျသင့်ငွေ ${charge.toCurrencyFormat()} ကျပ်',
      '$count ကွက်',
      ?status,
    ];
    return HistoryActionCard(
      title: label,
      subtitle: details.join(' · '),
      leading: Icon(
        kind.is3D ? Icons.event_note_outlined : _sessionIcon(morning),
        color: kind.isWeekly && !morning
            ? onInfoSurfaceColor
            : Theme.of(context).colorScheme.primary,
      ),
      leadingBackgroundColor: kind.isWeekly && !morning
          ? infoSurfaceColor
          : primaryTonalColor,
      onTap: onTap,
    );
  }
}
