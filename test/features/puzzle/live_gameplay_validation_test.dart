import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/app/game_services.dart';
import 'package:number_quest/core/theme/theme.dart';
import 'package:number_quest/data/data.dart';
import 'package:number_quest/domain/domain.dart';
import 'package:number_quest/features/puzzle/puzzle_screen.dart';
import 'package:number_quest/features/victory/victory_screen.dart';

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await GameServices.progress.clearActivePuzzle();
  });

  group('Phase 4 & 5: Live Gameplay Validation & Board Audit', () {
    Future<void> setupPortraitDevice(WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    Level loadLevelFromFile(String path) {
      final jsonStr = File(path).readAsStringSync();
      return LevelParser.fromJson(json.decode(jsonStr) as Map<String, dynamic>);
    }

    testWidgets('Easy Level 4: Full Reproduction of 5 - 11 = 16 Incorrect Equation Feedback vs 16 - 11 = 5 Victory', (tester) async {
      await setupPortraitDevice(tester);

      final level4 = loadLevelFromFile('assets/levels/easy/level_004.json');

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: PuzzleScreen(
            difficulty: DifficultyTier.easy,
            levelNumber: 4,
            customLevel: level4,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final cell20 = find.byKey(const Key('cell_2_0'));
      final cell22 = find.byKey(const Key('cell_2_2'));
      final cell24 = find.byKey(const Key('cell_2_4'));
      final checkButton = find.byKey(const Key('puzzle_check_button'));

      // Step 1: Initial state - all 3 blanks show '?'
      expect(find.descendant(of: cell20, matching: find.text('?')), findsOneWidget);
      expect(find.descendant(of: cell22, matching: find.text('?')), findsOneWidget);
      expect(find.descendant(of: cell24, matching: find.text('?')), findsOneWidget);

      // Tap Check when incomplete
      await tester.tap(checkButton);
      await tester.pumpAndSettle();
      expect(find.text('0 of 2 equations completed.'), findsOneWidget);
      expect(find.byType(VictoryScreen), findsNothing);

      // Step 2: Reproduce the observed issue:
      // Player places 5 at (2,0), 11 at (2,2), 16 at (2,4)
      // Resulting horizontal equation on board: 5 - 11 = 16
      final tray5 = find.byKey(const Key('tray_tile_tile_0_5'));
      final tray11 = find.byKey(const Key('tray_tile_tile_1_11'));
      final tray16 = find.byKey(const Key('tray_tile_tile_2_16'));

      // Place 5 at (2, 0)
      await tester.tap(cell20);
      await tester.pumpAndSettle();
      await tester.tap(tray5);
      await tester.pumpAndSettle();

      // Place 11 at (2, 2)
      await tester.tap(cell22);
      await tester.pumpAndSettle();
      await tester.tap(tray11);
      await tester.pumpAndSettle();

      // Place 16 at (2, 4)
      await tester.tap(cell24);
      await tester.pumpAndSettle();
      await tester.tap(tray16);
      await tester.pumpAndSettle();

      // Board now shows:
      // Row 2: 5 - 11 = 16
      // Col 2: 2 + 11 = 13
      expect(find.descendant(of: cell20, matching: find.text('5')), findsOneWidget);
      expect(find.descendant(of: cell22, matching: find.text('11')), findsOneWidget);
      expect(find.descendant(of: cell24, matching: find.text('16')), findsOneWidget);

      // Verify Check button correctly reports the arithmetic error:
      await tester.tap(checkButton);
      await tester.pumpAndSettle();
      expect(find.text('1 equation(s) incorrect. Keep trying!'), findsOneWidget);
      expect(find.byType(VictoryScreen), findsNothing);

      // Verify visual styling:
      // Text in cell (2, 0) is colored wrongRed
      final text20 = tester.widget<Text>(find.descendant(of: cell20, matching: find.text('5')));
      expect(text20.style?.color, equals(AppColors.wrongRed));

      final text24 = tester.widget<Text>(find.descendant(of: cell24, matching: find.text('16')));
      expect(text24.style?.color, equals(AppColors.wrongRed));

      // Shared cell (2, 2) intersects both equations, one of which is wrong -> colored wrongRed
      final text22 = tester.widget<Text>(find.descendant(of: cell22, matching: find.text('11')));
      expect(text22.style?.color, equals(AppColors.wrongRed));

      // Step 3: Player rectifies the error:
      // Tap cell (2, 0) to return 5 to tray
      await tester.tap(cell20);
      await tester.pumpAndSettle();
      expect(find.descendant(of: cell20, matching: find.text('?')), findsOneWidget);

      // Tap cell (2, 4) to return 16 to tray
      await tester.tap(cell24);
      await tester.pumpAndSettle();
      expect(find.descendant(of: cell24, matching: find.text('?')), findsOneWidget);

      // Now place 16 at (2, 0)
      await tester.tap(cell20);
      await tester.pumpAndSettle();
      await tester.tap(tray16);
      await tester.pumpAndSettle();

      // Now place 5 at (2, 4)
      await tester.tap(cell24);
      await tester.pumpAndSettle();
      await tester.tap(tray5);
      await tester.pumpAndSettle();

      // Both equations are now correct: 16 - 11 = 5 and 2 + 11 = 13!
      // Victory screen is navigated to!
      expect(find.byType(VictoryScreen), findsOneWidget);
      expect(find.byKey(const Key('victory_home_button')), findsOneWidget);
    });

    testWidgets('Phase 5: Number Tray & Board State Rules', (tester) async {
      await setupPortraitDevice(tester);

      final level4 = loadLevelFromFile('assets/levels/easy/level_004.json');

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: PuzzleScreen(
            difficulty: DifficultyTier.easy,
            levelNumber: 4,
            customLevel: level4,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final fixedCell02 = find.byKey(const Key('cell_0_2')); // fixed clue value 2
      final opCell12 = find.byKey(const Key('cell_1_2')); // operator '+'
      final blankCell20 = find.byKey(const Key('cell_2_0'));
      final tray5 = find.byKey(const Key('tray_tile_tile_0_5'));
      final undoButton = find.byKey(const Key('puzzle_undo_button'));
      final restartButton = find.byKey(const Key('puzzle_restart_button'));

      // 1. Tapping fixed clue or operator cannot place tile
      await tester.tap(fixedCell02);
      await tester.pumpAndSettle();
      await tester.tap(tray5);
      await tester.pumpAndSettle();
      expect(find.descendant(of: fixedCell02, matching: find.text('2')), findsOneWidget);

      await tester.tap(opCell12);
      await tester.pumpAndSettle();
      await tester.tap(tray5);
      await tester.pumpAndSettle();
      expect(find.descendant(of: opCell12, matching: find.text('+')), findsOneWidget);

      // 2. Tile placed on valid blank cell
      await tester.tap(blankCell20);
      await tester.pumpAndSettle();
      await tester.tap(tray5);
      await tester.pumpAndSettle();
      expect(find.descendant(of: blankCell20, matching: find.text('5')), findsOneWidget);

      // Tile 5 is now placed and cannot be duplicated to another cell
      final blankCell24 = find.byKey(const Key('cell_2_4'));
      await tester.tap(blankCell24);
      await tester.pumpAndSettle();
      await tester.tap(tray5); // tray 5 is unavailable (opacity reduced, disabled)
      await tester.pumpAndSettle();
      expect(find.descendant(of: blankCell24, matching: find.text('?')), findsOneWidget);

      // 3. Undo restores previous state
      await tester.tap(undoButton);
      await tester.pumpAndSettle();
      expect(find.descendant(of: blankCell20, matching: find.text('?')), findsOneWidget);

      // 4. Restart restores the initial board
      await tester.tap(blankCell20);
      await tester.pumpAndSettle();
      await tester.tap(tray5);
      await tester.pumpAndSettle();
      expect(find.descendant(of: blankCell20, matching: find.text('5')), findsOneWidget);

      await tester.tap(restartButton);
      await tester.pumpAndSettle();
      expect(find.descendant(of: blankCell20, matching: find.text('?')), findsOneWidget);
    });
  });
}
