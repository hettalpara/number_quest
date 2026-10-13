import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:number_quest/data/data.dart';
import 'package:number_quest/domain/domain.dart';
import 'package:number_quest/features/puzzle/puzzle_controller.dart';
import 'package:number_quest/features/puzzle/sample_level.dart';

void main() {
  group('SharedPrefsProgressRepository - Persistence & Progression Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Empty storage and first launch defaults', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPrefsProgressRepository(prefs);

      // Starting coin balance is 100
      expect(repo.coins, 100);

      // Level 1 is always unlocked by default across all tiers
      expect(repo.isLevelUnlocked('easy', 1), isTrue);
      expect(repo.isLevelUnlocked('medium', 1), isTrue);
      expect(repo.isLevelUnlocked('hard', 1), isTrue);

      // Level 2 is locked on first launch
      expect(repo.isLevelUnlocked('easy', 2), isFalse);
      expect(repo.getHighestUnlockedLevel('easy'), 1);

      // No levels completed, 0 stars earned
      expect(repo.isLevelCompleted('easy', 1), isFalse);
      expect(repo.getStars('easy', 1), 0);
      expect(repo.totalCompletedCount, 0);
      expect(repo.totalStarsEarned, 0);

      // Default settings
      expect(repo.soundEnabled, isTrue);
      expect(repo.hapticsEnabled, isTrue);

      // No unfinished session
      expect(repo.getActivePuzzle(), isNull);
    });

    test('Saving and loading progress across repository instances', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo1 = SharedPrefsProgressRepository(prefs);

      // Solve Easy Level 1
      final reward = await repo1.claimVictoryReward(
        difficulty: 'Easy',
        levelId: 1,
        stars: 3,
      );

      expect(reward.isFirstCompletion, isTrue);
      expect(reward.coinsEarned, 25);
      expect(reward.totalCoins, 125);
      expect(reward.starsEarned, 3);

      // Verify immediate state in repo1
      expect(repo1.isLevelCompleted('Easy', 1), isTrue);
      expect(repo1.getStars('Easy', 1), 3);
      expect(repo1.coins, 125);
      expect(repo1.isLevelUnlocked('Easy', 2), isTrue);

      // Simulate app restart: re-instantiate repo from same SharedPreferences
      final repo2 = SharedPrefsProgressRepository(prefs);
      expect(repo2.isLevelCompleted('Easy', 1), isTrue);
      expect(repo2.getStars('Easy', 1), 3);
      expect(repo2.coins, 125);
      expect(repo2.isLevelUnlocked('Easy', 2), isTrue);
      expect(repo2.totalCompletedCount, 1);
      expect(repo2.totalStarsEarned, 3);
    });

    test(
      'Level unlock progression enforces lock and prevents regression',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final repo = SharedPrefsProgressRepository(prefs);

        expect(repo.isLevelUnlocked('Easy', 1), isTrue);
        expect(repo.isLevelUnlocked('Easy', 2), isFalse);
        expect(repo.isLevelUnlocked('Easy', 3), isFalse);

        // Complete Level 1 -> Unlocks Level 2
        await repo.claimVictoryReward(difficulty: 'Easy', levelId: 1, stars: 2);
        expect(repo.isLevelUnlocked('Easy', 2), isTrue);
        expect(repo.isLevelUnlocked('Easy', 3), isFalse);

        // Replaying Level 1 must not regress unlocked level
        await repo.claimVictoryReward(difficulty: 'Easy', levelId: 1, stars: 3);
        expect(repo.isLevelUnlocked('Easy', 2), isTrue);
        expect(repo.isLevelUnlocked('Easy', 3), isFalse);

        // Complete Level 2 -> Unlocks Level 3
        await repo.claimVictoryReward(difficulty: 'Easy', levelId: 2, stars: 3);
        expect(repo.isLevelUnlocked('Easy', 3), isTrue);

        // Category isolation: Medium Level 2 is still locked
        expect(repo.isLevelUnlocked('Medium', 2), isFalse);
      },
    );

    test('Star-rating updates only when player improves record', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPrefsProgressRepository(prefs);

      // First run: earned 2 stars
      await repo.claimVictoryReward(difficulty: 'Easy', levelId: 1, stars: 2);
      expect(repo.getStars('Easy', 1), 2);
      expect(repo.totalStarsEarned, 2);

      // Second run: earned 1 star -> does NOT downgrade existing 2 stars
      await repo.claimVictoryReward(difficulty: 'Easy', levelId: 1, stars: 1);
      expect(repo.getStars('Easy', 1), 2);
      expect(repo.totalStarsEarned, 2);

      // Third run: earned 3 stars -> updates record to 3 stars
      await repo.claimVictoryReward(difficulty: 'Easy', levelId: 1, stars: 3);
      expect(repo.getStars('Easy', 1), 3);
      expect(repo.totalStarsEarned, 3);
    });

    test(
      'Replaying completed level awards 0 duplicate coins (idempotency)',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final repo = SharedPrefsProgressRepository(prefs);

        // First completion: +25 coins
        final reward1 = await repo.claimVictoryReward(
          difficulty: 'Easy',
          levelId: 1,
          stars: 3,
        );
        expect(reward1.isFirstCompletion, isTrue);
        expect(reward1.coinsEarned, 25);
        expect(reward1.totalCoins, 125);
        expect(repo.coins, 125);

        // Replay completion 1: 0 coins
        final reward2 = await repo.claimVictoryReward(
          difficulty: 'Easy',
          levelId: 1,
          stars: 3,
        );
        expect(reward2.isFirstCompletion, isFalse);
        expect(reward2.coinsEarned, 0);
        expect(reward2.totalCoins, 125);
        expect(repo.coins, 125);

        // Replay completion 2: 0 coins
        final reward3 = await repo.claimVictoryReward(
          difficulty: 'Easy',
          levelId: 1,
          stars: 3,
        );
        expect(reward3.isFirstCompletion, isFalse);
        expect(reward3.coinsEarned, 0);
        expect(reward3.totalCoins, 125);
        expect(repo.coins, 125);
      },
    );

    test('Saving and restoring unfinished puzzle session', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPrefsProgressRepository(prefs);

      final session = ActivePuzzleSession(
        levelId: 1,
        difficulty: 'Easy',
        placedNumbers: {const Pos(1, 2): 14},
        usedTileIds: const ['tile_0_14'],
        selectedPos: const Pos(1, 2),
        mistakesCount: 1,
        hintsUsed: 0,
      );

      await repo.saveActivePuzzle(session);

      // Reload from storage
      final loaded = repo.getActivePuzzle();
      expect(loaded, isNotNull);
      expect(loaded!.levelId, 1);
      expect(loaded.difficulty, 'Easy');
      expect(loaded.placedNumbers[const Pos(1, 2)], 14);
      expect(loaded.usedTileIds, contains('tile_0_14'));
      expect(loaded.selectedPos, const Pos(1, 2));
      expect(loaded.mistakesCount, 1);
      expect(loaded.hintsUsed, 0);

      // Clearing active puzzle
      await repo.clearActivePuzzle();
      expect(repo.getActivePuzzle(), isNull);
    });

    test('Victory clears active unfinished puzzle automatically', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPrefsProgressRepository(prefs);

      await repo.saveActivePuzzle(
        ActivePuzzleSession(
          levelId: 1,
          difficulty: 'Easy',
          placedNumbers: {const Pos(1, 2): 14},
          usedTileIds: const ['tile_0_14'],
        ),
      );
      expect(repo.getActivePuzzle(), isNotNull);

      // Claim victory
      await repo.claimVictoryReward(difficulty: 'Easy', levelId: 1, stars: 3);

      // Unfinished puzzle cleared
      expect(repo.getActivePuzzle(), isNull);
    });

    test('PuzzleController restores saved session and reconstructs board correctly', () {
      final level = createSamplePuzzleLevel();
      final controller = PuzzleController(level);

      final session = ActivePuzzleSession(
        levelId: 1,
        difficulty: 'Easy',
        placedNumbers: {const Pos(1, 2): 14},
        usedTileIds: const ['tile_0_14'],
        selectedPos: const Pos(1, 2),
        mistakesCount: 1,
        hintsUsed: 1,
      );

      controller.restoreSession(session);

      // Cell has restored value
      expect(controller.state.level.cellAt(const Pos(1, 2))?.shown, 14);
      // Tray tile 14 is placed (unavailable in tray)
      expect(
        controller.state.trayTiles
            .firstWhere((t) => t.id == 'tile_0_14')
            .isPlaced,
        isTrue,
      );
      // Decoy tile 7 is still available in tray
      expect(
        controller.state.trayTiles.firstWhere((t) => t.value == 7).isPlaced,
        isFalse,
      );
      // Metrics restored
      expect(controller.state.mistakesCount, 1);
      expect(controller.state.hintsUsed, 1);
      // Star rating calculation accounts for restored metrics
      expect(controller.state.starsEarned, 2);
    });

    test('Handling corrupted or invalid stored data safely', () async {
      SharedPreferences.setMockInitialValues({
        'nq_active_puzzle': '{invalid json',
        'nq_level_stars': 'not-a-map',
        'nq_unlocked_levels': '{"easy": "corrupt_string"}',
        'nq_coins': 9999,
      });

      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPrefsProgressRepository(prefs);

      // Invalid active puzzle returns null gracefully without throwing
      expect(repo.getActivePuzzle(), isNull);

      // Corrupted stars returns 0 safely
      expect(repo.getStars('Easy', 1), 0);

      // Corrupted unlock returns default Level 1
      expect(repo.getHighestUnlockedLevel('Easy'), 1);
      expect(repo.isLevelUnlocked('Easy', 1), isTrue);
      expect(repo.isLevelUnlocked('Easy', 2), isFalse);

      // Valid coins still read
      expect(repo.coins, 9999);
    });

    test(
      'Restoring session with mismatched or tampered tiles is handled safely',
      () {
        final level = createSamplePuzzleLevel();
        final controller = PuzzleController(level);

        // Session with bogus tile ID not in tray, and position out of bounds
        final badSession = ActivePuzzleSession(
          levelId: 1,
          difficulty: 'Easy',
          placedNumbers: {
            const Pos(9, 9): 999, // Out of bounds
            const Pos(1, 0): 999, // Fixed cell, cannot place
            const Pos(1, 2): 14, // Valid blank
          },
          usedTileIds: const ['tile_bogus_999', 'tile_0_14'],
        );

        controller.restoreSession(badSession);

        // Out of bounds and fixed cells are untouched
        expect(controller.state.level.cellAt(const Pos(1, 0))?.shown, 2);
        expect(controller.state.level.cellAt(const Pos(1, 2))?.shown, 14);
      },
    );

    test('Persisting sound and haptic preferences', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo1 = SharedPrefsProgressRepository(prefs);

      // Toggle preferences
      await repo1.setSoundEnabled(false);
      await repo1.setHapticsEnabled(false);

      expect(repo1.soundEnabled, isFalse);
      expect(repo1.hapticsEnabled, isFalse);

      // Verify persistence across repository instance
      final repo2 = SharedPrefsProgressRepository(prefs);
      expect(repo2.soundEnabled, isFalse);
      expect(repo2.hapticsEnabled, isFalse);

      // Toggle back
      await repo2.setSoundEnabled(true);
      expect(repo2.soundEnabled, isTrue);
    });

    test(
      'Resetting all progress resets stats, coins, and unlocks cleanly',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final repo = SharedPrefsProgressRepository(prefs);

        // Give progress
        await repo.claimVictoryReward(difficulty: 'Easy', levelId: 1, stars: 3);
        await repo.saveActivePuzzle(
          ActivePuzzleSession(
            levelId: 2,
            difficulty: 'Easy',
            placedNumbers: {},
            usedTileIds: [],
          ),
        );
        await repo.setSoundEnabled(false); // Preference

        expect(repo.coins, 125);
        expect(repo.totalCompletedCount, 1);
        expect(repo.isLevelUnlocked('Easy', 2), isTrue);
        expect(repo.getActivePuzzle(), isNotNull);

        // Reset
        await repo.resetAllProgress();

        // Everything reset back to defaults
        expect(repo.coins, 100);
        expect(repo.totalCompletedCount, 0);
        expect(repo.totalStarsEarned, 0);
        expect(repo.isLevelUnlocked('Easy', 2), isFalse);
        expect(repo.isLevelUnlocked('Easy', 1), isTrue);
        expect(repo.getActivePuzzle(), isNull);

        // Preferences preserved
        expect(repo.soundEnabled, isFalse);
      },
    );

    test('Legacy Expert and Extra progress entries are safely ignored without crashing or data loss', () async {
      SharedPreferences.setMockInitialValues({
        'nq_completed_levels': ['easy_1', 'medium_1', 'expert_1', 'extra_5'],
        'nq_level_stars': json.encode({
          'easy_1': 3,
          'medium_1': 2,
          'expert_1': 3,
          'extra_5': 1,
        }),
        'nq_unlocked_levels': json.encode({
          'easy': 2,
          'medium': 2,
          'expert': 3,
          'extra': 6,
        }),
        'nq_coins': 150,
        'nq_active_puzzle': json.encode({
          'levelId': 1,
          'difficulty': 'Expert',
          'placedNumbers': {},
          'usedTileIds': [],
        }),
      });

      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPrefsProgressRepository(prefs);

      // Coins preserved intact
      expect(repo.coins, 150);

      // Valid Easy & Medium progress preserved
      expect(repo.isLevelCompleted('Easy', 1), isTrue);
      expect(repo.isLevelCompleted('Medium', 1), isTrue);
      expect(repo.getStars('Easy', 1), 3);
      expect(repo.getStars('Medium', 1), 2);

      // Total completed counts only valid tiers (Easy, Medium, Hard), ignoring Expert & Extra
      expect(repo.totalCompletedCount, 2);

      // Total stars counts only valid tiers, ignoring Expert & Extra
      expect(repo.totalStarsEarned, 5); // 3 + 2

      // Legacy active puzzle is safely ignored (returns null instead of crashing)
      expect(repo.getActivePuzzle(), isNull);

      // Unlocked query for legacy tiers returns false
      expect(repo.isLevelUnlocked('Expert', 1), isFalse);
      expect(repo.isLevelUnlocked('Extra', 1), isFalse);
    });
  });

  group('InMemoryProgressRepository - Isolation Tests', () {
    test('Behaves identically to persistent repository in test runs', () async {
      final repo = InMemoryProgressRepository(initialCoins: 50);

      expect(repo.coins, 50);
      expect(repo.isLevelUnlocked('Easy', 1), isTrue);
      expect(repo.isLevelUnlocked('Easy', 2), isFalse);

      final reward = await repo.claimVictoryReward(
        difficulty: 'Easy',
        levelId: 1,
        stars: 3,
      );

      expect(reward.isFirstCompletion, isTrue);
      expect(reward.coinsEarned, 25);
      expect(repo.coins, 75);
      expect(repo.isLevelUnlocked('Easy', 2), isTrue);

      final replayReward = await repo.claimVictoryReward(
        difficulty: 'Easy',
        levelId: 1,
        stars: 3,
      );
      expect(replayReward.isFirstCompletion, isFalse);
      expect(replayReward.coinsEarned, 0);
      expect(repo.coins, 75);

      await repo.resetAllProgress();
      expect(repo.coins, 100);
      expect(repo.isLevelUnlocked('Easy', 2), isFalse);
    });
  });
}
