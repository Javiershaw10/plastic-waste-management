import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

const _navigationItems = [
  (label: 'Home', icon: Icons.home_rounded),
  (label: 'Scan', icon: Icons.center_focus_strong_rounded),
  (label: 'Result', icon: Icons.fact_check_rounded),
  (label: 'Learn', icon: Icons.menu_book_rounded),
];

class MobileNavigation extends StatelessWidget {
  const MobileNavigation({
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 5, 16, 12),
        child: _NavigationCapsule(
          selectedIndex: selectedIndex,
          onSelected: onSelected,
        ),
      ),
    );
  }
}

class DesktopHeader extends StatelessWidget {
  const DesktopHeader({
    required this.title,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final String? title;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(48, 24, 48, 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.leaf,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.eco_rounded, color: AppColors.lime),
          ),
          const SizedBox(width: 8),
          Text(
            'Plastik Scan',
            style: displayStyle(
              size: 22,
              weight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: title == null
                ? const SizedBox.shrink()
                : Text(
                    title!,
                    overflow: TextOverflow.ellipsis,
                    style: displayStyle(size: 26, weight: FontWeight.w800),
                  ),
          ),
          Container(
            key: const ValueKey('desktop-navigation'),
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(_navigationItems.length, (index) {
                final item = _navigationItems[index];
                final selected = selectedIndex == index;
                return InkWell(
                  key: ValueKey('nav-${item.label.toLowerCase()}'),
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => onSelected(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.mint : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          item.icon,
                          size: 19,
                          color: selected ? AppColors.leaf : AppColors.muted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item.label,
                          style: bodyStyle(
                            size: 13,
                            weight: FontWeight.w800,
                            color: selected
                                ? AppColors.leafDark
                                : AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationCapsule extends StatelessWidget {
  const _NavigationCapsule({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x331F6E37),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: List.generate(_navigationItems.length, (index) {
          final item = _navigationItems[index];
          final selected = index == selectedIndex;
          if (index == 1) {
            return Expanded(
              child: Semantics(
                button: true,
                label: 'Scan',
                child: InkWell(
                  key: const ValueKey('nav-scan'),
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => onSelected(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColors.leaf,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.mint, width: 3),
                        ),
                        child: Icon(item.icon, color: AppColors.cream),
                      ),
                      Text(
                        item.label,
                        style: bodyStyle(
                          size: 12,
                          weight: FontWeight.w700,
                          color: selected
                              ? AppColors.leafDark
                              : AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          return Expanded(
            child: Semantics(
              button: true,
              label: item.label,
              child: InkWell(
                key: ValueKey('nav-${item.label.toLowerCase()}'),
                borderRadius: BorderRadius.circular(999),
                onTap: () => onSelected(index),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      item.icon,
                      size: 23,
                      color: selected ? AppColors.leaf : AppColors.muted,
                    ),
                    Text(
                      item.label,
                      style: bodyStyle(
                        size: 12,
                        weight: FontWeight.w700,
                        color: selected ? AppColors.leaf : AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class TabletNavigation extends StatelessWidget {
  const TabletNavigation({
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 10),
      child: Row(
        children: [
          Text(
            'Plastik Scan',
            style: displayStyle(
              size: 24,
              weight: FontWeight.w800,
              color: AppColors.leafDark,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(_navigationItems.length, (index) {
                final item = _navigationItems[index];
                final selected = selectedIndex == index;
                return InkWell(
                  key: ValueKey('nav-${item.label.toLowerCase()}'),
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => onSelected(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.mint : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          item.icon,
                          size: 19,
                          color: selected ? AppColors.leaf : AppColors.muted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item.label,
                          style: bodyStyle(
                            size: 13,
                            weight: FontWeight.w800,
                            color: selected
                                ? AppColors.leafDark
                                : AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
