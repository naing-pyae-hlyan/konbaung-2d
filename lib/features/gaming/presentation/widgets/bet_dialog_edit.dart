import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit_2d.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_input.dart';

import '../../../../core_exp.dart';

class BetEditDialog {
  static void show(
    BuildContext context, {

    required String? title,
    required String? amount,
    required Function(String newAmount) onUpdated,
  }) {
    final controller = TextEditingController();
    final fn = FocusNode();
    fn.requestFocus();
    context.read<KeyboardCubit2D>().resetErrorMessage();
    if (amount != null) controller.text = amount;
    BaseInputDialog.show(
      context,
      title: "($title)",
      description: "ငွေပမာဏ ပြင်ဆင်ရန်",
      onTapActionButtonNeedPop: false,
      actionButtonLabel: "ကောင်းပြီ",
      onTapActionButton: () {
        final newAmt = controller.text;
        if (parseInt(newAmt) < atLeaseBetAmt) {
          context.read<KeyboardCubit2D>().customEmit(
            KeyboardFail(
              err: simpleError(
                -100,
                "ငွေပမာဏ အနည်းဆုံး $atLeaseBetAmtBurmese ဖြစ်ရပါမည်။",
              ),
            ),
          );
          return;
        }
        onUpdated(controller.text);
        context.pop();
      },
      child: KeyboardInputField(
        controller: controller,
        fn: fn,
        errorCode: -100,
        hintText: "ငွေပမာဏ",
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9/]'))],
        textInputAction: TextInputAction.done,
        readOnly: false,
      ),
    );
  }
}
