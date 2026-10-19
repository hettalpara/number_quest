import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/core/theme/theme.dart';
import 'package:number_quest/domain/domain.dart';
import 'package:number_quest/features/puzzle/puzzle_screen.dart';

void main() {
  group('PuzzleScreen Gameplay Widget Tests', () {
    Future<void> setupPortraitDevice(WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    testWidgets(
      'Tapping blank cell selects it and tapping tray tile places it',
      (WidgetTester tester) async {
        await setupPortraitDevice(tester);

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

        // Blank cell at Pos(1, 2) is auto-selected and shows '?'
        final blankCellFinder = find.byKey(const Key('cell_1_2'));
        expect(blankCellFinder, findsOneWidget);
        expect(
          find.descendant(of: blankCellFinder, matching: find.text('?')),
          findsOneWidget,
        );

        // Tap tray tile with value 7 (decoy)
        final trayTile7Finder = find.byKey(const Key('tray_tile_tile_1_7'));
        await tester.tap(trayTile7Finder);
        await tester.pumpAndSettle();

        // Board now shows 7 in the blank cell
        expect(
          find.descendant(of: blankCellFinder, matching: find.text('7')),
          findsOneWidget,
        );

        // Undo button should now be active
        final undoFinder = find.byKey(const Key('puzzle_undo_button'));
        await tester.tap(undoFinder);
        await tester.pumpAndSettle();

        // Number 7 reverted; shows '?' again
        expect(
          find.descendant(of: blankCellFinder, matching: find.text('?')),
          findsOneWidget,
        );
      },
    );

    testWidgets('Tapping filled cell returns tile to tray', (
      WidgetTester tester,
    ) async {
      await setupPortraitDevice(tester);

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

      final blankCellFinder = find.byKey(const Key('cell_1_2'));
      final trayTile7Finder = find.byKey(const Key('tray_tile_tile_1_7'));

      // Place 7
      await tester.tap(trayTile7Finder);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: blankCellFinder, matching: find.text('7')),
        findsOneWidget,
      );

      // Tap the filled blank cell to return it
      await tester.tap(blankCellFinder);
      await tester.pumpAndSettle();

      // Tile returned to tray; cell is blank again
      expect(
        find.descendant(of: blankCellFinder, matching: find.text('?')),
        findsOneWidget,
      );
    });

    testWidgets('Restart button clears placements', (
      WidgetTester tester,
    ) async {
      await setupPortraitDevice(tester);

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

      final blankCellFinder = find.byKey(const Key('cell_1_2'));
      final trayTile7Finder = find.byKey(const Key('tray_tile_tile_1_7'));

      // Place 7
      await tester.tap(trayTile7Finder);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: blankCellFinder, matching: find.text('7')),
        findsOneWidget,
      );

      // Tap Restart
      await tester.tap(find.byKey(const Key('puzzle_restart_button')));
      await tester.pumpAndSettle();

      // Cell restored to blank
      expect(
        find.descendant(of: blankCellFinder, matching: find.text('?')),
        findsOneWidget,
      );
    });

    testWidgets(
      'Hard Level 1 loads interconnected layout and can be solved using real controls',
      (WidgetTester tester) async {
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

        // Verify Hard Level 1 header
        expect(find.text('Hard • Level 1'), findsOneWidget);

        // Helper to place a tile value into a specific blank cell
        Future<void> placeValueAtCell(int r, int c, int value) async {
          final cellFinder = find.byKey(Key('cell_${r}_$c'));
          await tester.ensureVisible(cellFinder);
          await tester.tap(cellFinder);
          await tester.pumpAndSettle();

          // Find the available tray tile matching this value
          final trayTileFinder = find.descendant(
            of: find.byType(InkWell),
            matching: find.text('$value'),
          );
          expect(trayTileFinder, findsWidgets, reason: 'Tile $value should be in tray');
          await tester.tap(trayTileFinder.first);
          await tester.pumpAndSettle();
        }

        // Solve Hard Level 1 step by step using logical deduction:
        // 1. Pos(1, 0): [10] - 3 = 7 -> 10
        await placeValueAtCell(1, 0, 10);

        // 2. Pos(1, 4): 10 + 9 = [19] -> 19
        await placeValueAtCell(1, 4, 19);

        // 3. Pos(3, 2): 9 + [2] = 11 -> 2
        await placeValueAtCell(3, 2, 2);

        // 4. Pos(3, 4): 2 + [1] = 3 -> 1
        await placeValueAtCell(3, 4, 1);

        // 5. Pos(5, 2): 9 + 2 = [11] -> 11
        await placeValueAtCell(5, 2, 11);

        // 6. Pos(5, 4): 7 + 11 = [18] -> 18
        await placeValueAtCell(5, 4, 18);

        // Verify Victory Screen is shown upon completing all interconnected equations
        expect(find.text('Level Completed!'), findsOneWidget);
        expect(find.text('LEVEL CLEARED'), findsOneWidget);
        expect(find.byKey(const Key('victory_home_button')), findsOneWidget);
      },
    );
  });
}
