import 'dart:async';

import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_total_item.dart';
import 'package:shwebo2d_v2/features/main_layout/main_layout_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/screens/topup_screen.dart';

class BetGameScreen extends StatefulWidget {
  final bool is2D;
  final BetAgent? agent;
  const BetGameScreen({super.key, required this.is2D, this.agent});

  @override
  State<BetGameScreen> createState() => _BetGameScreenState();
}

class _BetGameScreenState extends State<BetGameScreen> {
  late BetUICubit _betUICubit;
  late AuthCubit _authCubit;
  late GameCubit _betCubit;
  final _noteTxtCtrl = TextEditingController();
  final ValueNotifier<bool> _showNoteField = ValueNotifier(false);
  StreamSubscription<GameState>? _betStreamSub;

  bool _submittingProxyBet = false;

  Future<void> _doBet(int totalAmount) async {
    final agent = widget.agent;
    if (agent != null &&
        (_submittingProxyBet ||
            !_authCubit.isAdmin ||
            !agent.canCover(totalAmount))) {
      return;
    }

    _submittingProxyBet = agent != null;
    try {
      if (widget.is2D) {
        final isMorning = MyDateUtils.isFrom00To12AM();
        await _betCubit.place2DBet(
          totalAmount: totalAmount,
          list2D: _betUICubit.allBets,
          note: _showNoteField.value ? _noteTxtCtrl.text : "",
          isMorning: isMorning,
          agentId: agent?.id,
        );
      } else {
        await _betCubit.place3DBet(
          totalAmount: totalAmount,
          list3D: _betUICubit.allBets,
          note: _showNoteField.value ? _noteTxtCtrl.text : "",
          agentId: agent?.id,
        );
      }
    } finally {
      _submittingProxyBet = false;
    }
  }

  void _betCubitListener(GameState state) {
    if (state is BetGameLoading) {
      Loading.show();
      return;
    }

    if (state is BetGameBetSuccess) {
      Loading.hide();
      _onBetGameIsSuccess(state);
      return;
    }

    if (state is BetGameFail) {
      Loading.hide();
      if (mounted) {
        MyAlertDialog.showErrorDialog(context, err: state.err);
      }
      return;
    }
  }

