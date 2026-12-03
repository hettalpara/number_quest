import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/domain.dart';

/// Result returned when claiming victory rewards upon solving a puzzle.
@immutable
class RewardResult {
  final int coinsEarned;
  final int starsEarned;
  final bool isFirstCompletion;
  final int totalCoins;

  const RewardResult({
    required this.coinsEarned,
    required this.starsEarned,
    required this.isFirstCompletion,
    required this.totalCoins,
  });
}

/// Serializable state required to restore an unfinished puzzle session upon app restart.
@immutable
class ActivePuzzleSession {
  final int levelId;
  final String difficulty;
  final Map<Pos, int> placedNumbers;
  final List<String> usedTileIds;
  final Pos? selectedPos;
  final int mistakesCount;
  final int hintsUsed;

  const ActivePuzzleSession({
    required this.levelId,
    required this.difficulty,
    required this.placedNumbers,
    required this.usedTileIds,
    this.selectedPos,
    this.mistakesCount = 0,
    this.hintsUsed = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'levelId': levelId,
      'difficulty': difficulty,
      'placedNumbers': placedNumbers.map(
        (pos, val) => MapEntry('${pos.r},${pos.c}', val),
      ),
      'usedTileIds': usedTileIds,
      'selectedPos': selectedPos != null
          ? '${selectedPos!.r},${selectedPos!.c}'
          : null,
      'mistakesCount': mistakesCount,
      'hintsUsed': hintsUsed,
    };
  }

