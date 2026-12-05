import 'package:flutter/material.dart';
import 'package:soloforte/core/theme/app_text_styles.dart';
import 'package:soloforte/core/theme/app_theme.dart';
import 'package:soloforte/core/theme/app_theme_palette.dart';

class AppBottomTabItem {
  const AppBottomTabItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Tab bar principal: flutuante, com ícone e rótulo para o caminho ficar visível.
class AppBottomTabBar extends StatelessWidget {
  const AppBottomTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AppBottomTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return SafeArea(
      minimum: EdgeInsets.fromLTRB(
        AppDimens.xxl,
        0,
        AppDimens.xxl,
        bottomInset > 0 ? AppDimens.sm : AppDimens.lg,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.cardStrong,
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          border: Border.all(
            color: palette.isDark ? palette.borderStrong : Colors.transparent,
            width: 0.5,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.shadow.withValues(alpha: palette.isDark ? 1 : 0.9),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
            if (!palette.isDark)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: SizedBox(
          height: AppDimens.bottomTabBarHeight,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var index = 0; index < items.length; index++)
                Expanded(
                  child: _AppBottomTabButton(
                    item: items[index],
                    selected: currentIndex == index,
                    onTap: () => onTap(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppBottomTabButton extends StatelessWidget {
  const _AppBottomTabButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppBottomTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final color = selected ? palette.accent : palette.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: Tooltip(
        message: item.label,
        child: InkResponse(
          onTap: onTap,
          radius: 28,
          containedInkWell: false,
          child: SizedBox(
            height: AppDimens.bottomTabBarHeight,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: AppMotion.press,
                  curve: Curves.easeOut,
                  width: 36,
                  height: 28,
                  decoration: BoxDecoration(
                    color: selected
                        ? palette.accent.withValues(
                            alpha: palette.isDark ? 0.18 : 0.10,
                          )
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                  ),
                  child: AnimatedSwitcher(
                    duration: AppMotion.press,
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    child: Icon(
                      selected ? item.selectedIcon : item.icon,
                      key: ValueKey('${item.label}-$selected'),
                      color: color,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
