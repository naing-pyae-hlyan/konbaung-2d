import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_agent.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_entry_item.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_dialog_edit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/bet_total_item.dart';

class BetEntryPage extends StatelessWidget {
  const BetEntryPage({
    super.key,
    required this.is2D,
    required this.onOpenKeyboard,
    required this.onReview,
    this.agent,
  });

  final bool is2D;
  final VoidCallback onOpenKeyboard;
  final VoidCallback onReview;
  final BetAgent? agent;

  String get title => is2D ? '2D ထိုးမည်' : '3D ထိုးမည်';
  ProfileNotifyType get notificationType =>
      is2D ? ProfileNotifyType.notify2 : ProfileNotifyType.notify3;

  @override
  Widget build(BuildContext context) {
    final bets = context.read<BetUICubit>();
    return Theme(
      data: AppTheme.mainTab,
      child: Scaffold(
        appBar: appBalancePageBar(
          context,
          fallbackTitle: title,
          pageTitle: title,
          accountName: agent?.name,
          accountBalance: agent?.balance,
        ),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) =>
                BlocBuilder<BetUICubit, BetUIState>(
                  builder: (context, state) {
                    final groups = bets.betList;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _buildBetList(bets, groups)),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: constraints.maxHeight * 0.65,
                          ),
                          child: _buildFooter(context, bets),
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

  Widget _buildBetList(BetUICubit bets, List<BetModelGroup> groups) {
    final tablePadding = appPagePadding.copyWith(
      top: AppSpacing.small,
      bottom: AppSpacing.small,
    );
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: ColoredBox(
            color: surfaceColor,
            child: Padding(
              padding: appPagePadding.copyWith(
                top: AppSpacing.xSmall,
                bottom: AppSpacing.xSmall,
              ),
              child: MediaQuery.withNoTextScaling(
                child: AnnouncementMarqueeText(
                  type: notificationType,
                  textColor: onInfoSurfaceColor,
                  fontFamily: AppTheme.fontFamily,
                  prefix: const Icon(Icons.info, size: 16, color: primaryColor),
                ),
              ),
            ),
          ),
        ),
        SliverLayoutBuilder(
          builder: (context, constraints) {
            final labelSize = MediaQuery.textScalerOf(
              context,
            ).scale(AppFontSize.label);
            // Keep at least one row reachable when the heading needs to wrap.
            final minimumPinnedViewport =
                kMinInteractiveDimension + 5 * labelSize;
            final header = ColoredBox(
              color: infoSurfaceColor,
              child: Padding(
                padding: tablePadding.copyWith(top: 0, bottom: 0),
                child: const BetEntryHeader(),
              ),
            );
            if (constraints.viewportMainAxisExtent < minimumPinnedViewport) {
              return SliverToBoxAdapter(child: header);
            }
            return PinnedHeaderSliver(child: header);
          },
        ),
        SliverPadding(
          padding: tablePadding,
          sliver: SliverList.builder(
            itemCount: groups.length,
            findChildIndexCallback: (key) {
              if (key case ObjectKey(value: final BetModelGroup group)) {
                final index = groups.indexOf(group);
                return index < 0 ? null : index;
              }
              return null;
            },
            itemBuilder: (context, index) =>
                _buildBet(context, bets, groups, index),
          ),
        ),
      ],
    );
  }

  Widget _buildBet(
    BuildContext context,
    BetUICubit bets,
    List<BetModelGroup> groups,
    int index,
  ) {
    final group = groups[index];
    return Padding(
      key: ObjectKey(group),
      padding: const EdgeInsets.only(bottom: AppSpacing.small),
      child: BetEntryItem(
        index: index,
        is2D: is2D,
        group: group,
        onRemoveNumber: (number) {
          bets.removeByBetAt(number, group.name);
        },
        onRemove: () {
          bets.removeByGroupAt(groups.indexOf(group));
        },
        onEdit: () {
          BetEditDialog.show(
            context,
            title: group.name,
            amount: group.gAmount,
            onUpdated: (newAmount) {
              bets.updateDataAt(groups.indexOf(group), newAmount);
            },
          );
        },
      ),
    );
  }

  Widget _buildFooter(BuildContext context, BetUICubit bets) {
    final scheme = Theme.of(context).colorScheme;
    final totalBets = bets.totalBets();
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
                totalAmount: bets.totalAmount(),
                is2D: is2D,
                agentCor: is2D ? agent?.commission2D : agent?.commission3D,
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
                    onPressed: onOpenKeyboard,
                    child: _buttonLabel(
                      label('ဂဏန်းထည့်ရန်', scheme.primary),
                      Icons.keyboard_outlined,
                    ),
                  );
                  final review = FilledButton(
                    style: appActionButtonStyle,
                    onPressed: totalBets == 0 ? null : onReview,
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
