import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/presentation/screens/change_pwd_screen.dart';
import 'package:shwebo2d_v2/features/auth/presentation/widgets/account_info.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/screens/proxy_betting_screen.dart';
import 'package:shwebo2d_v2/features/information/presentation/screens/contact_screen.dart';
import 'package:shwebo2d_v2/features/widgets/balance_info.dart';

class MainSettingScreen extends StatefulWidget {
  const MainSettingScreen({super.key});

  @override
  State<MainSettingScreen> createState() => _MainSettingScreenState();
}

class _MainSettingScreenState extends State<MainSettingScreen> {
  late final Future<String> _installedVersion = PackageInfoUtils.appVersion;
  bool _checkingVersion = false;

  void _openAccountPage(Widget page) {
    if (!context.read<AuthCubit>().alreadyLogin) {
      MyAlertDialog.showRquireLoginDialog(context);
      return;
    }
    context.push(page);
  }

  Future<void> _checkVersion() async {
    if (_checkingVersion) return;
    setState(() => _checkingVersion = true);
    try {
      await UiUxUtils.checkAndVersionUpdate(
        context,
        latestVersion: context.read<AuthCubit>().loginData?.version,
        showResultDialog: true,
      );
    } finally {
      if (mounted) setState(() => _checkingVersion = false);
    }
  }

