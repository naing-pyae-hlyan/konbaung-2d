import 'package:shwebo2d_v2/features/gaming/data/models/ai_model_2d.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/ai_2d_repository.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';

import '../../../../core_exp.dart';

class CopyPasteScreen2D extends StatefulWidget {
  const CopyPasteScreen2D({super.key});

  @override
  State<CopyPasteScreen2D> createState() => _CopyPasteScreen2DState();
}

class _CopyPasteScreen2DState extends State<CopyPasteScreen2D> {
  late BetUICubit _betUICubit;
  final txtController = TextEditingController();
  final fn = FocusNode();
  double screenWidth = 0;

  Future<void> _doPaste() async {
    txtController.clear();
    final value = await pasteFromClipBoard();
    txtController.text = value;
  }

  Future<void> _doConvert() async {
    AiModel2D aiResult = Ai2D.calculate(txtController.text);
    switch (aiResult.aiEnum) {
      case AiEnum.success:
        _betUICubit.insertMultiple2D(aiResult.betList);
        // closed current screen
        context.pop();
        break;
      case AiEnum.empty:
        break;
      case AiEnum.invalid:
        String error = '( ${aiResult.errorMsg} )\nကျေးဇူးပြု၍ ပြန်လည်စစ်ဆေးပါ။';
        if (aiResult.errorCode != null) {
          error =
              '( ${aiResult.errorMsg} )\n ${aiResult.errorCode} ကြောင်းမြောက်တွင် ကျေးဇူးပြု၍စစ်ဆေးပါ။';
        }
        ToastServices.show(error, backgroundColor: errorColor);
        break;
    }
  }

  @override
  void initState() {
    super.initState();
    _betUICubit = context.read<BetUICubit>();
  }

  @override
  void dispose() {
    txtController.dispose();
    fn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    screenWidth = context.width;
    return Scaffold(
      appBar: MyAppBar(
        title: "Copy & Paste",
        centerTitle: false,
        automaticallyImplyLeading: true,
        actions: [
          IconButton(
            onPressed: () {
              String aligned = Ai2D.formatAlignLeft(txtController.text);
              txtController.text = aligned;
            },
            icon: Icon(Bootstrap.justify_left, size: 20, color: Colors.white),
          ),
          IconButton(
            onPressed: _showCopyPasteExample,
            icon: Icon(
              Bootstrap.question_circle,
              size: 20,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CommonInputWidget(
              controller: txtController,
              focusNode: fn,
              hintText: "Copy ကူးလာသော ဂဏန်းများထည့်ပါ",
              maxLines: 20,
              title: "Copy & Paste",
            ),
            verticalHeight16,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: MainAxisSize.max,
              children: [
                ActionButton(
                  label: "Clear",
                  isMMText: false,
                  width: screenWidth * 0.25,
                  backgroundColor: Colors.white,
                  labelColor: darkBlue,
                  onPressed: () {
                    txtController.clear();
                  },
                ),
                ActionButton(
                  label: "Paste",
                  isMMText: false,
                  width: screenWidth * 0.25,
                  backgroundColor: Colors.white,
                  labelColor: darkBlue,
                  onPressed: _doPaste,
                ),
                ActionButton(
                  label: "Convert",
                  isMMText: false,
                  width: screenWidth * 0.4,
                  onPressed: _doConvert,
                ),
              ],
            ),
            verticalHeight24,
          ],
        ),
      ),
    );
  }

  void _showCopyPasteExample() {
    BaseDialog.show(
      context,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            normalText(
              "Viber / Messenger / Telegram တို့မှာဝင်လာသော စာများကို Copy ကူးယူ၍ အောက်ဖော်ပြပါ စာရိုက်ရန်ပေးထားသောနေရာတွင် Paste ချခြင်းဖြင့် လွယ်ကူလျင်မြန်စေမည် ဖြစ်ပါသည်။",
              maxLine: 5,
              fontSize: 13,
              textAlign: TextAlign.center,
            ),
            verticalHeight8,
            normalText("ဥပမာ-", textColor: errorColor, fontSize: 13),
            verticalHeight4,
            normalText(
              twoDCopyPasteExample,
              maxLine: 100,
              fontSize: 13,
              textColor: darkBlue,
            ),
            normalText(
              "စသည်ဖြင့် ရေးပို့ထားသောစာများကို Copy ကူးယူ၍ အောက်တွင်ရှိသော Paste ခလုပ်အားနှိပ်ပါ။\nထို့နောက် Convert အားနှိပ်လိုက်ပါက ထိုးကဏန်းများပေါ်လာပါလိမ့်မည်။",
              fontSize: 13,
              textColor: errorColor,
              maxLine: 5,
            ),
          ],
        ),
      ),
    );
  }
}
