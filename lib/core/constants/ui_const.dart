import 'package:flutter/material.dart';

const emptyUI = SizedBox.shrink();

abstract final class AppSpacing {
  static const double xSmall = 4;
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
}

const double defaultPadding = AppSpacing.large;
const appPagePadding = EdgeInsets.fromLTRB(
  defaultPadding,
  defaultPadding,
  defaultPadding,
  24,
);
const double defaultMaxWidth = 600.0;
const double defaultRadius = 8.0;
const double defaultHeaderIconSize = 64;
const double defaultIconSize = 28;

const verticalHeight2 = SizedBox(height: 2.0);
const verticalHeight4 = SizedBox(height: AppSpacing.xSmall);
const verticalHeight6 = SizedBox(height: 6.0);
const verticalHeight8 = SizedBox(height: AppSpacing.small);
const verticalHeight10 = SizedBox(height: 10.0);
const verticalHeight12 = SizedBox(height: AppSpacing.medium);
const verticalHeight14 = SizedBox(height: 14.0);
const verticalHeight16 = SizedBox(height: AppSpacing.large);
const verticalHeight18 = SizedBox(height: 18.0);
const verticalHeight20 = SizedBox(height: 20.0);
const verticalHeight24 = SizedBox(height: 24);
const verticalHeight32 = SizedBox(height: 32.0);
const verticalHeight48 = SizedBox(height: 48.0);
const verticalHeight64 = SizedBox(height: 64.0);

const horizontalWidth2 = SizedBox(width: 2.0);
const horizontalWidth4 = SizedBox(width: AppSpacing.xSmall);
const horizontalWidth6 = SizedBox(width: 6.0);
const horizontalWidth8 = SizedBox(width: AppSpacing.small);
const horizontalWidth10 = SizedBox(width: 10.0);
const horizontalWidth12 = SizedBox(width: AppSpacing.medium);
const horizontalWidth14 = SizedBox(width: 14.0);
const horizontalWidth16 = SizedBox(width: AppSpacing.large);
const horizontalWidth18 = SizedBox(width: 18.0);
const horizontalWidth20 = SizedBox(width: 20.0);
const horizontalWidth24 = SizedBox(width: 24.0);
const horizontalWidth32 = SizedBox(width: 32.0);
const horizontalWidth48 = SizedBox(width: 48.0);
const horizontalWidth64 = SizedBox(width: 64.0);
