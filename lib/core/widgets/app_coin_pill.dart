import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Reusable coin pill displayed in screen headers.
class AppCoinPill extends StatelessWidget {
  final int coins;
  final VoidCallback? onTap;

  const AppCoinPill({super.key, required this.coins, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.borderRadiusPill,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.goldLight,
          borderRadius: AppDimensions.borderRadiusPill,
          border: Border.all(
            color: AppColors.accentGold.withAlpha(140),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.accentGold.withAlpha(20),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: AppColors.accentGold,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text(
                '\$',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '$coins',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.goldDark,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.add_circle_outline_rounded,
              size: 14,
              color: AppColors.goldDark.withAlpha(180),
            ),
          ],
        ),
      ),
    );
  }
}
