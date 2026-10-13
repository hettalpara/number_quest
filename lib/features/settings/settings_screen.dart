import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/prototype_badge.dart';

/// Settings screen for managing user preferences and application controls.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _soundEnabled = true;
  bool _hapticsEnabled = true;

  void _showNotice(String feature) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature persistence will be implemented in Phase 5.'),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.textPrimary,
      ),
    );
  }

  void _confirmReset() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Progress?'),
        content: const Text(
          'In this prototype phase, no actual game progress or settings are saved locally yet. '
          'Local reset functionality will be wired to the persistence repository in Phase 5.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.wrongRed,
            ),
            onPressed: () {
              Navigator.of(context).pop();
              _showNotice('Progress reset');
            },
            child: const Text('Reset (Demo)'),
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
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppDimensions.spacingMd),
            child: PrototypeBadge(label: 'PREFERENCES'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          children: [
            const PrototypeNoticeCard(
              title: 'Settings Prototype',
              description:
                  'Toggles update ephemeral in-memory state during this phase. '
                  'Persistent local storage (SharedPreferences / Hive) will be integrated in Phase 5.',
            ),
            const SizedBox(height: AppDimensions.spacingLg),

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
                      'Puzzle audio effects (arriving in Phase 7)',
                    ),
                    onChanged: (val) {
                      setState(() => _soundEnabled = val);
                      _showNotice('Sound preference');
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  SwitchListTile(
                    key: const Key('settings_haptics_switch'),
                    value: _hapticsEnabled,
                    activeThumbColor: AppColors.primaryTeal,
                    title: const Text('Haptic Feedback'),
                    subtitle: const Text(
                      'Vibrations on tile placement (Phase 7)',
                    ),
                    onChanged: (val) {
                      setState(() => _hapticsEnabled = val);
                      _showNotice('Haptic preference');
                    },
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
                subtitle: const Text('Warm Ivory (Default)'),
                trailing: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primaryTeal,
                ),
                onTap: () => _showNotice('Dark theme option'),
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
                    subtitle: Text('1.0.0 (Phase 1 Project Foundation)'),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  const ListTile(
                    leading: Icon(
                      Icons.code_rounded,
                      color: AppColors.textSecondary,
                    ),
                    title: Text('Engine Architecture'),
                    subtitle: Text('Pure Dart Arithmetic Crossword Engine'),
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
                  'Clears completed puzzles and earned stars',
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
