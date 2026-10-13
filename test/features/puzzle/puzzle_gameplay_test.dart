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
  });
}
