import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';

OutlineInputBorder _outlineInputBorder(Color? color) => OutlineInputBorder(
  borderSide: BorderSide(color: color ?? darkBlue),
  borderRadius: BorderRadius.circular(defaultRadius),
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
    this.maxLines = 1,
    this.suffixCallback,
    this.suffixIcon,
    this.suffixIconWidget,
    this.suffixIconColor = Colors.black87,
    this.description,
    this.inputFormatters,
    this.descriptionTextColor,
    this.focusNode,
    this.textSize = 14.0,
    this.textWeight,
    this.textAlign,
    this.textColor,
    this.titleColor = Colors.black87,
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
  final Color? underLineInputColor;
  final FocusNode? focusNode;
  final String? prefixText;
  final Function(String)? onChanged;
  final Function(String value)? onFieldSubmitted;
  final bool autoFocus;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (title?.isNotEmpty == true) ...[
          headerText(
            title,
            fontSize: textSize!,
            textColor: titleColor ?? descriptionColor,
          ),
          verticalHeight8,
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                readOnly: readOnly,
                autofocus: autoFocus,
                onChanged: onChanged,
                onFieldSubmitted: onFieldSubmitted,
                maxLines: maxLines,
                controller: controller,
                focusNode: focusNode,
                obscureText: obscureText,
                keyboardType: textInputType,
                inputFormatters: inputFormatters,
                textInputAction: textInputAction,
                style: TextStyle(
                  color: textColor,
                  fontSize: textSize,
                  fontWeight: textWeight,
                ),
                textAlign: textAlign ?? TextAlign.start,
                decoration: InputDecoration(
                  errorText: description,
                  errorMaxLines: 3,
                  errorStyle: TextStyle(
                    color: descriptionTextColor ?? errorColor,
                    fontSize: 12,
                  ),
                  isDense: true,
                  border: _outlineInputBorder(underLineInputColor),
                  focusedBorder: _outlineInputBorder(underLineInputColor),
                  errorBorder: _outlineInputBorder(errorColor),
                  enabledBorder: _outlineInputBorder(underLineInputColor),
                  disabledBorder: _outlineInputBorder(underLineInputColor),
                  focusedErrorBorder: _outlineInputBorder(underLineInputColor),
                  hintText: hintText,
                  hintStyle: TextStyle(
                    fontSize: textSize,
                    color: descriptionColor,
                  ),
                  prefixText: prefixText,
                  prefixStyle: const TextStyle(color: Colors.black87),
                  suffixIcon:
                      suffixIconWidget ??
                      (suffixIcon != null
                          ? IconButton(
                              onPressed: suffixCallback,
                              icon: ImageIcon(
                                AssetImage(suffixIcon!),
                                color: suffixIconColor,
                              ),
                            )
                          : null),
                  suffixIconConstraints: BoxConstraints.loose(
                    Size.fromHeight(32),
                  ),
                ),
              ),
            ),
          ],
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
    this.titleColor = Colors.black87,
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
      title: widget.title!,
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
        icon: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          color: widget.suffixIconColor ?? Colors.black87,
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      ),
      // suffixIcon:
      //     'assets/icons/' + (_obscureText ? 'eye_close.png' : 'eye_open.png'),
      suffixIconColor: widget.suffixIconColor ?? Colors.black87,
      suffixCallback: () {
        setState(() {
          _obscureText = !_obscureText;
        });
      },
      hintText: widget.hintText ?? 'Password',
      maxLines: 1,
    );
  }
}