  Future<void> _confirmLogout() async {
    if (!context.read<AuthCubit>().alreadyLogin) {
      MyAlertDialog.showRquireLoginDialog(context);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Theme(
        data: AppTheme.mainTab,
        child: AlertDialog(
          scrollable: true,
          title: _settingsHeading('အကောင့်မှ ထွက်မည်လား?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: _settingsLabel('မထွက်ပါ'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: _settingsLabel('ထွက်မည်', color: Colors.white),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true && mounted) await UiUxUtils.logOut(context);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.mainTab,
      child: BlocBuilder<AuthCubit, AuthState>(
        buildWhen: (_, current) =>
            current is ProfileDataState || current is LoginSuccess,
        builder: (context, state) {
          final auth = context.read<AuthCubit>();
          final scheme = Theme.of(context).colorScheme;
          final divider = Divider(height: 1, color: scheme.outlineVariant);
          return Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (auth.alreadyLogin)
                    _SettingsAccountCard(auth: auth)
                  else
                    const AccountInfo(),
                  if (auth.isAdmin) ...[
                    verticalHeight16,
                    _settingsHeading('Admin လုပ်ဆောင်ချက်'),
                    verticalHeight12,
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: _SettingsRow(
                        icon: Icons.admin_panel_settings_outlined,
                        title: 'ကိုယ်စား ထိုးပေးခြင်း',
                        subtitle:
                            'Client အကောင့်ကို ရွေးပြီး ကိုယ်စား ထိုးပေးရန်',
                        trailingLabel: 'ဝင်မည်',
                        onTap: () {
                          if (auth.isAdmin) {
                            context.push(const ProxyBettingScreen());
                          }
                        },
                      ),
                    ),
                  ],
                  verticalHeight16,
                  _settingsHeading('အကောင့်နှင့် လုံခြုံရေး'),
                  verticalHeight12,
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _SettingsRow(
                          icon: Icons.lock_outline_rounded,
                          title: 'လျှို့ဝှက်နံပါတ် ပြောင်းလဲခြင်း',
                          subtitle: 'လျှို့ဝှက်နံပါတ်အသစ် သတ်မှတ်ရန်',
                          onTap: () =>
                              _openAccountPage(const ChangePwdScreen()),
                        ),
                        divider,
                        _SettingsRow(
                          icon: Icons.support_agent_rounded,
                          title: 'အကူအညီနှင့် ပံ့ပိုးမှု',
                          subtitle: 'အကူအညီလိုပါက ဆက်သွယ်ရန်',
                          onTap: () => _openAccountPage(const ContactScreen()),
                        ),
                        divider,
                        FutureBuilder<String>(
                          future: _installedVersion,
                          builder: (context, snapshot) {
                            final version = snapshot.data;
                            return _SettingsRow(
                              icon: Icons.system_update_alt_rounded,
                              title: 'App ဗားရှင်း',
                              subtitle: _checkingVersion
                                  ? 'ဗားရှင်းအသစ် စစ်ဆေးနေပါသည်…'
                                  : 'ဗားရှင်းအသစ် စစ်ဆေးရန် နှိပ်ပါ',
                              trailingLabel: version?.isNotEmpty == true
                                  ? 'v$version'
                                  : null,
                              loading: _checkingVersion,
                              onTap: _checkingVersion ? null : _checkVersion,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  verticalHeight24,
                  OutlinedButton.icon(
                    onPressed: _confirmLogout,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: scheme.primary,
                      side: BorderSide(color: scheme.primary),
                      minimumSize: const Size.fromHeight(56),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    icon: const Icon(Icons.logout_rounded),
                    label: _settingsLabel('အကောင့်မှ ထွက်မည်'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SettingsAccountCard extends StatelessWidget {
  const _SettingsAccountCard({required this.auth});

  final AuthCubit auth;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final profile = auth.profileData;
    final name = profile?.name ?? auth.loginData?.name ?? 'အကောင့်';
    final phone = profile?.phone ?? auth.loginData?.phone ?? '***********';
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word.characters.first.toUpperCase())
        .join();

    void openAccountInfo() {
      if (auth.alreadyLogin) context.push(const AccountInfoScreen());
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                ExcludeSemantics(
                  child: CircularProfile(
                    url: profile?.profileUrl?.trim().isNotEmpty == true
                        ? profile!.profileUrl
                        : null,
                    bgColor: primaryTonalColor,
                    borderColor: scheme.outlineVariant,
                    borderWidth: 1,
                    errorWidget: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: initials.isEmpty
                            ? const Icon(
                                Icons.person_outline,
                                color: primaryColor,
                              )
                            : _settingsHeading(initials, color: scheme.primary),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _settingsHeading(name),
                          if (auth.isAdmin) const _SettingsPill(label: 'ADMIN'),
                        ],
                      ),
                      Row(
                        spacing: 6,
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            color: scheme.primary,
                            size: 16,
                          ),
                          Expanded(
                            child: _settingsBody(
                              phone,
                              scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: openAccountInfo,
                  tooltip: 'အကောင့်အချက်အလက် ပြင်ရန်',
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(48),
                    backgroundColor: primaryTonalColor,
                    foregroundColor: scheme.primary,
                  ),
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
            verticalHeight12,
            Divider(height: 1, color: scheme.outlineVariant),
            verticalHeight12,
            BalanceInfo(
              amount: profile?.gem ?? auth.loginData?.gem?.toString() ?? '0',
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailingLabel,
    this.loading = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailingLabel;
  final bool loading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final detail = trailingLabel;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              spacing: 12,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: primaryTonalColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SizedBox.square(
                    dimension: 48,
                    child: Icon(icon, color: scheme.primary),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final description = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          _settingsHeading(title),
                          _settingsBody(subtitle, scheme.onSurfaceVariant),
                        ],
                      );
                      if (detail == null) return description;
                      final pill = _SettingsPill(label: detail);
                      final minRowWidth =
                          15 *
                          MediaQuery.textScalerOf(
                            context,
                          ).scale(AppFontSize.label);
                      if (constraints.maxWidth < minRowWidth) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 8,
                          children: [description, pill],
                        );
                      }
                      return Row(
                        spacing: 8,
                        children: [
                          Expanded(child: description),
                          pill,
                        ],
                      );
                    },
                  ),
                ),
                if (loading)
                  const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Icon(Icons.chevron_right, color: scheme.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsPill extends StatelessWidget {
  const _SettingsPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const ShapeDecoration(
      color: primaryTonalColor,
      shape: StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: _settingsLabel(label),
    ),
  );
}

Widget _settingsHeading(
  String text, {
  Color color = AppTheme.mainTabTextColor,
}) => headerText(
  text,
  fontSize: AppFontSize.heading,
  textColor: color,
  fontFamily: AppTheme.fontFamily,
  maxLine: null,
  textScaler: null,
);

Widget _settingsLabel(String text, {Color color = primaryColor}) => headerText(
  text,
  fontSize: AppFontSize.label,
  textColor: color,
  fontFamily: AppTheme.fontFamily,
  maxLine: null,
  textScaler: null,
);

Widget _settingsBody(String text, Color color) => normalText(
  text,
  fontSize: AppFontSize.body,
  textColor: color,
  fontFamily: AppTheme.fontFamily,
  maxLine: null,
  textScaler: null,
);
