import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/2d_game_log_screen.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/3d_game_log_screen.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/bank_card.dart';
import 'package:shwebo2d_v2/features/widgets/history_action_card.dart';

class MainSummaryScreen extends StatelessWidget {
  const MainSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.mainTab;
    return Theme(
      data: theme,
      child: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BankCard(),
              verticalHeight16,
              headerText(
                'စာရင်းမှတ်တမ်းများ',
                fontSize: AppFontSize.heading,
                textColor: AppTheme.mainTabTextColor,
                fontFamily: null,
                maxLine: null,
                textScaler: null,
              ),
              verticalHeight4,
              normalText(
                'ကြည့်ရှုလိုသော စာရင်းကို နှိပ်၍ ရွေးချယ်ပါ။',
                fontSize: AppFontSize.body,
                textColor: theme.colorScheme.onSurfaceVariant,
                fontFamily: null,
                maxLine: null,
                textScaler: null,
              ),
              verticalHeight12,
              HistoryActionCard(
                title: '2D ထိုးစာရင်းများ',
                subtitle: '2D ထိုးထားသော ဂဏန်းနှင့် ငွေပမာဏများ',
                leading: const _GameBadge(label: '2D', color: Colors.white),
                leadingBackgroundColor: primaryColor,
                onTap: () => context.push(const GameLogScreen2D()),
              ),
              verticalHeight12,
              HistoryActionCard(
                title: '3D ထိုးစာရင်းများ',
                subtitle: '3D ထိုးထားသော ဂဏန်းနှင့် ထုတ်ပေးသည့် မှတ်တမ်းများ',
                leading: const _GameBadge(label: '3D', color: primaryColor),
                onTap: () => context.push(const GameLogScreen3D()),
              ),
              verticalHeight12,
              HistoryActionCard(
                title: 'အပတ်စဉ် စာရင်းများ',
                subtitle: 'တစ်ပတ်စာ 2D ထိုးငွေနှင့် ပေါက်ငွေ စာရင်းချုပ်',
                leading: const Icon(
                  Icons.event_note_outlined,
                  color: primaryColor,
                ),
                onTap: () =>
                    context.push(const GameLogScreen2D(isWeekly: true)),
              ),
              verticalHeight16,
              const _HistoryNote(),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameBadge extends StatelessWidget {
  const _GameBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: headerText(
          label,
          fontSize: AppFontSize.heading,
          textColor: color,
          fontFamily: null,
          maxLine: null,
          textScaler: null,
        ),
      ),
    ),
  );
}

class _HistoryNote extends StatelessWidget {
  const _HistoryNote();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFFCF7F3),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: primaryTonalColor,
              foregroundColor: primaryColor,
              child: Icon(Icons.verified_user_outlined, size: 20),
            ),
            Expanded(
              child: normalText(
                'ထိုးပြီးသော ဂဏန်းနှင့် ငွေပမာဏများကို သက်ဆိုင်ရာ မှတ်တမ်းတွင် ပြန်လည်စစ်ဆေးနိုင်ပါသည်။',
                fontSize: AppFontSize.body,
                textColor: Theme.of(context).colorScheme.onSurfaceVariant,
                fontFamily: null,
                height: 1.5,
                maxLine: null,
                textScaler: null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
