import 'package:shwebo2d_v2/core_exp.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  Contact? contact;

  @override
  void initState() {
    super.initState();
    contact = context.read<AuthCubit>().loginData?.contact;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: MyAppBar(
        title: appName,
        centerTitle: false,
        automaticallyImplyLeading: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            headerText("အကူအညီနှင့်ပံ့ပိုးမှု"),
            verticalHeight8,
            normalText(
              "Admin များနှင့် တိုက်ရိုက်ဆက်သွယ်ရန်\nအောက်ပါ "
              "${contact?.getLabel()}များမှ တစ်ဆင့်\nဆက်သွယ်နိုင်ပါသည်။",
              maxLine: 4,
              fontSize: 14,
              textAlign: TextAlign.center,
            ),
            verticalHeight16,
            MyCard(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    if ((contact?.phone?.length ?? 0) > 6) ...[
                      _buildContactListTile(
                        label: "ဖုန်းဖြင့် တိုက်ရိုက်ခေါ်ဆိုရန်",
                        subtitle: contact?.phone,
                        icon: Bootstrap.telephone,
                        iconColor: darkBlue,
                        tileColor: successBackgroundColor,
                        onTap: () {
                          UiUxUtils.openPhone(context, phone: contact?.phone);
                        },
                      ),
                    ],
                    if (contact?.telegram?.isNotEmpty == true) ...[
                      verticalHeight16,
                      _buildContactListTile(
                        label: "Telegram မှ ဆက်သွယ်ရန်",
                        subtitle: contact?.telegram,
                        icon: Bootstrap.telegram,
                        iconColor: telegramColor,
                        tileColor: lightBlueBackgroundColor,
                        onTap: () {
                          UiUxUtils.openTelegram(
                            context,
                            telegram: contact?.telegram,
                          );
                        },
                      ),
                    ],
                    if ((contact?.viber?.length ?? 0) > 6) ...[
                      verticalHeight16,
                      _buildContactListTile(
                        label: "Viber မှ ဆက်သွယ်ရန်",
                        subtitle: "ချက်ချင်းအကြောင်းပြန်ပေးပါမည်",
                        // icon: Bootstrap.chat,
                        icon: null,
                        assetPath: "assets/icons/viber.png",
                        iconColor: viberColor,
                        tileColor: purpleBackgroundColor,
                        onTap: () {
                          UiUxUtils.openViber(context, viber: contact?.viber);
                        },
                      ),
                    ],
                    if (contact?.messenger?.isNotEmpty == true) ...[
                      verticalHeight16,
                      _buildContactListTile(
                        label: "Messenger မှ ဆက်သွယ်ရန်",
                        subtitle: "Facebook မှတစ်ဆင့် မေးမြန်းရန်",
                        icon: Bootstrap.messenger,
                        iconColor: messengerColor,
                        tileColor: blueBackgroundColor,
                        onTap: () {
                          UiUxUtils.openMessenger(
                            context,
                            messenger: contact?.messenger,
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),

            verticalHeight16,
            _buildHelpLitTile(
              label: "ဘာတွေ မေးမြန်းနိုင်သလဲ?",
              subtitle:
                  "ငွေသွင်း/ငွေထုတ် ပြဿနာများ၊ အကောင့်အသုံးပြုနည်း အခက်အခဲများနှင့် အခြားသိလိုသမျှကို အသေးစိတ် မေးမြန်းနိုင်ပါသည်။",
              icon: Bootstrap.question_circle,
              iconColor: Colors.deepOrange,
            ),
            verticalHeight16,
            _buildHelpLitTile(
              label: "ဝန်ဆောင်မှု အာမခံချက်",
              subtitle:
                  "သင်၏ အချက်အလက်များကို လုံခြုံစွာ ထိန်းသိမ်းပေးထားပြီး အမြန်ဆုံး ဖြေရှင်းပေးရန် အမြဲအသင့်ရှိနေပါသည်။",
              icon: Bootstrap.shield_check,
              iconColor: Colors.green,
            ),

            verticalHeight32,
            normalText(
              "ကျွန်ုပ်တို့၏ ဝန်ဆောင်မှုကို အသုံးပြုသည့်အတွက် ကျေးဇူးတင်ပါသည်",
              fontSize: 10,
              // textColor: descriptionColor,
              textAlign: TextAlign.center,
              maxLine: 4,
            ),
            verticalHeight24,
          ],
        ),
      ),
    );
  }

  Widget _buildContactListTile({
    required String label,
    required String? subtitle,
    required IconData? icon,
    String? assetPath,
    Color? tileColor,
    Color? iconColor,
    required Function()? onTap,
  }) => ListTile(
    contentPadding: EdgeInsets.symmetric(horizontal: 16),
    tileColor: tileColor,
    onTap: onTap,
    title: normalText(label, fontWeight: FontWeight.bold, fontSize: 14),
    subtitle: normalText(subtitle, fontSize: 12, textColor: descriptionColor),
    dense: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(defaultRadius),
    ),
    trailing: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(defaultRadius),
        color: Colors.white,
      ),
      padding: const EdgeInsets.all(8),
      child: icon == null
          ? leadingAssetImage(assetPath!, size: Size(20, 20), color: iconColor)
          : Icon(icon, size: 20, color: iconColor),
    ),
  );

  Widget _buildHelpLitTile({
    required String label,
    required String? subtitle,
    required IconData icon,
    required Color iconColor,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.start,
    children: [
      Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(defaultRadius),
          color: iconColor.withValues(alpha: 0.3),
        ),
        padding: const EdgeInsets.all(8),
        child: Icon(icon, size: 20, color: iconColor),
      ),
      horizontalWidth16,
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            normalText(label, fontWeight: FontWeight.bold, fontSize: 14),
            normalText(
              subtitle,
              fontSize: 12,
              textColor: descriptionColor,
              maxLine: 4,
            ),
          ],
        ),
      ),
    ],
  );
}