  void _onBetGameIsSuccess(BetGameBetSuccess success) {
    if (!mounted) return;
    String formatted = success.resp.unavailableNumbers ?? "";
    formatted = formatted
        .replaceAll("{", "")
        .replaceAll("}", "")
        .replaceAll('"', "")
        .replaceAll(":", "=")
        .replaceAll(",", ", ");
    MyAlertDialog.show(
      context,
      type: AlertType.success,
      title: "Success",
      description: success.resp.message ?? "",
      subDescription: formatted,
      onTapActionButton: () {
        if (!mounted) return;
        context.pushAndRemoveUntil(MainLayoutScreen(refreshProfile: true));
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _betUICubit = context.read<BetUICubit>();
    _authCubit = context.read<AuthCubit>();
    _betCubit = context.read<GameCubit>();
    doAfterBuild(() {
      if (mounted) {
        _betStreamSub = _betCubit.stream.listen(_betCubitListener);
      }
    });
  }

  @override
  void dispose() {
    _betStreamSub?.cancel();
    _noteTxtCtrl.dispose();
    _showNoteField.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>();
    final agent = widget.agent;
    final totalAmount = _betUICubit.totalAmount();
    final totalBets = _betUICubit.totalBets();
    final balance = parseInt(agent?.balance ?? auth.gem);
    final canProceed = agent == null
        ? auth.can0Bet || balance >= totalAmount
        : auth.isAdmin && agent.canCover(totalAmount);
    final game = widget.is2D ? '2D' : '3D';
    final scaledTitle = MediaQuery.textScalerOf(
      context,
    ).scale(AppFontSize.appBarTitle);
    final compactTitle = context.width < 8 * scaledTitle;

    return Theme(
      data: AppTheme.mainTab,
      child: Scaffold(
        appBar: appBalancePageBar(
          context,
          fallbackTitle: '$game အတည်ပြုရန်',
          pageTitle: compactTitle
              ? '$game စစ်ဆေးရန်'
              : 'ထိုးမည့်စာရင်း စစ်ဆေးရန်',
          accountName: agent?.name,
          accountBalance: agent?.balance,
        ),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // On short viewports, let the receipt and footer share one
              // scroll view so the note has room above the system keyboard.
              final inlineFooter = constraints.maxHeight < 300;
              final footer = _buildFooter(
                context,
                canProceed: canProceed,
                balance: balance,
                totalAmount: totalAmount,
                totalBets: totalBets,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: appPagePadding.copyWith(
                            left: AppSpacing.small,
                            top: AppSpacing.small,
                            right: AppSpacing.small,
                            bottom: AppSpacing.xSmall,
                          ),
                          sliver: _BetReceipt(
                            game: game,
                            groups: _betUICubit.betList,
                            totalBets: totalBets,
                            totalAmount: totalAmount,
                          ),
                        ),
                        SliverPadding(
                          padding: appPagePadding.copyWith(
                            left: AppSpacing.small,
                            top: AppSpacing.large,
                            right: AppSpacing.small,
                            bottom: AppSpacing.xSmall,
                          ),
                          sliver: SliverToBoxAdapter(child: _buildNote()),
                        ),
                        if (inlineFooter) SliverToBoxAdapter(child: footer),
                      ],
                    ),
                  ),
                  if (!inlineFooter)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: constraints.maxHeight * 0.48,
                      ),
                      child: SingleChildScrollView(
                        primary: false,
                        child: footer,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNote() => Card(
    clipBehavior: Clip.antiAlias,
    child: ValueListenableBuilder(
      valueListenable: _showNoteField,
      builder: (context, show, _) => Column(
        children: [
          CheckboxListTile(
            value: show,
            onChanged: (checked) => _showNoteField.value = checked ?? false,
            controlAffinity: ListTileControlAffinity.leading,
            titleAlignment: ListTileTitleAlignment.top,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: defaultPadding,
            ),
            title: Wrap(
              spacing: AppSpacing.small,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _reviewText('မှတ်ချက်ထည့်မည်', bold: true),
                _reviewText(
                  '(မထည့်လည်းရသည်)',
                  size: AppFontSize.caption,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
          if (show)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                defaultPadding,
                0,
                defaultPadding,
                defaultPadding,
              ),
              child: CommonInputWidget(
                controller: _noteTxtCtrl,
                title: null,
                hintText: 'မှတ်ချက်',
                minLines: 1,
                maxLines: 3,
              ),
            ),
        ],
      ),
    ),
  );

  Widget _buildFooter(
    BuildContext context, {
    required bool canProceed,
    required int balance,
    required int totalAmount,
    required int totalBets,
  }) {
    final agent = widget.agent;
    final scheme = Theme.of(context).colorScheme;
    final topUp = agent == null && !canProceed;
    final canProxyBet = agent == null || _authCubit.isAdmin;
    return Material(
      color: cardColor,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: cardBorderColor)),
        ),
        child: Padding(
          padding: appPagePadding.copyWith(
            top: AppSpacing.medium,
            bottom: AppSpacing.medium,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.small,
            children: [
              if (!canProceed)
                _BalanceWarning(
                  title: canProxyBet
                      ? 'လက်ရှိငွေ မလုံလောက်ပါ'
                      : 'ကိုယ်စား ထိုးပေးခွင့် မရှိပါ။',
                  message: switch (agent) {
                    null =>
                      'လက်ရှိငွေ ${balance.toCurrencyFormat()} ကျပ်သာ ရှိသဖြင့် ${(totalAmount - balance).toCurrencyFormat()} ကျပ် ထပ်ဖြည့်ရန် လိုအပ်ပါသည်။',
                    _ when !canProxyBet => null,
                    _ => '${agent.name} ၏ လက်ရှိငွေ မလုံလောက်ပါ။',
                  },
                ),
              BetTotalItem(
                totalBets: totalBets,
                totalAmount: totalAmount,
                is2D: widget.is2D,
                agentCor: widget.is2D
                    ? agent?.commission2D
                    : agent?.commission3D,
                compact: true,
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final stack =
                      constraints.maxWidth <
                      18 *
                          MediaQuery.textScalerOf(
                            context,
                          ).scale(AppFontSize.label);
                  final back = OutlinedButton(
                    style: appActionButtonStyle,
                    onPressed: () => context.pop(),
                    child: _actionLabel(
                      'ပြန်ရွေးမည်',
                      scheme.primary,
                      back: true,
                    ),
                  );
                  final primary = FilledButton(
                    style: appActionButtonStyle,
                    onPressed: canProceed
                        ? () => _doBet(totalAmount)
                        : topUp
                        ? () => context.push(const TopupScreen())
                        : null,
                    child: _actionLabel(
                      topUp ? 'ငွေဖြည့်မည်' : 'အတည်ပြုမည်',
                      canProceed || topUp
                          ? scheme.onPrimary
                          : scheme.onSurfaceVariant,
                    ),
                  );
                  return stack
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.small,
                          children: [back, primary],
                        )
                      : Row(
                          spacing: AppSpacing.small,
                          children: [
                            Expanded(flex: 3, child: back),
                            Expanded(flex: 4, child: primary),
                          ],
                        );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionLabel(String label, Color color, {bool back = false}) => Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: AppSpacing.xSmall,
    children: [
      if (back) const Icon(Icons.chevron_left, size: 18),
      Flexible(
        child: _reviewText(
          label,
          bold: true,
          color: color,
          align: TextAlign.center,
        ),
      ),
      if (!back) const Icon(Icons.chevron_right, size: 18),
    ],
  );
}

class _BalanceWarning extends StatelessWidget {
  const _BalanceWarning({required this.title, this.message});

  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Card(
        color: scheme.errorContainer.withValues(alpha: 0.42),
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.small,
            children: [
              Icon(Icons.warning_rounded, color: scheme.error, size: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xSmall,
                  children: [
                    _reviewText(title, bold: true, color: scheme.error),
                    if (message != null)
                      _reviewText(message!, color: scheme.onErrorContainer),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BetReceipt extends StatelessWidget {
  const _BetReceipt({
    required this.game,
    required this.groups,
    required this.totalBets,
    required this.totalAmount,
  });

  final String game;
  final List<BetModelGroup> groups;
  final int totalBets;
  final int totalAmount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cardTheme = Theme.of(context).cardTheme;
    final cardShape = cardTheme.shape!;
    return DecoratedSliver(
      decoration: ShapeDecoration(
        color: surfaceColor,
        shape: cardShape,
        shadows: kElevationToShadow[cardTheme.elevation?.round()],
      ),
      sliver: SliverPadding(
        padding: cardShape.dimensions,
        sliver: SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: _summaryBand(
                top: true,
                child: Semantics(
                  header: true,
                  child: Row(
                    spacing: AppSpacing.small,
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 18,
                        color: scheme.primary,
                      ),
                      Expanded(
                        child: _reviewText(
                          '$game ထိုးမည့် စာရင်းအသေးစိတ်',
                          bold: true,
                        ),
                      ),
                      Flexible(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: _pill('$totalBets ကွက်'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverList.builder(
              itemCount: groups.length,
              itemBuilder: (context, index) =>
                  _ReceiptRow(group: groups[index], index: index),
            ),
            SliverToBoxAdapter(
              child: _summaryBand(
                top: false,
                child: Row(
                  spacing: AppSpacing.small,
                  children: [
                    Expanded(
                      child: _reviewText(
                        'စုစုပေါင်း ထိုးကြေး',
                        color: scheme.onSurfaceVariant,
                        bold: true,
                      ),
                    ),
                    Expanded(
                      child: _reviewText(
                        '${totalAmount.toCurrencyFormat()} ကျပ်',
                        color: scheme.primary,
                        bold: true,
                        size: AppFontSize.heading,
                        align: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryBand({required bool top, required Widget child}) =>
      DecoratedBox(
        decoration: BoxDecoration(
          border: top
              ? const Border(bottom: BorderSide(color: cardBorderColor))
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: defaultPadding,
            vertical: AppSpacing.medium,
          ),
          child: child,
        ),
      );
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.group, required this.index});

  final BetModelGroup group;
  final int index;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bets = group.betList ?? const <BetModel>[];
    final name = (bets.length == 1 ? bets.single.bet : group.name) ?? '-';
    final stakes = bets.map((bet) => bet.amount ?? 0).toSet();
    final total = bets.fold(0, (sum, bet) => sum + (bet.amount ?? 0));
    final mixedStakes = stakes.length > 1;
    final reverse = group.name?.contains('R') ?? false;
    final indexWidth = MediaQuery.textScalerOf(
      context,
    ).scale(AppFontSize.caption).clamp(20.0, 40.0);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: cardColor,
        border: Border(bottom: BorderSide(color: cardBorderColor)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: defaultPadding,
          vertical: AppSpacing.medium,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.small,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.small,
              children: [
                SizedBox(
                  width: indexWidth,
                  child: _reviewText(
                    '${index + 1}.',
                    color: scheme.onSurfaceVariant,
                    size: AppFontSize.caption,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xSmall,
                    children: [
                      Wrap(
                        spacing: AppSpacing.small,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _reviewText(name, bold: true),
                          if (mixedStakes && reverse && stakes.length == 2)
                            _pill(
                              stakes
                                  .map((stake) => stake.toCurrencyFormat())
                                  .join(' / '),
                            ),
                        ],
                      ),
                      if (bets.length > 1 && stakes.length == 1)
                        _reviewText(
                          '${bets.length} ကွက် × ${stakes.single.toCurrencyFormat()} ကျပ်',
                          color: scheme.onSurfaceVariant,
                          size: AppFontSize.caption,
                        ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: _reviewText(
                    '${total.toCurrencyFormat()} ကျပ်',
                    align: TextAlign.end,
                    bold: true,
                  ),
                ),
              ],
            ),
            if (mixedStakes)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: indexWidth + AppSpacing.xSmall,
                ),
                child: MyCard.inset(
                  child: Column(
                    children: [
                      for (final (index, bet) in bets.indexed) ...[
                        if (index > 0) const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.medium,
                            vertical: AppSpacing.xSmall,
                          ),
                          child: Row(
                            spacing: AppSpacing.small,
                            children: [
                              Expanded(
                                child: Wrap(
                                  spacing: AppSpacing.small,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.subdirectory_arrow_right,
                                      size: 14,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                    _reviewText(bet.bet ?? '-', bold: true),
                                    if (reverse)
                                      _reviewText(
                                        index == 0 ? '(ဒဲ့)' : '(R)',
                                        color: scheme.onSurfaceVariant,
                                        size: AppFontSize.caption,
                                      ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: _reviewText(
                                  '${bet.amount.toCurrencyFormat()} ကျပ်',
                                  color: scheme.primary,
                                  size: AppFontSize.caption,
                                  align: TextAlign.end,
                                  bold: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Widget _pill(String text) => AppPill(
  child: _reviewText(
    text,
    size: AppFontSize.caption,
    color: primaryColor,
    bold: true,
  ),
);

Text _reviewText(
  String text, {
  Color color = AppTheme.mainTabTextColor,
  double size = AppFontSize.body,
  bool bold = false,
  TextAlign align = TextAlign.start,
}) => normalText(
  text,
  fontFamily: AppTheme.fontFamily,
  fontSize: size,
  fontWeight: bold ? FontWeight.bold : null,
  textColor: color,
  textAlign: align,
  maxLine: null,
  textScaler: null,
);
