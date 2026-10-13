import 'package:shared_preferences/shared_preferences.dart';

import '../data/data.dart';

/// Central service registry providing access to persistence and level repositories.
///
/// Supports injection of test fakes or mock repositories during automated tests.
class GameServices {
  static ProgressRepository? _progressRepository;
  static LevelRepository? _levelRepository;

  /// Initializes default services on app launch.
  static Future<void> initialize({
    ProgressRepository? customProgress,
    LevelRepository? customLevels,
  }) async {
    if (customProgress != null) {
      _progressRepository = customProgress;
    } else {
      final prefs = await SharedPreferences.getInstance();
      _progressRepository = SharedPrefsProgressRepository(prefs);
    }
    _levelRepository = customLevels ?? AssetLevelRepository();
  }

  /// Global access to [ProgressRepository].
  static ProgressRepository get progress {
    return _progressRepository ??= InMemoryProgressRepository();
  }

  /// Allows replacing the progress repository directly in tests.
  static set progress(ProgressRepository repository) {
    _progressRepository = repository;
  }

  /// Global access to [LevelRepository].
  static LevelRepository get levels {
    return _levelRepository ??= AssetLevelRepository();
  }

  /// Allows replacing the level repository directly in tests.
  static set levels(LevelRepository repository) {
    _levelRepository = repository;
  }

  /// Resets cached repository instances (used between test runs).
  static void reset() {
    _progressRepository = null;
    _levelRepository = null;
  }
}
