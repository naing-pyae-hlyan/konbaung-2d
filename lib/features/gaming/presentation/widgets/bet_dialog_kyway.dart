import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_state.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/widgets/keyboard_input.dart';

import '../../../../core_exp.dart';

class BetKywayDialog {
  static void show(
    BuildContext context, {
    required KeyboardCubitEnum kbEnum,
    required Function(BetModelGroup) onPressedKhway,
  }) {
    final khwayTxtCtrl = TextEditingController();
    final amountTxtCtrl = TextEditingController();
    final khwayFn = FocusNode();
    final amountFn = FocusNode();
    final keyboardCubit = context.read<KeyboardCubit>();
    khwayFn.requestFocus();
    keyboardCubit.resetErrorMessage();
    String desc;
    String err;
    int limit = 2;
    if (kbEnum == KeyboardCubitEnum.TWO) {
      desc =
          "အနည်းဆုံး ဂဏန်း ၃လုံးဖြစ်ရပါမည်။\nနံပါတ်တူဂဏန်းတွေလက်မခံပါ။\nဥပမာ (121...., 112....)";
      err = "ခွေမည့်ဂဏန်းထည့်ပါ အနည်းဆုံး ဂဏန်း ၃လုံး";
      limit = 2;
    } else {
      desc =
          "အနည်းဆုံး ဂဏန်း ၄လုံးဖြစ်ရပါမည်။\nနံပါတ်တူဂဏန်းတွေလက်မခံပါ။\nဥပမာ (1213...., 1123....)";
      err = "ခွေမည့်ဂဏန်းထည့်ပါ အနည်းဆုံး ဂဏန်း ၄လုံး";
      limit = 3;
    }
    BaseInputDialog.show(
      context,
      title: "ခွေ",
      description: desc,
      actionButtonLabel: "ခွေမည်",
      onTapActionButtonNeedPop: false,
      onTapActionButton: () {
        final khway = khwayTxtCtrl.text.trim();
        if (khway.length <= limit) {
          keyboardCubit.customEmit(KeyboardFail(err: simpleError(-101, err)));
          khwayFn.requestFocus();
          return;
        }
        if (containSameValueAtString(khway)) {
          keyboardCubit.customEmit(
            KeyboardFail(err: simpleError(-101, "တူညီသောဂဏန်းများထည့်၍မရပါ")),
          );
          khwayFn.requestFocus();
          return;
        }
        final amount = amountTxtCtrl.text.trim();
        if (amount.isEmpty || (parseInt(amount) < atLeaseBetAmt)) {
          keyboardCubit.customEmit(
            KeyboardFail(
              err: simpleError(-102, "$atLeaseBetAmtBurmese အနည်းဆုံး"),
            ),
          );
          amountFn.requestFocus();
          return;
        }

        /// 1,2,3,4,5
        // 12,13,14,15,21,23,24,25,31,32,34,35,41,42,43,45,51,52,53,54
        List<BetModel> toBetList = [];

        if (kbEnum == KeyboardCubitEnum.TWO) {
          // Iterable.characters ကို သုံးရင် String ဖြစ်ဖြစ် List ဖြစ်ဖြစ် ပိုအဆင်ပြေတယ်
          for (final char1 in khway.characters) {
            for (final char2 in khway.characters) {
              if (char1 != char2) {
                toBetList.add(
                  BetModel(
                    bet: '$char1$char2',
                    isSelected: true,
                    amount: parseInt(amount),
                  ),
                );
              }
            }
          }
        } else {
          // khway = "12345"
          for (final char1 in khway.characters) {
            for (final char2 in khway.characters) {
              for (final char3 in khway.characters) {
                if (char1 != char2 && char1 != char3 && char2 != char3) {
                  toBetList.add(
                    BetModel(
                      bet: '$char1$char2$char3',
                      isSelected: true,
                      amount: parseInt(amount),
                    ),
                  );
                }
              }
            }
          }
        }

        if (toBetList.isNotEmpty) {
          onPressedKhway(
            BetModelGroup(
              name: "$khway ခွေ",
              gAmount: amount,
              betList: toBetList,
            ),
          );
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          KeyboardInputField(
            controller: khwayTxtCtrl,
            fn: khwayFn,
            errorCode: -101,
            title: 'ခွေဂဏန်းများ',
            hintText: "ငွေပမာဏ",
            inputFormatters: [
              LengthLimitingTextInputFormatter(10),
              FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
            ],
            textInputAction: TextInputAction.next,
            readOnly: false,
          ),
          verticalHeight8,
          KeyboardInputField(
            controller: amountTxtCtrl,
            fn: amountFn,
            errorCode: -102,
            title: 'ပမာဏ',
            hintText: "$atLeaseBetAmtBurmese အနည်းဆုံး",
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
            ],
            textInputAction: TextInputAction.done,
            readOnly: false,
          ),
        ],
      ),
    );
  }
}
