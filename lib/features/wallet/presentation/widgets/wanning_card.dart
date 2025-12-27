import 'package:shwebo2d_v2/core_exp.dart';

class WanningCard extends StatelessWidget {
  const WanningCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: const Color(0xffffeacf)),
        color: const Color(0xfffff6ea),
        borderRadius: BorderRadius.circular(defaultRadius),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildWarningTextRow(
            icon: Bootstrap.info_circle,
            label: "သတိပြုရန်အချက်များ",
            color: const Color(0xffc03910),
            isHeader: true,
          ),
          verticalHeight4,
          _buildWarningTextRow(
            icon: Bootstrap.dot,
            label: "စကားဝှက်ကို ခန့်မှန်းရခက်သော ဂဏန်းများ သုံးပါ။",
            color: const Color(0xfff37949),
          ),
          _buildWarningTextRow(
            icon: Bootstrap.dot,
            label: "အခြားသူများအား မိမိ၏ စကားဝှက်ကို မပြောပါနှင့်။",
            color: const Color(0xfff37949),
          ),
          _buildWarningTextRow(
            icon: Bootstrap.dot,
            label: "စကားဝှက်ကို မေ့လျော့ခြင်းမရှိစေရန် သေချာစွာ မှတ်သားထားပါ။",
            color: const Color(0xfff37949),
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
