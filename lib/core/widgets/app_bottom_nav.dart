import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Reusable bottom navigation bar matching the Soft Pop Minimalist reference.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onIndexSelected;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onIndexSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: Center(
                child: _buildNavItem(
                  index: 0,
                  icon: Icons.home_rounded,
                  label: 'Home',
                  key: const Key('home_nav_home'),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: _buildNavItem(
                  index: 1,
                  icon: Icons.bar_chart_rounded,
                  label: 'Progress',
                  key: const Key('home_nav_progress'),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: _buildNavItem(
                  index: 2,
                  icon: Icons.settings_rounded,
                  label: 'Settings',
                  key: const Key('home_nav_settings'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    required Key key,
  }) {
    final isSelected = currentIndex == index;
    final color = isSelected ? AppColors.primaryTeal : AppColors.textMuted;

    return InkWell(
      key: key,
      onTap: () => onIndexSelected(index),
      borderRadius: AppDimensions.borderRadiusPill,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryTealLight : Colors.transparent,
          borderRadius: AppDimensions.borderRadiusPill,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
