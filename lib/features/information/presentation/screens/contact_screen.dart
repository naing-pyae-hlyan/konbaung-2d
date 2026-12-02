import 'package:shwebo2d_v2/core_exp.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  late final Contact? contact;

  @override
  void initState() {
    super.initState();
    contact = context.read<AuthCubit>().loginData?.contact;
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.mainTab;
    final scheme = theme.colorScheme;
    final phone = contact?.phone;
    final telegram = contact?.telegram;
    final viber = contact?.viber;
    final messenger = contact?.messenger;
    final rows = [
      if (phone != null && phone.length > 6)
        _contactRow(
          title: 'ဖုန်းခေါ်မည်',
          subtitle: phone,
          icon: Icon(Icons.phone_outlined, color: scheme.primary),
          scheme: scheme,
          onTap: () => UiUxUtils.openPhone(context, phone: phone),
        ),
      if (telegram != null && telegram.isNotEmpty)
        _contactRow(
          title: 'Telegram ဖြင့် ဆက်သွယ်မည်',
          icon: Icon(Bootstrap.telegram, color: scheme.primary),
          scheme: scheme,
          onTap: () => UiUxUtils.openTelegram(context, telegram: telegram),
        ),
      if (viber != null && viber.length > 6)
        _contactRow(
          title: 'Viber ဖြင့် ဆက်သွယ်မည်',
          icon: leadingAssetImage(
            'assets/icons/viber.png',
            size: const Size.square(20),
            color: scheme.primary,
          ),
          scheme: scheme,
          onTap: () => UiUxUtils.openViber(context, viber: viber),
        ),
      if (messenger != null && messenger.isNotEmpty)
        _contactRow(
          title: 'Messenger ဖြင့် ဆက်သွယ်မည်',
          icon: Icon(Bootstrap.messenger, color: scheme.primary),
          scheme: scheme,
          onTap: () => UiUxUtils.openMessenger(context, messenger: messenger),
        ),
    ];

    return Theme(
      data: theme,
      child: Scaffold(
        appBar: appPageBar(context, title: 'အကူအညီနှင့် ပံ့ပိုးမှု'),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: appPagePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.medium,
              children: [
                if (rows.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(defaultPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.small,
                        children: [
                          CircleAvatar(
                            backgroundColor: primaryTonalColor,
                            foregroundColor: scheme.primary,
                            child: const Icon(Icons.support_agent_rounded),
                          ),
                          normalText(
                            'ဆက်သွယ်ရန် အချက်အလက် မရှိသေးပါ။',
                            fontSize: AppFontSize.body,
                            textColor: scheme.onSurfaceVariant,
                            fontFamily: AppTheme.fontFamily,
                            maxLine: null,
                            textScaler: null,
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  Semantics(
                    header: true,
                    child: headerText(
                      'ဆက်သွယ်ရန် နည်းလမ်းများ',
                      fontSize: AppFontSize.heading,
                      textColor: scheme.onSurface,
                      fontFamily: AppTheme.fontFamily,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < rows.length; i++) ...[
                          if (i > 0)
                            Divider(height: 1, color: scheme.outlineVariant),
                          rows[i],
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _contactRow({
    required String title,
    String? subtitle,
    required Widget icon,
    required ColorScheme scheme,
    required VoidCallback onTap,
  }) => ListTile(
    minTileHeight: 56,
    contentPadding: const EdgeInsets.symmetric(horizontal: defaultPadding),
    minVerticalPadding: AppSpacing.medium,
    leading: DecoratedBox(
      decoration: BoxDecoration(
        color: primaryTonalColor,
        borderRadius: BorderRadius.circular(AppTheme.insetCardRadius),
      ),
      child: SizedBox.square(dimension: 48, child: Center(child: icon)),
    ),
    title: headerText(
      title,
      fontSize: AppFontSize.heading,
      textColor: scheme.onSurface,
      fontFamily: AppTheme.fontFamily,
      maxLine: null,
      textScaler: null,
    ),
    subtitle: subtitle == null
        ? null
        : normalText(
            subtitle,
            fontSize: AppFontSize.body,
            textColor: scheme.onSurfaceVariant,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
    trailing: Icon(Icons.chevron_right, color: scheme.primary),
    onTap: onTap,
  );
}
