import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/domain.dart';
import '../models/level_parser.dart';

/// Repository interface for loading and parsing Number Quest puzzle levels.
abstract class LevelRepository {
  /// Loads and validates a level from the specified [assetPath].
  /// Throws [LevelValidationException] or [AssetNotFoundException] on failure.
  Future<Level> loadLevel(String assetPath);

  /// Safely attempts to load a level, returning null if the asset is missing or invalid.
  Future<Level?> tryLoadLevel(String assetPath);

  /// Synchronously parses a JSON string directly into a validated [Level].
  Level parseLevelString(String jsonString);

  /// Attempts to load the puzzle level for [difficulty] and [levelId].
  ///
  /// Maps to asset path `assets/levels/<difficulty>_<levelId>.json`.
  /// For Easy Level 1, falls back to `assets/levels/valid_unique_level.json` if needed.
  Future<Level?> loadDifficultyLevel(String difficulty, int levelId);
}

/// Asset-based implementation of [LevelRepository] using Flutter's [AssetBundle].
class AssetLevelRepository implements LevelRepository {
  final AssetBundle _bundle;

  AssetLevelRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  @override
  Future<Level> loadLevel(String assetPath) async {
    try {
      final jsonString = await _bundle.loadString(assetPath);
      return parseLevelString(jsonString);
    } catch (e) {
      if (e is LevelValidationException) rethrow;
      throw LevelValidationException(
        'Could not load level asset at "$assetPath": $e',
      );
    }
  }

  @override
  Future<Level?> tryLoadLevel(String assetPath) async {
    try {
      return await loadLevel(assetPath);
    } catch (_) {
      return null;
    }
  }

  static const Set<String> _supportedDifficulties = {'easy', 'medium', 'hard'};

  @override
  Future<Level?> loadDifficultyLevel(String difficulty, int levelId) async {
    final diffLower = difficulty.toLowerCase();
    if (!_supportedDifficulties.contains(diffLower)) return null;

    final paddedId = levelId.toString().padLeft(3, '0');
    final nestedPath = 'assets/levels/$diffLower/level_$paddedId.json';
    final nested = await tryLoadLevel(nestedPath);
    if (nested != null) return nested;

    final primaryPath = 'assets/levels/${diffLower}_$levelId.json';
    final primary = await tryLoadLevel(primaryPath);
    if (primary != null) return primary;

    // Fallback for Easy Level 1
    if (diffLower == 'easy' && levelId == 1) {
      return await tryLoadLevel('assets/levels/valid_unique_level.json');
    }
    return null;
  }

  @override
  Level parseLevelString(String jsonString) {
    try {
      final decoded = json.decode(jsonString);
      if (decoded is! Map<String, dynamic>) {
        throw const LevelValidationException(
          'Level JSON root must be a JSON object.',
        );
      }
      return LevelParser.fromJson(decoded);
    } on FormatException catch (e) {
      throw LevelValidationException('Malformed JSON syntax: ${e.message}');
    }
  }
}
