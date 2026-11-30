import 'package:shwebo2d_v2/core_exp.dart';

class ImportantCard extends StatelessWidget {
  const ImportantCard({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        color: const Color(0xFFFCF7F3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              spacing: 8,
              children: [
                Icon(Icons.info_rounded, color: scheme.primary, size: 20),
                Expanded(
                  child: headerText(
                    'အရေးကြီးသောအချက်များ',
                    fontSize: AppFontSize.heading,
                    textColor: scheme.primary,
                    fontFamily: null,
                    maxLine: null,
                    textScaler: null,
                  ),
                ),
              ],
            ),
            richText(
              TextSpan(
                style: TextStyle(
                  fontSize: AppFontSize.body,
                  color: scheme.onSurface,
                  height: 1.5,
                ),
                children: const [
                  TextSpan(text: 'ငွေသွင်း/ငွေထုတ်ပြုလုပ်ရာတွင် '),
                  TextSpan(
                    text: 'App အတွင်း ဖော်ပြထားသော တရားဝင် အကောင့်များ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  TextSpan(text: ' ဖြင့်သာ လုပ်ဆောင်ပေးပါရန် အသိပေးအပ်ပါသည်။'),
                ],
              ),
            ),
            _bullet('ငွေမလွှဲမီ အကောင့်နံပါတ်ကို အမြဲဦးစွာ စစ်ဆေးပါ။', scheme),
            _bullet(
              'အပြင်လူ သို့မဟုတ် App ပြင်ပမှ ပေးသော အကောင့်များသို့ လွှဲမိပါက တာဝန်ယူမည် မဟုတ်ပါ။',
              scheme,
            ),
          ],
        ),
      ),
    );
  }

  Widget _bullet(String label, ColorScheme scheme) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      Icon(Bootstrap.dot, color: scheme.primary, size: 18),
      Expanded(
        child: normalText(
          label,
          fontSize: AppFontSize.body,
          textColor: scheme.onSurface,
          fontFamily: null,
          height: 1.5,
          maxLine: null,
          textScaler: null,
        ),
      ),
    ],
  );
}
