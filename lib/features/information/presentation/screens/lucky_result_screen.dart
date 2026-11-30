import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/information/data/models/results_resp.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_cubit.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_state.dart';

class LuckyResultScreen extends StatefulWidget {
  const LuckyResultScreen.twoD({super.key}) : is2D = true;
  const LuckyResultScreen.threeD({super.key}) : is2D = false;

  final bool is2D;

  @override
  State<LuckyResultScreen> createState() => _LuckyResultScreenState();
}

class _LuckyResultScreenState extends State<LuckyResultScreen> {
  late final InfoCubit infoCubit;

  @override
  void initState() {
    super.initState();
    infoCubit = context.read<InfoCubit>();
    doAfterBuild(() {
      if (mounted) infoCubit.fetchResults();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.mainTab,
      child: Scaffold(
        appBar: appPageBar(
          context,
          title: widget.is2D ? '2D ပေါက်စဉ်' : '3D ပေါက်စဉ်',
        ),
        body: SafeArea(
          top: false,
          child: BlocConsumer<InfoCubit, InfoState>(
            buildWhen: (_, state) => state is InfoResultsState,
            listenWhen: (_, state) =>
                state is InfoResultsFail && state.err.code == 401,
            listener: (context, state) {
              if (state is InfoResultsFail) {
                MyAlertDialog.showErrorDialog(context, err: state.err);
              }
            },
            builder: _buildHistory,
          ),
        ),
      ),
    );
  }

  Widget _buildHistory(BuildContext context, InfoState state) {
    if (state is InfoResultsLoaded) {
      final data = state.resp.data;
      return widget.is2D
          ? _buildResults2D(context, data?.results2D ?? [])
          : _buildResults3D(context, data?.results3D ?? []);
    }
    if (state is InfoResultsFail) {
      if (state.err.code == 401) return emptyUI;
      final message = state.err.message?.trim();
      return _buildStatus(
        context,
        message: message?.isNotEmpty == true
            ? message!
            : 'ပေါက်စဉ်များ ရယူ၍မရပါ။',
        retry: true,
      );
    }
    return const Padding(
      padding: appPagePadding,
      child: Align(
        alignment: Alignment.topCenter,
        child: LinearProgressIndicator(
          semanticsLabel: 'ပေါက်စဉ်များ ရယူနေပါသည်',
        ),
      ),
    );
  }

  Widget _buildResults2D(BuildContext context, List<Result2D> results) {
    if (results.isEmpty) {
      return _buildStatus(context, message: '2D ပေါက်စဉ် မရှိသေးပါ။');
    }
    return ListView.separated(
      padding: appPagePadding,
      itemCount: results.length,
      separatorBuilder: (_, _) => verticalHeight12,
      itemBuilder: (context, index) {
        final result = results[index];
        return _ResultHistoryCard(
          date: result.date,
          child: LayoutBuilder(
            builder: (context, constraints) {
              const gap = 12.0;
              final minPanelWidth =
                  24 +
                  5 * MediaQuery.textScalerOf(context).scale(AppFontSize.label);
              final panels = [
                _ResultSession(morning: true, value: result.morning),
                _ResultSession(morning: false, value: result.evening),
              ];
              if (constraints.maxWidth < 2 * minPanelWidth + gap) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: panels,
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: [
                    for (final panel in panels) Expanded(child: panel),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildResults3D(BuildContext context, List<Result3D> results) {
    if (results.isEmpty) {
      return _buildStatus(context, message: '3D ပေါက်စဉ် မရှိသေးပါ။');
    }
    return ListView.separated(
      padding: appPagePadding,
      itemCount: results.length,
      separatorBuilder: (_, _) => verticalHeight12,
      itemBuilder: (_, index) {
        final result = results[index];
        return _ResultHistoryCard(
          date: result.date,
          child: _ResultNumber(
            value: result.number,
            placeholder: '---',
            fontSize: AppFontSize.resultNumber,
          ),
        );
      },
    );
  }

  Widget _buildStatus(
    BuildContext context, {
    required String message,
    bool retry = false,
  }) {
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
                  message,
                  fontSize: AppFontSize.heading,
                  textColor: scheme.onSurface,
                  fontFamily: AppTheme.fontFamily,
                  maxLine: null,
                  textScaler: null,
                ),
                if (retry) ...[
                  verticalHeight12,
                  OutlinedButton.icon(
                    onPressed: infoCubit.fetchResults,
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

class _ResultHistoryCard extends StatelessWidget {
  const _ResultHistoryCard({required this.date, required this.child});

  final DateTime? date;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (date != null) ...[
              Row(
                spacing: 8,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 20,
                    color: scheme.primary,
                  ),
                  Expanded(
                    child: headerText(
                      date.ddMMMyyyyE,
                      fontSize: AppFontSize.heading,
                      textColor: scheme.onSurface,
                      fontFamily: AppTheme.fontFamily,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ),
                ],
              ),
              verticalHeight12,
              Divider(height: 1, color: scheme.outlineVariant),
              verticalHeight12,
            ],
            child,
          ],
        ),
      ),
    );
  }
}

class _ResultSession extends StatelessWidget {
  const _ResultSession({required this.morning, required this.value});

  final bool morning;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = morning ? scheme.primary : onInfoSurfaceColor;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: morning ? primaryTonalColor : infoSurfaceColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 4,
              children: [
                Icon(
                  morning
                      ? Icons.wb_sunny_outlined
                      : Icons.nights_stay_outlined,
                  size: 18,
                  color: foreground,
                ),
                headerText(
                  morning ? 'မနက်ပိုင်း' : 'ညနေပိုင်း',
                  fontSize: AppFontSize.label,
                  textColor: foreground,
                  textAlign: TextAlign.center,
                  fontFamily: AppTheme.fontFamily,
                  maxLine: null,
                  textScaler: null,
                ),
              ],
            ),
            _ResultNumber(
              value: value,
              placeholder: '--',
              fontSize: AppFontSize.balanceAmount,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultNumber extends StatelessWidget {
  const _ResultNumber({
    required this.value,
    required this.placeholder,
    required this.fontSize,
  });

  final String? value;
  final String placeholder;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final number = value?.trim();
    return headerText(
      number?.isNotEmpty == true ? number : placeholder,
      textAlign: TextAlign.center,
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      textColor: Theme.of(context).colorScheme.primary,
      fontFamily: AppTheme.fontFamily,
      maxLine: null,
      textScaler: null,
    );
  }
}
