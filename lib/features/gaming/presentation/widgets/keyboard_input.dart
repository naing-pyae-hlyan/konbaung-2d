import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_state.dart';

class KeyboardInputField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode fn;
  final double? width;
  final String? title;
  final String? hintText;
  final int? errorCode;
  final bool readOnly;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? textInputType;
  final TextInputAction? textInputAction;
  const KeyboardInputField({
    super.key,
    required this.controller,
    required this.fn,
    this.width,
    this.title,
    this.hintText,
    this.errorCode,
    this.readOnly = true,
    this.inputFormatters,
    this.textInputType,
    this.textInputAction,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonInputWidget(
            controller: controller,
            focusNode: fn,
            hintText: hintText ?? "",
            underLineInputColor: primaryColor,
            readOnly: readOnly,
            title: title,
            textWeight: FontWeight.w700,
            textSize: 16,
            textAlign: TextAlign.center,
            inputFormatters: inputFormatters,
            textInputType: textInputType ?? TextInputType.number,
            textInputAction: textInputAction ?? TextInputAction.done,
          ),
          BlocBuilder<KeyboardCubit, KeyboardState>(
            buildWhen: (previous, current) =>
                (current is KeyboardFail || current is KeyboardErrorRestart),
            builder: (_, state) {
              if (state is KeyboardFail) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(2, 6, 2, 0),
                  child: normalText(
                    (state.err?.code == errorCode) ? state.err?.message : "",
                    fontSize: 13,
                    textColor: errorColor,
                  ),
                );
              }
              return emptyUI;
            },
          ),
        ],
      ),
    );
  }
}
