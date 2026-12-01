import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/bet_game_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/2d_bet_item.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_dialog_edit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_total_item.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_2d.dart';

class GameScreen2D extends StatefulWidget {
  const GameScreen2D({super.key, this.agent});

  final BetAgent? agent;

  @override
  State<GameScreen2D> createState() => _GameScreen2DState();
}

class _GameScreen2DState extends State<GameScreen2D> {
  late BetUICubit _betUICubit;

  @override
  void initState() {
    super.initState();
    _betUICubit = context.read<BetUICubit>();
    doAfterBuild(() async {
      _betUICubit.reset();
      await Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          showKeyboard2D(context, agent: widget.agent);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.mainTab,
      child: Scaffold(
        appBar: appBalancePageBar(
          context,
          fallbackTitle: '2D ထိုးမည်',
          pageTitle: '2D ထိုးမည်',
          accountName: widget.agent?.name,
          accountBalance: widget.agent?.balance,
        ),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) =>
                BlocBuilder<BetUICubit, BetUIState>(
                  builder: (context, state) {
                    final groups = _betUICubit.betList;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _buildBetList(groups)),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: constraints.maxHeight * 0.65,
                          ),
                          child: _buildFooter(context),
                        ),
                      ],
                    );
                  },
                ),
          ),
        ),
      ),
    );
  }

  Widget _buildBetList(List<BetModelGroup> groups) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: ColoredBox(
            color: surfaceColor,
            child: Padding(
              padding: appPagePadding.copyWith(
                left: AppSpacing.small,
                top: AppSpacing.xSmall,
                right: AppSpacing.small,
                bottom: AppSpacing.xSmall,
              ),
              child: MediaQuery.withNoTextScaling(
                child: const AnnouncementMarqueeText(
                  type: ProfileNotifyType.notify2,
                  textColor: onInfoSurfaceColor,
                  fontFamily: AppTheme.fontFamily,
                  prefix: Icon(Icons.info, size: 16, color: primaryColor),
                ),
              ),
            ),
          ),
        ),
        const PinnedHeaderSliver(child: BetHeader2D()),
        SliverPadding(
          padding: appPagePadding.copyWith(
            left: AppSpacing.small,
            top: AppSpacing.small,
            right: AppSpacing.small,
            bottom: AppSpacing.small,
          ),
          sliver: SliverList.builder(
            itemCount: groups.length,
            findChildIndexCallback: (key) {
              if (key case ObjectKey(value: final BetModelGroup group)) {
                final index = groups.indexOf(group);
                return index < 0 ? null : index;
              }
              return null;
            },
            itemBuilder: (context, index) => _buildBet(context, groups, index),
          ),
        ),
      ],
    );
  }

  Widget _buildBet(
    BuildContext context,
    List<BetModelGroup> groups,
    int index,
  ) {
    final group = groups[index];
    return Padding(
      key: ObjectKey(group),
      padding: const EdgeInsets.only(bottom: AppSpacing.small),
      child: BetItem2D(
        index: index,
        group: group,
        onRemoveNumber: (number) {
          _betUICubit.removeByBetAt(number, group.name);
        },
        onRemove: () {
          _betUICubit.removeByGroupAt(groups.indexOf(group));
        },
        onEdit: () {
          BetEditDialog.show(
            context,
            title: group.name,
            amount: group.gAmount,
            onUpdated: (newAmount) {
              _betUICubit.updateDataAt(groups.indexOf(group), newAmount);
            },
          );
        },
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final totalBets = _betUICubit.totalBets();
    Text label(String text, Color color) => headerText(
      text,
      textColor: color,
      fontFamily: AppTheme.fontFamily,
      fontSize: AppFontSize.label,
      textAlign: TextAlign.center,
      maxLine: null,
      textScaler: null,
    );

    return Material(
      color: cardColor,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: cardBorderColor)),
        ),
        child: SingleChildScrollView(
          primary: false,
          padding: appPagePadding.copyWith(
            top: AppSpacing.small,
            bottom: AppSpacing.medium,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.small,
            children: [
              BetTotalItem(
                totalBets: totalBets,
                totalAmount: _betUICubit.totalAmount(),
                is2D: true,
                agentCor: widget.agent?.commission2D,
                compact: true,
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final stack =
                      constraints.maxWidth <
                      20 *
                          MediaQuery.textScalerOf(
                            context,
                          ).scale(AppFontSize.label);
                  final keyboard = OutlinedButton(
                    style: appActionButtonStyle.copyWith(
                      backgroundColor: const WidgetStatePropertyAll(
                        primaryTonalColor,
                      ),
                      side: WidgetStatePropertyAll(
                        BorderSide(color: scheme.outline),
                      ),
                    ),
                    onPressed: () =>
                        showKeyboard2D(context, agent: widget.agent),
                    child: _buttonLabel(
                      label('ဂဏန်းထည့်ရန်', scheme.primary),
                      Icons.keyboard_outlined,
                    ),
                  );
                  final review = FilledButton(
                    style: appActionButtonStyle,
                    onPressed: totalBets == 0
                        ? null
                        : () => context.push(
                            BetGameScreen(is2D: true, agent: widget.agent),
                          ),
                    child: _buttonLabel(
                      label(
                        'ထိုးမည်',
                        totalBets == 0
                            ? scheme.onSurfaceVariant
                            : scheme.onPrimary,
                      ),
                      Icons.chevron_right,
                      iconAfterLabel: true,
                    ),
                  );
                  return Flex(
                    direction: stack ? Axis.vertical : Axis.horizontal,
                    crossAxisAlignment: stack
                        ? CrossAxisAlignment.stretch
                        : CrossAxisAlignment.center,
                    spacing: AppSpacing.small,
                    children: stack
                        ? [keyboard, review]
                        : [Expanded(child: keyboard), Expanded(child: review)],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buttonLabel(
    Text label,
    IconData icon, {
    bool iconAfterLabel = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.xSmall,
      children: [
        if (!iconAfterLabel) Icon(icon, size: 18),
        Flexible(child: label),
        if (iconAfterLabel) Icon(icon, size: 18),
      ],
    );
  }
}
