import 'package:flutter/material.dart';

import '../../app/game_services.dart';
import '../../core/theme/theme.dart';

/// Settings screen for managing user preferences and application controls.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _soundEnabled;
  late bool _hapticsEnabled;

  @override
  void initState() {
    super.initState();
    _soundEnabled = GameServices.progress.soundEnabled;
    _hapticsEnabled = GameServices.progress.hapticsEnabled;
  }

  void _onSoundToggled(bool value) async {
    setState(() => _soundEnabled = value);
    await GameServices.progress.setSoundEnabled(value);
  }

  void _onHapticsToggled(bool value) async {
    setState(() => _hapticsEnabled = value);
    await GameServices.progress.setHapticsEnabled(value);
  }

  void _confirmReset() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Saved Progress?'),
        content: const Text(
          'This will permanently reset your completed levels, star ratings, '
          'coin balance, and any unfinished puzzle back to the initial state. '
          'Sound and haptic preferences will be preserved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.wrongRed,
            ),
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await GameServices.progress.resetAllProgress();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All level progress has been reset.'),
                    duration: Duration(seconds: 2),
                    backgroundColor: AppColors.textPrimary,
                  ),
                );
              }
            },
            child: const Text('Reset All Progress'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          key: const Key('settings_back_button'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          children: [
            // Gameplay Experience Section
            _buildSectionHeader('Gameplay Experience'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    key: const Key('settings_sound_switch'),
                    value: _soundEnabled,
                    activeThumbColor: AppColors.primaryTeal,
                    title: const Text('Sound Effects'),
                    subtitle: const Text(
                      'Audio feedback preference (Audio engine arrives in Phase 7)',
                    ),
                    onChanged: _onSoundToggled,
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  SwitchListTile(
                    key: const Key('settings_haptics_switch'),
                    value: _hapticsEnabled,
                    activeThumbColor: AppColors.primaryTeal,
                    title: const Text('Haptic Feedback'),
                    subtitle: const Text(
                      'Vibration preference (Haptics driver arrives in Phase 7)',
                    ),
                    onChanged: _onHapticsToggled,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),

            // Appearance Section
            _buildSectionHeader('Appearance'),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.palette_outlined,
                  color: AppColors.primaryTeal,
                ),
                title: const Text('Color Theme'),
                subtitle: const Text(
                  'Warm Ivory (Dark mode unavailable in this version)',
                ),
                trailing: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primaryTeal,
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Theme customization is unavailable in this version.',
                      ),
                      duration: Duration(seconds: 2),
                      backgroundColor: AppColors.textPrimary,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),

            // App Information Section
            _buildSectionHeader('About Number Quest'),
            Card(
              child: Column(
                children: [
                  const ListTile(
                    leading: Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.textSecondary,
                    ),
                    title: Text('Version'),
                    subtitle: Text(
                      '1.0.0 (Phase 5: Progression & Persistence)',
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  const ListTile(
                    leading: Icon(
                      Icons.code_rounded,
                      color: AppColors.textSecondary,
                    ),
                    title: Text('Engine Architecture'),
                    subtitle: Text('Offline-first Pure Dart Arithmetic Engine'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),

            // Danger Zone
            _buildSectionHeader('Danger Zone'),
            Card(
              color: AppColors.prototypeBadgeBg,
              child: ListTile(
                key: const Key('settings_reset_button'),
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.wrongRed,
                ),
                title: const Text(
                  'Reset Saved Progress',
                  style: TextStyle(
                    color: AppColors.wrongRed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Clears completed puzzles, coins, and earned stars',
                ),
                onTap: _confirmReset,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.spacingXs,
        bottom: AppDimensions.spacingXs,
      ),
      child: Text(
        title,
        style: AppTypography.titleMedium.copyWith(
          fontSize: 14,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
