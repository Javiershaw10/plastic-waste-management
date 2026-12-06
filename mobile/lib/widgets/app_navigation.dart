import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_components.dart';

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
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: Container(
          key: const ValueKey('mobile-navigation'),
          height: 68,
          decoration: BoxDecoration(
            color: AppColors.cream,
            border: Border.all(color: AppColors.border, width: 2),
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: List.generate(_navigationItems.length, (index) {
              final item = _navigationItems[index];
              final selected = selectedIndex == index;
              return Expanded(
                child: Semantics(
                  button: true,
                  label: item.label,
                  child: InkWell(
                    key: ValueKey('nav-${item.label.toLowerCase()}'),
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => onSelected(index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 3,
                        vertical: 6,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 42,
                            height: 30,
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.leaf
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            child: Icon(
                              item.icon,
                              size: 20,
                              color: selected
                                  ? AppColors.cream
                                  : AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: bodyStyle(
                              size: 11,
                              weight: FontWeight.w800,
                              color: selected
                                  ? AppColors.leafDark
                                  : AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class DesktopSidebar extends StatelessWidget {
  const DesktopSidebar({
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 0, 16),
      child: Container(
        key: const ValueKey('desktop-sidebar'),
        width: 232,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.cream,
          border: Border.all(color: AppColors.border, width: 2),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadows.card,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.leaf,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.recycling_rounded,
                              color: AppColors.cream,
                              size: 23,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              'PlastikScan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: displayStyle(
                                size: 22,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      for (
                        var index = 0;
                        index < _navigationItems.length;
                        index++
                      )
                        _SidebarItem(
                          index: index,
                          selected: selectedIndex == index,
                          onSelected: onSelected,
                        ),
                      const Spacer(),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                        decoration: BoxDecoration(
                          color: AppColors.mint,
                          border: Border.all(
                            color: AppColors.leaf.withAlpha(90),
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: Column(
                          children: [
                            const BottleMascot(
                              size: 68,
                              pose: PlikoPose.wave,
                              onGreen: false,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Hai, aku Pliko!',
                              style: displayStyle(
                                size: 16,
                                weight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Tanpa login. Gambar tidak disimpan.',
                              textAlign: TextAlign.center,
                              style: bodyStyle(
                                size: 11,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.index,
    required this.selected,
    required this.onSelected,
  });

  final int index;
  final bool selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final item = _navigationItems[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected ? AppColors.leaf : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: InkWell(
          key: ValueKey('nav-${item.label.toLowerCase()}'),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          hoverColor: selected ? null : AppColors.mint,
          onTap: () => onSelected(index),
          child: SizedBox(
            height: 44,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Icon(
                    item.icon,
                    size: 20,
                    color: selected ? AppColors.cream : AppColors.muted,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: bodyStyle(
                        size: 15,
                        weight: FontWeight.w700,
                        color: selected ? AppColors.cream : AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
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
    final width = MediaQuery.sizeOf(context).width;
    final compact = width <= 700;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.leaf,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.recycling_rounded,
              color: AppColors.cream,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              'Plastik Scan',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: displayStyle(
                size: compact ? 19 : 22,
                weight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            key: const ValueKey('tablet-navigation'),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.cream,
              border: Border.all(color: AppColors.border, width: 2),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: AppShadows.card,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(_navigationItems.length, (index) {
                final item = _navigationItems[index];
                final selected = selectedIndex == index;
                return Semantics(
                  button: true,
                  label: item.label,
                  child: Tooltip(
                    message: item.label,
                    child: InkWell(
                      key: ValueKey('nav-${item.label.toLowerCase()}'),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      onTap: () => onSelected(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 11 : 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.leaf : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              item.icon,
                              size: 18,
                              color: selected
                                  ? AppColors.cream
                                  : AppColors.muted,
                            ),
                            if (!compact) ...[
                              const SizedBox(width: 6),
                              Text(
                                item.label,
                                style: bodyStyle(
                                  size: 13,
                                  weight: FontWeight.w800,
                                  color: selected
                                      ? AppColors.cream
                                      : AppColors.muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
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
