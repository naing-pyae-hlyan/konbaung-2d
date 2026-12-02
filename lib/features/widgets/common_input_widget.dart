import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';

OutlineInputBorder _outlineInputBorder(Color color, {double width = 1}) =>
    OutlineInputBorder(
      borderSide: BorderSide(color: color, width: width),
      borderRadius: const BorderRadius.all(Radius.circular(12)),
    );

class CommonInputWidget extends StatelessWidget {
  const CommonInputWidget({
    super.key,
    required this.controller,
    this.obscureText = false,
    this.textInputType,
    this.textInputAction,
    required this.hintText,
    required this.title,
    this.labelInField = false,
    this.fillColor = cardColor,
    this.maxLines = 1,
    this.minLines,
    this.suffixCallback,
    this.suffixIcon,
    this.suffixIconWidget,
    this.suffixIconColor = primaryColor,
    this.description,
    this.inputFormatters,
    this.descriptionTextColor,
    this.focusNode,
    this.textSize = AppFontSize.body,
    this.textWeight,
    this.textAlign,
    this.textColor,
    this.titleColor = AppTheme.mainTabTextColor,
    this.underLineInputColor,
    this.prefixText,
    this.onChanged,
    this.onFieldSubmitted,
    this.autoFocus = false,
    this.readOnly = false,
  });
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType? textInputType;
  final TextInputAction? textInputAction;
  final String hintText;
  final int maxLines;
  final int? minLines;
  final String? suffixIcon;
  final Widget? suffixIconWidget;
  final Color suffixIconColor;
  final VoidCallback? suffixCallback;
  final String? description;
  final List<TextInputFormatter>? inputFormatters;
  final Color? descriptionTextColor;
  final Color? textColor, titleColor;
  final double? textSize;
  final FontWeight? textWeight;
  final TextAlign? textAlign;
  final String? title;
  final bool labelInField;
  final Color fillColor;
  final Color? underLineInputColor;
  final FocusNode? focusNode;
  final String? prefixText;
  final Function(String)? onChanged;
  final Function(String value)? onFieldSubmitted;
  final bool autoFocus;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final borderColor = underLineInputColor ?? cardBorderColor;
    final inputStyle = TextStyle(
      color: textColor ?? AppTheme.mainTabTextColor,
      fontFamily: AppTheme.fontFamily,
      fontSize: textSize ?? AppFontSize.body,
      fontWeight: textWeight,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!labelInField && title?.isNotEmpty == true) ...[
          headerText(
            title,
            fontSize: AppFontSize.label,
            textColor: titleColor ?? AppTheme.mainTabTextColor,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
          verticalHeight8,
        ],
        TextFormField(
          readOnly: readOnly,
          autofocus: autoFocus,
          onChanged: onChanged,
          onFieldSubmitted: onFieldSubmitted,
          maxLines: maxLines,
          minLines: minLines,
          controller: controller,
          focusNode: focusNode,
          obscureText: obscureText,
          keyboardType: textInputType,
          inputFormatters: inputFormatters,
          textInputAction: textInputAction,
          cursorColor: primaryColor,
          style: inputStyle,
          textAlign: textAlign ?? TextAlign.start,
          decoration: InputDecoration(
            filled: true,
            fillColor: fillColor,
            labelText: labelInField ? title : null,
            floatingLabelBehavior: labelInField
                ? FloatingLabelBehavior.always
                : FloatingLabelBehavior.auto,
            labelStyle: labelInField
                ? const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: AppFontSize.label,
                    fontWeight: FontWeight.w600,
                  )
                : null,
            isDense: true,
            constraints: const BoxConstraints(minHeight: 48),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            border: _outlineInputBorder(borderColor),
            enabledBorder: _outlineInputBorder(borderColor),
            disabledBorder: _outlineInputBorder(borderColor),
            focusedBorder: _outlineInputBorder(primaryColor, width: 2),
            errorBorder: _outlineInputBorder(scheme.error),
            focusedErrorBorder: _outlineInputBorder(scheme.error, width: 2),
            error: description == null
                ? null
                : normalText(
                    description,
                    fontSize: AppFontSize.caption,
                    textColor: descriptionTextColor ?? scheme.error,
                    fontFamily: AppTheme.fontFamily,
                    maxLine: null,
                    textScaler: null,
                  ),
            hintText: hintText,
            hintMaxLines: maxLines,
            hintStyle: inputStyle.copyWith(color: scheme.onSurfaceVariant),
            prefixText: prefixText,
            prefixStyle: inputStyle,
            suffixIcon:
                suffixIconWidget ??
                (suffixIcon == null
                    ? null
                    : IconButton(
                        onPressed: suffixCallback,
                        icon: ImageIcon(
                          AssetImage(suffixIcon!),
                          color: suffixIconColor,
                        ),
                      )),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 48,
              minHeight: 48,
            ),
          ),
        ),
      ],
    );
  }
}

class CommonPasswordInputWidget extends StatefulWidget {
  final TextEditingController controller;

  const CommonPasswordInputWidget({
    required this.title,
    required this.controller,
    this.description,
    this.descriptionTextColor,
    this.titleColor = AppTheme.mainTabTextColor,
    this.underlineInputColor,
    this.textColor,
    this.hintText,
    this.focusNode,
    this.textInputAction,
    this.onChanged,
    this.onFieldSubmitted,
    this.suffixIconColor,
    this.autoFocus = false,
    super.key,
  });

  final String? description;
  final Color? titleColor;
  final Color? descriptionTextColor;
  final Color? textColor;
  final Color? suffixIconColor;
  final Color? underlineInputColor;
  final String? hintText;
  final String? title;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final Function(String)? onChanged;
  final Function(String value)? onFieldSubmitted;
  final bool autoFocus;

  @override
  State<CommonPasswordInputWidget> createState() =>
      _CommonPasswordInputWidgetState();
}

class _CommonPasswordInputWidgetState extends State<CommonPasswordInputWidget> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return CommonInputWidget(
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      title: widget.title,
      titleColor: widget.titleColor,
      autoFocus: widget.autoFocus,
      textColor: widget.textColor,
      controller: widget.controller,
      obscureText: _obscureText,
      description: widget.description,
      focusNode: widget.focusNode,
      textInputAction: widget.textInputAction,
      descriptionTextColor: widget.descriptionTextColor,
      underLineInputColor: widget.underlineInputColor,
      suffixIconWidget: IconButton(
        tooltip: _obscureText
            ? 'လျှို့ဝှက်နံပါတ် ပြမည်'
            : 'လျှို့ဝှက်နံပါတ် ဖျောက်မည်',
        style: IconButton.styleFrom(
          foregroundColor: widget.suffixIconColor ?? primaryColor,
          minimumSize: const Size.square(48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        icon: Icon(
          _obscureText
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      ),
      hintText: widget.hintText ?? 'Password',
      maxLines: 1,
    );
  }
}
