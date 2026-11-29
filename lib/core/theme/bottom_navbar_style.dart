import 'package:shwebo2d_v2/core_exp.dart';

/// One tab of [AppBottomNavBar].
class AppNavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const AppNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

/// Material 3 bottom navigation bar for the main layout.
///
/// Tuned for non-tech-savvy users: labels are always visible, filled vs
/// outlined icons, a clear brand-tinted active pill, and a flat top edge with
/// a subtle border so the bar is easy to recognise.
class AppBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<AppNavItem> items;

  /// Optional wrapper for the unselected icon of a tab (e.g. onboarding
  /// showcase targets). Only the unselected icon is wrapped so a GlobalKey is
  /// never mounted twice.
  final Widget Function(int index, Widget icon)? iconWrapper;

  const AppBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.items,
    this.iconWrapper,
  });

  static const double barHeight = 72;
  static const Color _unselectedColor = Color(0xFF5F5550);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: cardColor,
        border: Border(top: BorderSide(color: cardBorderColor)),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? const IconThemeData(color: primaryColor, size: 26)
                : const IconThemeData(color: _unselectedColor, size: 24),
          ),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 13,
              height: 1.4, // room for Myanmar stacked glyphs
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: states.contains(WidgetState.selected)
                  ? primaryColor
                  : _unselectedColor,
            ),
          ),
          overlayColor: WidgetStatePropertyAll(
            primaryColor.withValues(alpha: 0.08),
          ),
        ),
        child: MediaQuery.withNoTextScaling(
          child: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            height: barHeight,
            elevation: 0,
            backgroundColor: cardColor,
            surfaceTintColor: Colors.transparent,
            shadowColor: Colors.transparent,
            indicatorColor: primaryColor.withValues(alpha: 0.16),
            indicatorShape: const StadiumBorder(),
            destinations: [
              for (var i = 0; i < items.length; i++)
                NavigationDestination(
                  icon:
                      iconWrapper?.call(i, Icon(items[i].icon)) ??
                      Icon(items[i].icon),
                  selectedIcon: Icon(items[i].selectedIcon),
                  label: items[i].label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
