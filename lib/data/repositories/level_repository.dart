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
