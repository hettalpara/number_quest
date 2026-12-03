import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'landscape_backdrop.dart';

/// Hero header section with the Number Quest brand identity and subtle rolling hills.
class BrandHeader extends StatelessWidget {
  final double height;

  const BrandHeader({super.key, this.height = 190});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          // Background rolling hills illustration
          Positioned.fill(
            child: LandscapeBackdrop(
              height: height,
              primaryTint: AppColors.softMint,
            ),
          ),

          // Foreground brand title and logo
          Align(
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                // Geometric Crossword Logo Mark
                _buildLogoIcon(),
                const SizedBox(height: 8),

                // Title
                const Text(
                  'Number Quest',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 3),

                // Tagline
                const Text(
                  'Original Arithmetic Crossword Puzzle',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryTeal,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      ),
    );
  }

  Widget _buildLogoIcon() {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryTeal.withAlpha(25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.asset('assets/icon/app_icon.png', fit: BoxFit.contain),
      ),
    );
  }
}
