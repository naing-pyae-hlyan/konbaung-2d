import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/core_exp.dart';

class QuickSelectLayout extends StatelessWidget {
  const QuickSelectLayout({
    super.key,
    required this.pageTitle,
    required this.heading,
    required this.sections,
    required this.controller,
    required this.amountFocus,
    required this.selectedCount,
    required this.selectionLabel,
    required this.emptySelectionLabel,
    required this.error,
    required this.onAmountChanged,
    required this.onSubmit,
  });

  final String pageTitle;
  final String heading;
  final List<QuickSelectSection> sections;
  final TextEditingController controller;
  final FocusNode amountFocus;
  final int selectedCount;
  final String selectionLabel;
  final String emptySelectionLabel;
  final String? error;
  final ValueChanged<String> onAmountChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.mainTab;
    final scheme = theme.colorScheme;
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: appBalancePageBar(context, fallbackTitle: pageTitle),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Keep the amount and action together when the keyboard or text
              // scaling leaves less room. The form can scroll independently.
              final listPreview = math.min(80.0, constraints.maxHeight / 4);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ListView(
                      padding: appPagePadding,
                      children: [
                        Semantics(
                          header: true,
                          child: headerText(
                            heading,
                            fontSize: AppFontSize.heading,
                            textColor: scheme.onSurface,
                            fontFamily: AppTheme.fontFamily,
                            maxLine: null,
                            textScaler: null,
                          ),
                        ),
                        for (final section in sections) ...[
                          verticalHeight12,
                          section,
                        ],
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight - listPreview,
                    ),
                    child: _buildEntryForm(scheme),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEntryForm(ColorScheme scheme) {
    final hasSelection = selectedCount > 0;
    return Material(
      color: cardColor,
      elevation: 2,
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.small,
          children: [
            Semantics(
              liveRegion: true,
              child: headerText(
                hasSelection ? selectionLabel : error ?? emptySelectionLabel,
                fontSize: AppFontSize.label,
                textColor: hasSelection
                    ? scheme.primary
                    : error != null
                    ? scheme.error
                    : scheme.onSurfaceVariant,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            ),
            CommonInputWidget(
              controller: controller,
              focusNode: amountFocus,
              title: 'တစ်ကွက် ထိုးကြေး',
              hintText: 'ဥပမာ 500',
              description: hasSelection ? error : null,
              textInputType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
              ],
              onChanged: onAmountChanged,
            ),
            AppFormSubmitButton(
              label: 'ထိုးစာရင်းထဲ ထည့်မည်',
              onPressed: onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}

class QuickSelectSection extends StatelessWidget {
  const QuickSelectSection({
    super.key,
    required this.title,
    required this.choices,
    required this.onSelected,
  });

  final String title;
  final List<({String? label, bool selected})> choices;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.small,
          children: [
            Semantics(
              header: true,
              child: headerText(
                title,
                fontSize: AppFontSize.heading,
                textColor: scheme.onSurface,
                fontFamily: AppTheme.fontFamily,
                maxLine: null,
                textScaler: null,
              ),
            ),
            Wrap(
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.xSmall,
              children: [
                for (final (index, choice) in choices.indexed)
                  _buildChoice(scheme, choice, () => onSelected(index)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChoice(
    ColorScheme scheme,
    ({String? label, bool selected}) choice,
    VoidCallback toggle,
  ) {
    final selected = choice.selected;
    return FilterChip(
      label: headerText(
        choice.label,
        fontSize: AppFontSize.label,
        textColor: selected ? scheme.primary : scheme.onSurface,
        fontFamily: AppTheme.fontFamily,
        maxLine: null,
        textScaler: null,
      ),
      selected: selected,
      onSelected: (_) => toggle(),
      checkmarkColor: scheme.primary,
      selectedColor: primaryTonalColor,
      side: BorderSide(color: selected ? scheme.primary : scheme.outline),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.medium,
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
