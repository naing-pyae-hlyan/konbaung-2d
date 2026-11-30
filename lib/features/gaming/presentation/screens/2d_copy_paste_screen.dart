import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/ai_model_2d.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/ai_2d_repository.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';

class CopyPasteScreen2D extends StatefulWidget {
  const CopyPasteScreen2D({super.key});

  @override
  State<CopyPasteScreen2D> createState() => _CopyPasteScreen2DState();
}

class _CopyPasteScreen2DState extends State<CopyPasteScreen2D> {
  final _controller = TextEditingController();
  String? _clipboardError;
  String? _inputError;
  bool _readingClipboard = false;

  Future<void> _doPaste() async {
    if (_readingClipboard) return;
    final before = _controller.text;
    setState(() {
      _readingClipboard = true;
      _clipboardError = null;
    });
    try {
      final value = await pasteFromClipBoard();
      if (!mounted || _controller.text != before) return;
      if (value.trim().isEmpty) {
        setState(() => _clipboardError = 'ကူးထားသည့်စာ မရှိသေးပါ။');
      } else {
        _replaceText(value);
      }
    } on PlatformException {
      if (mounted) {
        setState(() => _clipboardError = 'ကူးထားသည့်စာကို ရယူ၍မရပါ။');
      }
    } finally {
      if (mounted) setState(() => _readingClipboard = false);
    }
  }

  void _replaceText(String value) {
    _controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    _clearErrors();
  }

  void _clearErrors() {
    if (_clipboardError == null && _inputError == null) return;
    setState(() {
      _clipboardError = null;
      _inputError = null;
    });
  }

  void _doConvert() {
    final result = Ai2D.calculate(_controller.text);
    switch (result.aiEnum) {
      case AiEnum.success when result.betList.isNotEmpty:
        context.read<BetUICubit>().insertMultiple2D(result.betList);
        context.pop();
      case AiEnum.success:
      case AiEnum.empty:
        setState(() => _inputError = 'ထည့်မည့် ထိုးစာရင်းကို အရင်ရိုက်ထည့်ပါ။');
      case AiEnum.invalid:
        final line = result.errorCode;
        final message = result.errorMsg?.trim();
        setState(() {
          _inputError = [
            if (line != null) 'စာကြောင်း $line ကို စစ်ဆေးပါ။',
            if (message?.isNotEmpty == true) message!,
            if (line == null && message?.isNotEmpty != true)
              'ထိုးစာရင်းပုံစံကို ပြန်စစ်ပါ။',
          ].join('\n');
        });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.mainTab;
    final scheme = theme.colorScheme;
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: appPageBar(
          context,
          title: '2D Copy & Paste',
          actions: [
            IconButton(
              onPressed: _showCopyPasteExample,
              style: appPageActionStyle,
              tooltip: 'ထိုးစာရင်း နမူနာကြည့်ရန်',
              icon: const Icon(Icons.help_outline_rounded),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: appPagePadding,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: _readingClipboard ? null : _doPaste,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: primaryTonalColor,
                      ),
                      icon: const Icon(Icons.content_paste_rounded),
                      label: headerText(
                        'ကူးထားသည့်စာ ထည့်မည်',
                        fontSize: AppFontSize.label,
                        textColor: _readingClipboard
                            ? scheme.onSurfaceVariant
                            : scheme.primary,
                        fontFamily: AppTheme.fontFamily,
                        maxLine: null,
                        textScaler: null,
                      ),
                    ),
                    if (_clipboardError case final error?) ...[
                      verticalHeight8,
                      _errorMessage(error, scheme),
                    ],
                    verticalHeight16,
                    CommonInputWidget(
                      controller: _controller,
                      hintText: 'ဥပမာ 12=500',
                      title: '2D ထိုးစာရင်း',
                      maxLines: 6,
                      textInputType: TextInputType.multiline,
                      onChanged: (_) => _clearErrors(),
                    ),
                    verticalHeight8,
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _editorAction(
                          'ဘယ်ဘက်ညှိမည်',
                          Icons.format_align_left_rounded,
                          () => _replaceText(
                            Ai2D.formatAlignLeft(_controller.text),
                          ),
                        ),
                        _editorAction(
                          'စာဖျက်မည်',
                          Icons.delete_outline_rounded,
                          () => _replaceText(''),
                        ),
                      ],
                    ),
                    if (_inputError case final error?) ...[
                      verticalHeight8,
                      _errorMessage(error, scheme),
                    ],
                    verticalHeight16,
                    AppFormSubmitButton(
                      label: 'ထိုးစာရင်းထဲ ထည့်မည်',
                      onPressed: _doConvert,
                      loading: _readingClipboard,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _errorMessage(String text, ColorScheme scheme) => Semantics(
    liveRegion: true,
    child: normalText(
      text,
      fontSize: AppFontSize.body,
      textColor: scheme.error,
      fontFamily: AppTheme.fontFamily,
      maxLine: null,
      textScaler: null,
    ),
  );

  Widget _editorAction(String label, IconData icon, VoidCallback onPressed) =>
      TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        icon: Icon(icon),
        label: headerText(
          label,
          fontSize: AppFontSize.label,
          textColor: primaryColor,
          fontFamily: AppTheme.fontFamily,
          maxLine: null,
          textScaler: null,
        ),
      );

  void _showCopyPasteExample() {
    final theme = AppTheme.mainTab;
    final scheme = theme.colorScheme;
    showDialog<void>(
      context: context,
      builder: (context) => Theme(
        data: theme,
        child: AlertDialog(
          scrollable: true,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: defaultPadding,
            vertical: 24,
          ),
          title: headerText(
            'ထိုးစာရင်း နမူနာ',
            fontSize: AppFontSize.heading,
            textColor: scheme.onSurface,
            fontFamily: AppTheme.fontFamily,
            maxLine: null,
            textScaler: null,
          ),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              normalText(
                'ကူးထားသည့်စာကို ထည့်ပြီး စာရင်းကို စစ်ပါ။ ပြီးရင် ထိုးစာရင်းထဲ ထည့်မည် ကို နှိပ်ပါ။',
                fontSize: AppFontSize.body,
                textColor: scheme.onSurfaceVariant,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
              verticalHeight12,
              DecoratedBox(
                decoration: BoxDecoration(
                  color: infoSurfaceColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: normalText(
                    twoDCopyPasteExample,
                    fontSize: AppFontSize.body,
                    textColor: onInfoSurfaceColor,
                    fontFamily: AppTheme.fontFamily,
                    maxLine: null,
                    textScaler: null,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: headerText(
                'ပိတ်မည်',
                fontSize: AppFontSize.label,
                textColor: scheme.primary,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
