import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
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
    context.read<KeyboardCubit>().resetErrorMessage();
    if (amount != null) controller.text = amount;
    BaseInputDialog.show(
      context,
      title: "($title)",
      description: "ထိုးကြေး ပြင်ဆင်ရန်",
      onTapActionButtonNeedPop: false,
      actionButtonLabel: "ကောင်းပြီ",
      onTapActionButton: () {
        final newAmt = controller.text;

        if ('$title'.contains("R") && newAmt.contains("/")) {
          final amounts = newAmt.split("/");
          if (amounts.length != 2) {
            context.read<KeyboardCubit>().customEmit(_submitErrorState());
            return;
          }
          if (parseInt(amounts[0]) < atLeaseBetAmt ||
              parseInt(amounts[1]) < atLeaseBetAmt) {
            context.read<KeyboardCubit>().customEmit(_submitErrorState());
            return;
          }
        } else if (parseInt(newAmt) < atLeaseBetAmt) {
          context.read<KeyboardCubit>().customEmit(_submitErrorState());
          return;
        }
        onUpdated(newAmt);
        context.pop();
      },
      child: KeyboardInputField(
        controller: controller,
        fn: fn,
        errorCode: -100,
        hintText: "ထိုးကြေး",
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9/]'))],
        textInputAction: TextInputAction.done,
        readOnly: false,
      ),
    );
  }

  static KeyboardState _submitErrorState() {
    return KeyboardFail(
      err: simpleError(
        -100,
        "ထိုးကြေး အနည်းဆုံး $atLeaseBetAmtBurmese ဖြစ်ရပါမည်။",
      ),
    );
  }
}
