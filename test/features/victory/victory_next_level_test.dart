import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/app/game_services.dart';
import 'package:number_quest/core/theme/theme.dart';
import 'package:number_quest/domain/domain.dart';
import 'package:number_quest/features/puzzle/puzzle_screen.dart';
import 'package:number_quest/features/victory/victory_screen.dart';

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await GameServices.progress.clearActivePuzzle();
  });

  group('Victory Screen - Next Level & Progression Widget Tests', () {
    Future<void> setupPortraitDevice(WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    Future<void> placeValueAtCell(WidgetTester tester, int r, int c, int value) async {
      final cellFinder = find.byKey(Key('cell_${r}_$c'));
      await tester.ensureVisible(cellFinder);
      await tester.tap(cellFinder);
      await tester.pumpAndSettle();

      final trayTileFinder = find.descendant(
        of: find.byKey(const Key('number_tray')),
        matching: find.text('$value'),
      );
      expect(trayTileFinder, findsWidgets, reason: 'Tile $value should be in tray');
      await tester.tap(trayTileFinder.first);
      await tester.pumpAndSettle();
    }

    testWidgets('Easy Level 1 -> Win -> Next Level -> Easy Level 2 with fresh state', (tester) async {
      await setupPortraitDevice(tester);

      final initialCoins = GameServices.progress.coins;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const PuzzleScreen(
            difficulty: DifficultyTier.easy,
            levelNumber: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Solve Level 1: Place 14 into cell at Pos(1, 2)
      final blankCell = find.byKey(const Key('cell_1_2'));
      final solutionTile = find.byKey(const Key('tray_tile_tile_0_14'));
      await tester.tap(blankCell);
      await tester.pumpAndSettle();
      await tester.tap(solutionTile);
      await tester.pumpAndSettle();

      // Victory screen is presented
      expect(find.byType(VictoryScreen), findsOneWidget);
      expect(find.text('Level Completed!'), findsOneWidget);
      expect(find.byKey(const Key('victory_next_level_button')), findsOneWidget);
      expect(find.byKey(const Key('victory_home_button')), findsOneWidget);

      // Verify Level 2 is now unlocked in progress repository
      expect(GameServices.progress.isLevelUnlocked('Easy', 2), isTrue);

      // Tap Next Level
      await tester.tap(find.byKey(const Key('victory_next_level_button')));
      await tester.pumpAndSettle();

      // Navigated directly to Easy Level 2
      expect(find.byType(PuzzleScreen), findsOneWidget);
      expect(find.text('Easy • Level 2'), findsOneWidget);

      // Level 2 has its own unique puzzle structure and fresh board
      expect(find.byKey(const Key('puzzle_undo_button')), findsOneWidget);

      // Player's coins are preserved with victory earnings (+25)
      expect(GameServices.progress.coins, equals(initialCoins + 25));
    });

    testWidgets('Hard Level 1 -> Win -> Next Level -> Hard Level 2', (tester) async {
      await setupPortraitDevice(tester);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const PuzzleScreen(
            difficulty: DifficultyTier.hard,
            levelNumber: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hard • Level 1'), findsOneWidget);

      // Solve Hard Level 1 using helper:
      await placeValueAtCell(tester, 1, 2, 9);
      await placeValueAtCell(tester, 1, 4, 19);
      await placeValueAtCell(tester, 3, 0, 3);
      await placeValueAtCell(tester, 3, 4, 1);
      await placeValueAtCell(tester, 3, 6, 3);
      await placeValueAtCell(tester, 5, 0, 7);
      await placeValueAtCell(tester, 5, 4, 18);

      // Victory screen is presented
      expect(find.byType(VictoryScreen), findsOneWidget);
      expect(find.text('Hard • Level 1'), findsOneWidget);

      // Tap Next Level
      await tester.tap(find.byKey(const Key('victory_next_level_button')));
      await tester.pumpAndSettle();

      // Navigated to Hard Level 2
      expect(find.byType(PuzzleScreen), findsOneWidget);
      expect(find.text('Hard • Level 2'), findsOneWidget);
    });

    testWidgets('Medium Level 1 -> Win -> Next Level -> Medium Level 2', (tester) async {
      await setupPortraitDevice(tester);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const PuzzleScreen(
            difficulty: DifficultyTier.medium,
            levelNumber: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Medium • Level 1'), findsOneWidget);

      // Solve Medium Level 1 (blanks at (0, 0)->8, (0, 4)->23, (2, 4)->6, (4, 0)->2, (4, 4)->17):
      await placeValueAtCell(tester, 0, 0, 8);
      await placeValueAtCell(tester, 0, 4, 23);
      await placeValueAtCell(tester, 2, 4, 6);
      await placeValueAtCell(tester, 4, 0, 2);
      await placeValueAtCell(tester, 4, 4, 17);

      expect(find.byType(VictoryScreen), findsOneWidget);
      expect(find.text('Medium • Level 1'), findsOneWidget);

      // Tap Next Level
      await tester.tap(find.byKey(const Key('victory_next_level_button')));
      await tester.pumpAndSettle();

      // Navigated to Medium Level 2
      expect(find.byType(PuzzleScreen), findsOneWidget);
      expect(find.text('Medium • Level 2'), findsOneWidget);
    });

    testWidgets('Final Level Handling: shows celebratory completion and Home button only', (tester) async {
      await setupPortraitDevice(tester);

      // Render VictoryScreen for final Hard level (Level 125 of 125)
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const VictoryScreen(
            difficulty: DifficultyTier.hard,
            levelNumber: 125,
            hasNextLevel: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Displays Tier Completion message
      expect(find.text('TIER COMPLETED'), findsOneWidget);
      expect(find.text('All Hard Levels Cleared!'), findsOneWidget);
      expect(find.textContaining('conquered every Hard crossword puzzle'), findsOneWidget);

      // Next Level button is NOT present
      expect(find.byKey(const Key('victory_next_level_button')), findsNothing);

      // Home button is the primary action
      expect(find.byKey(const Key('victory_home_button')), findsOneWidget);
    });

    testWidgets('Rewards are not awarded twice if level is completed again', (tester) async {
      await setupPortraitDevice(tester);

      final initialCoins = GameServices.progress.coins;

      // Claim reward first time for Level 5
      final firstReward = await GameServices.progress.claimVictoryReward(
        difficulty: 'Easy',
        levelId: 5,
        stars: 3,
      );
      expect(firstReward.isFirstCompletion, isTrue);
      expect(firstReward.coinsEarned, equals(25));
      expect(GameServices.progress.coins, equals(initialCoins + 25));

      // Claim reward second time for same Level 5
      final secondReward = await GameServices.progress.claimVictoryReward(
        difficulty: 'Easy',
        levelId: 5,
        stars: 3,
      );
      expect(secondReward.isFirstCompletion, isFalse);
      expect(secondReward.coinsEarned, equals(0));
      // Total coins unchanged
      expect(GameServices.progress.coins, equals(initialCoins + 25));
    });

    testWidgets('Repeated rapid taps on Next Level button do not skip levels or duplicate routes', (tester) async {
      await setupPortraitDevice(tester);

      var nextLevelInvocationCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: VictoryScreen(
            difficulty: DifficultyTier.easy,
            levelNumber: 1,
            onNextLevel: () {
              nextLevelInvocationCount++;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final nextButton = find.byKey(const Key('victory_next_level_button'));
      expect(nextButton, findsOneWidget);

      // Rapidly tap 3 times without waiting for pumpAndSettle
      await tester.tap(nextButton);
      await tester.tap(nextButton);
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      // Invoked exactly once!
      expect(nextLevelInvocationCount, equals(1));
    });
  });
}
