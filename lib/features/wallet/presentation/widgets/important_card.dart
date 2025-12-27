import 'package:shwebo2d_v2/core_exp.dart';

class ImportantCard extends StatelessWidget {
  const ImportantCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: const Color(0xffffdddd)),
        color: const Color(0xfffef1f1),
        borderRadius: BorderRadius.circular(defaultRadius),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildWarningTextRow(
            icon: Bootstrap.info_circle,
            label: "အရေးကြီးသောအချက်များ",
            color: const Color(0xffdf2023),
            isHeader: true,
          ),
          verticalHeight4,
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 13,
                fontFamily: "Pyidaungsu",
                color: Color(0xff94181a),
                height: 1.5,
              ),
              children: [
                TextSpan(text: "ငွေသွင်း/ငွေထုတ်ပြုလုပ်ရာတွင် "),
                TextSpan(
                  text: "App အတွင်း ဖော်ပြထားသော တရားဝင် အကောင့်များ",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
                TextSpan(text: " ဖြင့်သာ လုပ်ဆောင်ပေးပါရန် အသိပေးအပ်ပါသည်။"),
              ],
            ),
          ),
          verticalHeight4,

          _buildWarningTextRow(
            icon: Bootstrap.dot,
            label: "ငွေမလွှဲမီ အကောင့်နံပါတ်ကို အမြဲဦးစွာ စစ်ဆေးပါ။",
            color: const Color(0xff94181a),
          ),
          _buildWarningTextRow(
            icon: Bootstrap.dot,
            label:
                "အပြင်လူ သို့မဟုတ် App ပြင်ပမှ ပေးသော အကောင့်များသို့ လွှဲမိပါက တာဝန်ယူမည် မဟုတ်ပါ။",
            color: const Color(0xff94181a),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningTextRow({
    required IconData icon,
    required String label,
    required Color color,
    bool isHeader = false,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: color, size: 18),
      horizontalWidth4,
      Flexible(
        child: normalText(
          label,
          textColor: color,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          maxLine: 4,
          fontSize: isHeader ? 14 : 13,
          fontFamily: "Pyidaungsu",
        ),
      ),
    ],
  );
}
