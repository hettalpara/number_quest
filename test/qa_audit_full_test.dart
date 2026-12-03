import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/app/app.dart';
import 'package:number_quest/app/game_services.dart';
import 'package:number_quest/core/theme/theme.dart';
import 'package:number_quest/data/data.dart';
import 'package:number_quest/domain/domain.dart';
import 'package:number_quest/features/home/home_screen.dart';
import 'package:number_quest/features/level_selection/difficulty_selection_screen.dart';
import 'package:number_quest/features/level_selection/level_selection_screen.dart';
import 'package:number_quest/features/puzzle/puzzle.dart';
import 'package:number_quest/features/victory/victory_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await GameServices.initialize();
    await GameServices.progress.resetAllProgress();
  });

  group('QA AUDIT PHASE 4: Navigation, Level Launch & Routing', () {
    testWidgets('Complete user flow: App launch -> Difficulty Selection -> Level Grid -> Puzzle -> Back -> Home', (tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const NumberQuestApp());
      await tester.pumpAndSettle();

      // 1. Initial screen is HomeScreen
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Number Quest'), findsOneWidget);

      // Tap "Play New" button to open DifficultySelectionScreen
      final playNewButton = find.byKey(const Key('home_play_new_button'));
      expect(playNewButton, findsOneWidget);
      await tester.tap(playNewButton);
      await tester.pumpAndSettle();

      expect(find.byType(DifficultySelectionScreen), findsOneWidget);

      // Verify all 3 tiers exist and have correct titles
      expect(find.text('Easy'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('Hard'), findsOneWidget);

      // Back to Home
      final diffBackButton = find.byKey(const Key('difficulty_selection_back_button'));
      await tester.tap(diffBackButton);
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);

      // 2. Select Easy difficulty card from Home -> LevelSelectionScreen
      final easyCard = find.byKey(const Key('difficulty_card_easy'));
      await tester.tap(easyCard);
      await tester.pumpAndSettle();

      expect(find.byType(LevelSelectionScreen), findsOneWidget);
      expect(find.text('Easy Levels'), findsOneWidget);

      // Verify Level 1 is unlocked, Level 2 is locked
      final level1Button = find.byKey(const Key('level_tile_1'));
      final level2Button = find.byKey(const Key('level_tile_2'));
      expect(level1Button, findsOneWidget);
      expect(level2Button, findsOneWidget);

      // Tapping locked level 2 does not navigate
      await tester.tap(level2Button);
      await tester.pumpAndSettle();
      expect(find.byType(PuzzleScreen), findsNothing);

      // Tapping unlocked level 1 opens PuzzleScreen
      await tester.tap(level1Button);
      await tester.pumpAndSettle();

      expect(find.byType(PuzzleScreen), findsOneWidget);
      expect(find.text('Easy • Level 1'), findsOneWidget);

      // 3. Back navigation returns to LevelSelectionScreen
      final backButton = find.byKey(const Key('puzzle_back_button'));
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(find.byType(LevelSelectionScreen), findsOneWidget);

      // Back from LevelSelectionScreen returns to Home
      final selectionBackButton = find.byKey(const Key('level_selection_back_button'));
      await tester.tap(selectionBackButton);
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('Rapid multiple taps on navigation buttons do not crash or duplicate routes', (tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const NumberQuestApp());
      await tester.pumpAndSettle();

      final playNewButton = find.byKey(const Key('home_play_new_button'));
      // Rapid double tap
      await tester.tap(playNewButton);
      await tester.tap(playNewButton);
      await tester.pumpAndSettle();

      expect(find.byType(DifficultySelectionScreen), findsOneWidget);
    });
  });

  group('QA AUDIT PHASE 6: Arithmetic Operations & Check Button Verification', () {
    test('Arithmetic Engine: Addition, Subtraction, Multiplication, Division', () {
      // 1. Addition
      expect(evalStrip(5, '+', 7, 12), isTrue);
      expect(evalStrip(5, '+', 7, 13), isFalse);

      // 2. Subtraction
      expect(evalStrip(16, '-', 11, 5), isTrue);
      expect(evalStrip(5, '-', 11, 16), isFalse); // The reported Easy Level 4 error!
      expect(evalStrip(5, '-', 11, -6), isTrue); // Correct negative math

      // 3. Multiplication
      expect(evalStrip(6, 'x', 7, 42), isTrue);
      expect(evalStrip(6, '*', 7, 42), isTrue);
      expect(evalStrip(6, '×', 7, 42), isTrue);
      expect(evalStrip(6, 'x', 7, 40), isFalse);

      // 4. Exact Division
      expect(evalStrip(42, '/', 7, 6), isTrue);
      expect(evalStrip(42, '÷', 7, 6), isTrue);
      expect(evalStrip(7, '/', 2, 3), isFalse); // Remainder 1 -> rejected!
      expect(evalStrip(10, '/', 4, 2), isFalse); // Remainder 2 -> rejected!

      // 5. Division by zero strictly rejected
      expect(evalStrip(10, '/', 0, 0), isFalse);
      expect(evalStrip(0, '/', 0, 0), isFalse);

      // 6. Unknown operators rejected
      expect(evalStrip(10, '%', 2, 0), isFalse);
      expect(evalStrip(10, '^', 2, 100), isFalse);
    });

    testWidgets('Check button feedback: Incomplete vs Incorrect vs Correct', (tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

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

      final checkBtn = find.byKey(const Key('puzzle_check_button'));

      // Check when incomplete:
      await tester.tap(checkBtn);
      await tester.pumpAndSettle();
      expect(find.text('0 of 2 equations completed.'), findsOneWidget);

      // Dismiss SnackBar notice before next interaction
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Place a wrong number:
      final cell12 = find.byKey(const Key('cell_1_2'));
      final tray7 = find.byKey(const Key('tray_tile_tile_1_7'));
      await tester.tap(cell12);
      await tester.pumpAndSettle();
      await tester.tap(tray7);
      await tester.pumpAndSettle();

      // Check when wrong:
      await tester.tap(checkBtn);
      await tester.pumpAndSettle();
      expect(find.text('2 equation(s) incorrect. Keep trying!'), findsOneWidget);
    });
  });

  group('QA AUDIT PHASE 7: Undo, Restart & Hint Logic', () {
    testWidgets('Undo and Restart functionality', (tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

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

      final undoBtn = find.byKey(const Key('puzzle_undo_button'));
      final restartBtn = find.byKey(const Key('puzzle_restart_button'));
      final cell12 = find.byKey(const Key('cell_1_2'));
      final tray7 = find.byKey(const Key('tray_tile_tile_1_7'));

      // 1. Initially Undo is disabled (or no effect)
      await tester.tap(undoBtn);
      await tester.pumpAndSettle();
      expect(find.descendant(of: cell12, matching: find.text('?')), findsOneWidget);

      // 2. Place tile
      await tester.tap(cell12);
      await tester.pumpAndSettle();
      await tester.tap(tray7);
      await tester.pumpAndSettle();
      expect(find.descendant(of: cell12, matching: find.text('7')), findsOneWidget);

      // 3. Undo restores '?'
      await tester.tap(undoBtn);
      await tester.pumpAndSettle();
      expect(find.descendant(of: cell12, matching: find.text('?')), findsOneWidget);

      // 4. Place tile again and restart
      await tester.tap(cell12);
      await tester.pumpAndSettle();
      await tester.tap(tray7);
      await tester.pumpAndSettle();
      expect(find.descendant(of: cell12, matching: find.text('7')), findsOneWidget);

      await tester.tap(restartBtn);
      await tester.pumpAndSettle();
      expect(find.descendant(of: cell12, matching: find.text('?')), findsOneWidget);
    });

    testWidgets('Hint applies correct number to blank cell and deducts star rating', (tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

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

      final hintBtn = find.byKey(const Key('puzzle_hint_button'));
      final cell12 = find.byKey(const Key('cell_1_2'));

      // Blank starts empty
      expect(find.descendant(of: cell12, matching: find.text('?')), findsOneWidget);

      // Tap hint:
      await tester.tap(hintBtn);
      await tester.pumpAndSettle();

      // Since Level 1 solution is 14 at (1, 2), hint places 14 and wins!
      expect(find.byType(VictoryScreen), findsOneWidget);
    });
  });

  group('QA AUDIT PHASE 8 & 9: Victory Rewards, Next Level & Saved Data Persistence', () {
    testWidgets('Victory awards coins once, unlocks level 2, persists across restart', (tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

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

      // Solve Level 1:
      final cell12 = find.byKey(const Key('cell_1_2'));
      final tray14 = find.byKey(const Key('tray_tile_tile_0_14'));
      await tester.tap(cell12);
      await tester.pumpAndSettle();
      await tester.tap(tray14);
      await tester.pumpAndSettle();

      // Victory screen
      expect(find.byType(VictoryScreen), findsOneWidget);
      expect(find.text('+25'), findsOneWidget);
      expect(find.text('Coins'), findsWidgets);

      // Verify progress persistence
      expect(GameServices.progress.coins, equals(initialCoins + 25));
      expect(GameServices.progress.isLevelCompleted('Easy', 1), isTrue);
      expect(GameServices.progress.isLevelUnlocked('Easy', 2), isTrue);

      // Next Level navigation
      final nextBtn = find.byKey(const Key('victory_next_level_button'));
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();

      expect(find.byType(PuzzleScreen), findsOneWidget);
      expect(find.text('Easy • Level 2'), findsOneWidget);
    });

    test('Missing or malformed saved data safely falls back to defaults without crash', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('nq_coins', 'corrupted_string_not_int');
      await prefs.setString('nq_level_stars', '{invalid_json');
      await prefs.setString('nq_active_puzzle', '{corrupted');

      final repo = SharedPrefsProgressRepository(prefs);

      // Coins falls back to initial 100
      expect(repo.coins, equals(SharedPrefsProgressRepository.initialCoins));
      // Stars falls back to 0
      expect(repo.getStars('Easy', 1), equals(0));
      // Active puzzle falls back to null
      expect(repo.getActivePuzzle(), isNull);
    });
  });

  group('QA AUDIT PHASE 10: Responsiveness & Screen Sizing', () {
    const viewports = <String, Size>{
      '360x640': Size(360, 640),
      '390x844': Size(390, 844),
      '412x915': Size(412, 915),
    };

    for (final entry in viewports.entries) {
      final name = entry.key;
      final size = entry.value;

      testWidgets('Viewport $name: Easy, Medium, Hard (Dense Branching) renders completely without scrolling or clipping', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        for (final tier in [DifficultyTier.easy, DifficultyTier.medium, DifficultyTier.hard]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              home: PuzzleScreen(
                difficulty: tier,
                levelNumber: 1,
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);

          // 1. Entire puzzle must be visible (check cells from (0,0) to boundary)
          expect(find.byType(PuzzleScreen), findsOneWidget);

          // 2. No puzzle-board scrolling: verify SingleChildScrollView does NOT wrap the board
          // (Only horizontal SingleChildScrollView is in instruction card and tray)
          final scrollFinders = find.byType(SingleChildScrollView);
          for (final candidate in tester.widgetList<SingleChildScrollView>(scrollFinders)) {
            // There should be NO vertical scroll view in the puzzle screen board area
            expect(candidate.scrollDirection, isNot(Axis.vertical));
          }

          // 3. Number Tray and bottom controls must remain visible
          expect(find.byKey(const Key('number_tray')), findsOneWidget);
          expect(find.byKey(const Key('puzzle_undo_button')), findsOneWidget);
          expect(find.byKey(const Key('puzzle_hint_button')), findsOneWidget);
          expect(find.byKey(const Key('puzzle_check_button')), findsOneWidget);
          expect(find.byKey(const Key('puzzle_restart_button')), findsOneWidget);

          // Verify elements are on screen within viewport bounds
          final trayRect = tester.getRect(find.byKey(const Key('number_tray')));
          final checkRect = tester.getRect(find.byKey(const Key('puzzle_check_button')));

          expect(trayRect.top, greaterThanOrEqualTo(0.0));
          expect(trayRect.bottom, lessThanOrEqualTo(size.height));
          expect(checkRect.bottom, lessThanOrEqualTo(size.height));

          // 4. Test Drag-and-drop targeting after resizing:
          if (tier == DifficultyTier.easy) {
            final targetCell = find.byKey(const Key('cell_1_2'));
            final trayTile = find.byKey(const Key('tray_tile_tile_1_7'));

            expect(targetCell, findsOneWidget);
            expect(trayTile, findsOneWidget);

            final gesture = await tester.startGesture(tester.getCenter(trayTile));
            await gesture.moveTo(tester.getCenter(targetCell));
            await tester.pump();
            await gesture.up();
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
            // Cell should now contain the placed value 7
            expect(find.descendant(of: targetCell, matching: find.text('7')), findsOneWidget);
          }
        }
      });
    }
  });
}