  static ActivePuzzleSession? fromJson(Map<String, dynamic> json) {
    try {
      final levelId = json['levelId'];
      final difficulty = json['difficulty'];
      if (levelId is! int || difficulty is! String) return null;

      final rawPlaced = json['placedNumbers'];
      final placedMap = <Pos, int>{};
      if (rawPlaced is Map) {
        for (final entry in rawPlaced.entries) {
          final parts = entry.key.toString().split(',');
          if (parts.length == 2) {
            final r = int.tryParse(parts[0]);
            final c = int.tryParse(parts[1]);
            final val = entry.value;
            if (r != null && c != null && val is int) {
              placedMap[Pos(r, c)] = val;
            }
          }
        }
      }

      final rawUsed = json['usedTileIds'];
      final usedTiles = <String>[];
      if (rawUsed is List) {
        for (final item in rawUsed) {
          if (item is String) usedTiles.add(item);
        }
      }

      Pos? selPos;
      final rawSel = json['selectedPos'];
      if (rawSel is String) {
        final parts = rawSel.split(',');
        if (parts.length == 2) {
          final r = int.tryParse(parts[0]);
          final c = int.tryParse(parts[1]);
          if (r != null && c != null) selPos = Pos(r, c);
        }
      }

      final mistakes = (json['mistakesCount'] as int?) ?? 0;
      final hints = (json['hintsUsed'] as int?) ?? 0;

      return ActivePuzzleSession(
        levelId: levelId,
        difficulty: difficulty,
        placedNumbers: placedMap,
        usedTileIds: usedTiles,
        selectedPos: selPos,
        mistakesCount: mistakes,
        hintsUsed: hints,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Abstract contract for local progression and settings storage.
abstract class ProgressRepository {
  /// Current player coin balance.
  int get coins;

  /// Checks if a level has already been completed.
  bool isLevelCompleted(String difficulty, int levelId);

  /// Best stars (1-3) earned for a level, or 0 if not completed.
  int getStars(String difficulty, int levelId);

  /// Highest level number unlocked for a given difficulty tier.
  int getHighestUnlockedLevel(String difficulty);

  /// Checks if a specific level is unlocked for play.
  bool isLevelUnlocked(String difficulty, int levelId);

  /// Total count of completed levels across all categories.
  int get totalCompletedCount;

  /// Total cumulative stars earned across all levels.
  int get totalStarsEarned;

  /// Awards completion coins (idempotent: first completion only), saves stars,
  /// unlocks the next level, and clears any active puzzle session.
  Future<RewardResult> claimVictoryReward({
    required String difficulty,
    required int levelId,
    required int stars,
    int baseCoinReward = 25,
  });

  /// Persists the active in-progress puzzle for resume recovery.
  Future<void> saveActivePuzzle(ActivePuzzleSession session);

  /// Retrieves the saved unfinished puzzle, or null if none is saved.
  ActivePuzzleSession? getActivePuzzle();

  /// Clears the saved active puzzle session.
  Future<void> clearActivePuzzle();

  /// Sound preference setting.
  bool get soundEnabled;
  Future<void> setSoundEnabled(bool value);

  /// Haptic feedback preference setting.
  bool get hapticsEnabled;
  Future<void> setHapticsEnabled(bool value);

  /// Resets all progress, coins, and unlocks to clean initial state.
  Future<void> resetAllProgress();
}

/// Implementation of [ProgressRepository] backed by [SharedPreferences].
class SharedPrefsProgressRepository implements ProgressRepository {
  static const String _keyCoins = 'nq_coins';
  static const String _keyCompleted = 'nq_completed_levels';
  static const String _keyStars = 'nq_level_stars';
  static const String _keyUnlocked = 'nq_unlocked_levels';
  static const String _keyActivePuzzle = 'nq_active_puzzle';
  static const String _keySound = 'nq_sound_enabled';
  static const String _keyHaptics = 'nq_haptics_enabled';

  static const int initialCoins = 100;

  final SharedPreferences _prefs;

  SharedPrefsProgressRepository(this._prefs);

  static Future<SharedPrefsProgressRepository> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SharedPrefsProgressRepository(prefs);
  }

  String _levelKey(String difficulty, int levelId) =>
      '${difficulty.toLowerCase()}_$levelId';

  @override
  int get coins {
    try {
      return _prefs.getInt(_keyCoins) ?? initialCoins;
    } catch (_) {
      return initialCoins;
    }
  }

  @override
  bool isLevelCompleted(String difficulty, int levelId) {
    final completedList = _prefs.getStringList(_keyCompleted) ?? const [];
    return completedList.contains(_levelKey(difficulty, levelId));
  }

  @override
  int getStars(String difficulty, int levelId) {
    final raw = _prefs.getString(_keyStars);
    if (raw == null) return 0;
    try {
      final map = json.decode(raw);
      if (map is Map) {
        return (map[_levelKey(difficulty, levelId)] as int?) ?? 0;
      }
    } catch (_) {}
    return 0;
  }

  @override
  int getHighestUnlockedLevel(String difficulty) {
    final raw = _prefs.getString(_keyUnlocked);
    if (raw == null) return 1; // Level 1 is always unlocked by default
    try {
      final map = json.decode(raw);
      if (map is Map) {
        final val = map[difficulty.toLowerCase()] as int?;
        if (val != null && val >= 1) return val;
      }
    } catch (_) {}
    return 1;
  }

  static const Set<String> _supportedDifficulties = {'easy', 'medium', 'hard'};

  @override
  bool isLevelUnlocked(String difficulty, int levelId) {
    if (!_supportedDifficulties.contains(difficulty.toLowerCase())) {
      return false;
    }
    if (levelId == 1) return true; // Level 1 is always unlocked
    return levelId <= getHighestUnlockedLevel(difficulty);
  }

  @override
  int get totalCompletedCount {
    final completedList = _prefs.getStringList(_keyCompleted) ?? const [];
    return completedList.where((k) {
      final diff = k.split('_').first;
      return _supportedDifficulties.contains(diff);
    }).length;
  }

  @override
  int get totalStarsEarned {
    final raw = _prefs.getString(_keyStars);
    if (raw == null) return 0;
    try {
      final map = json.decode(raw);
      if (map is Map) {
        var sum = 0;
        for (final entry in map.entries) {
          final diff = entry.key.toString().split('_').first;
          if (_supportedDifficulties.contains(diff) && entry.value is int) {
            sum += entry.value as int;
          }
        }
        return sum;
      }
    } catch (_) {}
    return 0;
  }

  @override
  Future<RewardResult> claimVictoryReward({
    required String difficulty,
    required int levelId,
    required int stars,
    int baseCoinReward = 25,
  }) async {
    final key = _levelKey(difficulty, levelId);
    final completedList = List<String>.from(
      _prefs.getStringList(_keyCompleted) ?? const [],
    );
    final isFirstCompletion = !completedList.contains(key);

    var currentCoins = coins;
    var coinsEarned = 0;

    if (isFirstCompletion) {
      completedList.add(key);
      await _prefs.setStringList(_keyCompleted, completedList);

      coinsEarned = baseCoinReward;
      currentCoins += coinsEarned;
      await _prefs.setInt(_keyCoins, currentCoins);
    }

    // Update stars if new record
    final existingStars = getStars(difficulty, levelId);
    if (stars > existingStars) {
      Map<String, dynamic> starsMap = {};
      final rawStars = _prefs.getString(_keyStars);
      if (rawStars != null) {
        try {
          final decoded = json.decode(rawStars);
          if (decoded is Map<String, dynamic>) starsMap = decoded;
        } catch (_) {}
      }
      starsMap[key] = stars;
      await _prefs.setString(_keyStars, json.encode(starsMap));
    }

    // Unlock next level (levelId + 1)
    final nextLevel = levelId + 1;
    final highestUnlocked = getHighestUnlockedLevel(difficulty);
    if (nextLevel > highestUnlocked) {
      Map<String, dynamic> unlockedMap = {};
      final rawUnlocked = _prefs.getString(_keyUnlocked);
      if (rawUnlocked != null) {
        try {
          final decoded = json.decode(rawUnlocked);
          if (decoded is Map<String, dynamic>) unlockedMap = decoded;
        } catch (_) {}
      }
      unlockedMap[difficulty.toLowerCase()] = nextLevel;
      await _prefs.setString(_keyUnlocked, json.encode(unlockedMap));
    }

    // Clear active puzzle since it is now solved
    await clearActivePuzzle();

    return RewardResult(
      coinsEarned: coinsEarned,
      starsEarned: stars,
      isFirstCompletion: isFirstCompletion,
      totalCoins: currentCoins,
    );
  }

  @override
  Future<void> saveActivePuzzle(ActivePuzzleSession session) async {
    await _prefs.setString(_keyActivePuzzle, json.encode(session.toJson()));
  }

  @override
  ActivePuzzleSession? getActivePuzzle() {
    final raw = _prefs.getString(_keyActivePuzzle);
    if (raw == null) return null;
    try {
      final decoded = json.decode(raw);
      if (decoded is Map<String, dynamic>) {
        final session = ActivePuzzleSession.fromJson(decoded);
        if (session != null &&
            !_supportedDifficulties.contains(
              session.difficulty.toLowerCase(),
            )) {
          return null;
        }
        return session;
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<void> clearActivePuzzle() async {
    await _prefs.remove(_keyActivePuzzle);
  }

  @override
  bool get soundEnabled => _prefs.getBool(_keySound) ?? true;

  @override
  Future<void> setSoundEnabled(bool value) async {
    await _prefs.setBool(_keySound, value);
  }

  @override
  bool get hapticsEnabled => _prefs.getBool(_keyHaptics) ?? true;

  @override
  Future<void> setHapticsEnabled(bool value) async {
    await _prefs.setBool(_keyHaptics, value);
  }

  @override
  Future<void> resetAllProgress() async {
    await _prefs.remove(_keyCompleted);
    await _prefs.remove(_keyStars);
    await _prefs.remove(_keyUnlocked);
    await _prefs.remove(_keyActivePuzzle);
    await _prefs.setInt(_keyCoins, initialCoins);
  }
}

/// In-memory implementation of [ProgressRepository] for test isolation and fallback safety.
class InMemoryProgressRepository implements ProgressRepository {
  static const int initialCoins = 100;

  int _coins;
  final Set<String> _completed = {};
  final Map<String, int> _stars = {};
  final Map<String, int> _unlocked = {};
  ActivePuzzleSession? _activeSession;
  bool _soundEnabled;
  bool _hapticsEnabled;

  InMemoryProgressRepository({
    int initialCoins = 100,
    bool? soundEnabled,
    bool? hapticsEnabled,
  }) : _coins = initialCoins,
       _soundEnabled = soundEnabled ?? true,
       _hapticsEnabled = hapticsEnabled ?? true;

  String _levelKey(String difficulty, int levelId) =>
      '${difficulty.toLowerCase()}_$levelId';

  @override
  int get coins => _coins;

  @override
  bool isLevelCompleted(String difficulty, int levelId) =>
      _completed.contains(_levelKey(difficulty, levelId));

  @override
  int getStars(String difficulty, int levelId) =>
      _stars[_levelKey(difficulty, levelId)] ?? 0;

  @override
  int getHighestUnlockedLevel(String difficulty) =>
      _unlocked[difficulty.toLowerCase()] ?? 1;

  static const Set<String> _supportedDifficulties = {'easy', 'medium', 'hard'};

  @override
  bool isLevelUnlocked(String difficulty, int levelId) {
    if (!_supportedDifficulties.contains(difficulty.toLowerCase())) {
      return false;
    }
    if (levelId == 1) return true;
    return levelId <= getHighestUnlockedLevel(difficulty);
  }

  @override
  int get totalCompletedCount => _completed.where((k) {
    final diff = k.split('_').first;
    return _supportedDifficulties.contains(diff);
  }).length;

  @override
  int get totalStarsEarned {
    var sum = 0;
    for (final entry in _stars.entries) {
      final diff = entry.key.split('_').first;
      if (_supportedDifficulties.contains(diff)) {
        sum += entry.value;
      }
    }
    return sum;
  }

  @override
  Future<RewardResult> claimVictoryReward({
    required String difficulty,
    required int levelId,
    required int stars,
    int baseCoinReward = 25,
  }) async {
    final key = _levelKey(difficulty, levelId);
    final isFirstCompletion = !_completed.contains(key);
    var coinsEarned = 0;

    if (isFirstCompletion) {
      _completed.add(key);
      coinsEarned = baseCoinReward;
      _coins += coinsEarned;
    }

    final existingStars = getStars(difficulty, levelId);
    if (stars > existingStars) {
      _stars[key] = stars;
    }

    final nextLevel = levelId + 1;
    final highestUnlocked = getHighestUnlockedLevel(difficulty);
    if (nextLevel > highestUnlocked) {
      _unlocked[difficulty.toLowerCase()] = nextLevel;
    }

    _activeSession = null;

    return RewardResult(
      coinsEarned: coinsEarned,
      starsEarned: stars,
      isFirstCompletion: isFirstCompletion,
      totalCoins: _coins,
    );
  }

  @override
  Future<void> saveActivePuzzle(ActivePuzzleSession session) async {
    _activeSession = session;
  }

  @override
  ActivePuzzleSession? getActivePuzzle() {
    if (_activeSession != null &&
        !_supportedDifficulties.contains(
          _activeSession!.difficulty.toLowerCase(),
        )) {
      return null;
    }
    return _activeSession;
  }

  @override
  Future<void> clearActivePuzzle() async {
    _activeSession = null;
  }

  @override
  bool get soundEnabled => _soundEnabled;

  @override
  Future<void> setSoundEnabled(bool value) async {
    _soundEnabled = value;
  }

  @override
  bool get hapticsEnabled => _hapticsEnabled;

  @override
  Future<void> setHapticsEnabled(bool value) async {
    _hapticsEnabled = value;
  }

  @override
  Future<void> resetAllProgress() async {
    _completed.clear();
    _stars.clear();
    _unlocked.clear();
    _activeSession = null;
    _coins = initialCoins;
  }
}
