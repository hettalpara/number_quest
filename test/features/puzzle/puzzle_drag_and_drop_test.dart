import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/app/game_services.dart';
import 'package:number_quest/core/theme/theme.dart';
import 'package:number_quest/domain/domain.dart';
import 'package:number_quest/features/puzzle/puzzle_controller.dart';
import 'package:number_quest/features/puzzle/puzzle_screen.dart';
import 'package:number_quest/features/puzzle/sample_level.dart';
import 'package:number_quest/features/victory/victory_screen.dart';

Level createTwoBlankLevel() {
  final grid = [
    [
      Cell.number(value: 2, isBlank: false),
      Cell.op('x'),
      Cell.number(value: 14, isBlank: true), // Blank at (0, 2)
      Cell.equals(),
      Cell.number(value: 28, isBlank: false),
    ],
    [
      Cell.empty(),
      Cell.empty(),
      Cell.op('+'),
      Cell.empty(),
      Cell.empty(),
    ],
    [
      Cell.empty(),
      Cell.empty(),
      Cell.number(value: 7, isBlank: true), // Blank at (2, 2)
      Cell.empty(),
      Cell.empty(),
    ],
  ];

  final strips = [
    Strip([
      const Pos(0, 0),
      const Pos(0, 1),
      const Pos(0, 2),
      const Pos(0, 3),
      const Pos(0, 4),
    ]),
  ];

  return Level(
    id: 99,
    difficulty: DifficultyTier.easy.displayName,
    rows: 3,
    cols: 5,
    grid: grid,
    strips: strips,
    tray: [14, 7, 5],
  );
}

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await GameServices.progress.clearActivePuzzle();
  });

  group('Puzzle Drag-and-Drop Controller Unit Tests', () {
    test('placeTileAt places tile and rejects occupied or invalid cells', () {
      final controller = PuzzleController(createSamplePuzzleLevel());
      final tile14 = controller.state.trayTiles.firstWhere((t) => t.value == 14);
      final tile7 = controller.state.trayTiles.firstWhere((t) => t.value == 7);

      // Dropping on fixed clue cell is rejected
      expect(controller.placeTileAt(tile14, const Pos(1, 0)), isFalse);

      // Dropping on operator cell is rejected
      expect(controller.placeTileAt(tile14, const Pos(1, 1)), isFalse);

      // Dropping on empty blank cell succeeds
      expect(controller.placeTileAt(tile14, const Pos(1, 2)), isTrue);
      expect(controller.state.level.cellAt(const Pos(1, 2))?.placed, equals(14));
      expect(controller.state.tileAt(const Pos(1, 2))?.id, equals(tile14.id));

      // Dropping on already occupied blank cell is rejected
      expect(controller.placeTileAt(tile7, const Pos(1, 2)), isFalse);
      expect(controller.state.level.cellAt(const Pos(1, 2))?.placed, equals(14));
    });

    test('movePlacedTile moves tile between blanks without duplication or loss', () {
      final controller = PuzzleController(createTwoBlankLevel());
      final tile14 = controller.state.trayTiles.firstWhere((t) => t.value == 14);

      // Place at (0, 2)
      expect(controller.placeTileAt(tile14, const Pos(0, 2)), isTrue);
      expect(controller.state.level.cellAt(const Pos(0, 2))?.placed, equals(14));
      expect(controller.state.level.cellAt(const Pos(2, 2))?.placed, isNull);

      // Move from (0, 2) to (2, 2)
      expect(controller.movePlacedTile(const Pos(0, 2), const Pos(2, 2)), isTrue);
      expect(controller.state.level.cellAt(const Pos(0, 2))?.placed, isNull);
      expect(controller.state.level.cellAt(const Pos(2, 2))?.placed, equals(14));

      // Tray tile is still uniquely placed once
      final placedCount = controller.state.trayTiles.where((t) => t.isPlaced).length;
      expect(placedCount, equals(1));

      // Undoing reverts the move back to (0, 2)
      controller.undo();
      expect(controller.state.level.cellAt(const Pos(0, 2))?.placed, equals(14));
      expect(controller.state.level.cellAt(const Pos(2, 2))?.placed, isNull);
    });

    test('returnTileAt returns tile to tray and undo restores it', () {
      final controller = PuzzleController(createSamplePuzzleLevel());
      final tile7 = controller.state.trayTiles.firstWhere((t) => t.value == 7);

      controller.placeTileAt(tile7, const Pos(1, 2));
      expect(controller.state.level.cellAt(const Pos(1, 2))?.placed, equals(7));

      // Return to tray
      controller.returnTileAt(const Pos(1, 2));
      expect(controller.state.level.cellAt(const Pos(1, 2))?.placed, isNull);
      expect(controller.state.trayTiles.firstWhere((t) => t.id == tile7.id).isPlaced, isFalse);

      // Undo restores the tile back to cell (1, 2)
      controller.undo();
      expect(controller.state.level.cellAt(const Pos(1, 2))?.placed, equals(7));
      expect(controller.state.trayTiles.firstWhere((t) => t.id == tile7.id).isPlaced, isTrue);
    });
  });

  group('Puzzle Drag-and-Drop Widget Interaction Tests', () {
    Future<void> setupPortraitDevice(WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    Future<void> dragFinderToFinder(
      WidgetTester tester,
      Finder source,
      Finder target,
    ) async {
      final gesture = await tester.startGesture(tester.getCenter(source));
      // Immediate response with zero delay/timers:
      await gesture.moveTo(tester.getCenter(target));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
    }

    Future<void> dragFinderToOffset(
      WidgetTester tester,
      Finder source,
      Offset targetOffset,
    ) async {
      final gesture = await tester.startGesture(tester.getCenter(source));
      // Immediate response with zero delay/timers:
      await gesture.moveTo(targetOffset);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
    }

    testWidgets('1. Dragging a tray tile into an empty cell places it', (tester) async {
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

      final trayTile7 = find.byKey(const Key('tray_tile_tile_1_7'));
      final cell12 = find.byKey(const Key('cell_1_2'));

      expect(find.descendant(of: cell12, matching: find.text('?')), findsOneWidget);

      await dragFinderToFinder(tester, trayTile7, cell12);

      // Cell 1,2 now shows 7
      expect(find.descendant(of: cell12, matching: find.text('7')), findsOneWidget);
    });

    testWidgets('2. Dropping outside the board cancels drag and returns tile to tray', (tester) async {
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

      final trayTile7 = find.byKey(const Key('tray_tile_tile_1_7'));
      final cell12 = find.byKey(const Key('cell_1_2'));

      // Drag to upper corner outside the board
      await dragFinderToOffset(tester, trayTile7, const Offset(15, 15));

      // Cell remains empty '?'
      expect(find.descendant(of: cell12, matching: find.text('?')), findsOneWidget);

      // Tray tile remains available and can still be tapped to place
      await tester.tap(trayTile7);
      await tester.pumpAndSettle();
      expect(find.descendant(of: cell12, matching: find.text('7')), findsOneWidget);
    });

    testWidgets('3. Dropping onto an occupied cell is strictly rejected', (tester) async {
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

      final trayTile7 = find.byKey(const Key('tray_tile_tile_1_7'));
      final trayTile21 = find.byKey(const Key('tray_tile_tile_2_21'));
      final cell12 = find.byKey(const Key('cell_1_2'));

      // Place 7 first
      await dragFinderToFinder(tester, trayTile7, cell12);
      expect(find.descendant(of: cell12, matching: find.text('7')), findsOneWidget);

      // Attempt to drag 21 onto occupied cell (1, 2)
      await dragFinderToFinder(tester, trayTile21, cell12);

      // Occupied cell still retains 7, not overwritten!
      expect(find.descendant(of: cell12, matching: find.text('7')), findsOneWidget);
    });

    testWidgets('4. Dropping onto a fixed clue or operator cell is rejected', (tester) async {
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

      final trayTile7 = find.byKey(const Key('tray_tile_tile_1_7'));
      final fixedCell10 = find.byKey(const Key('cell_1_0')); // Clue value 2
      final opCell11 = find.byKey(const Key('cell_1_1')); // Operator 'x'
      final blankCell12 = find.byKey(const Key('cell_1_2'));

      // Attempt drop on fixed clue
      await dragFinderToFinder(tester, trayTile7, fixedCell10);
      expect(find.descendant(of: fixedCell10, matching: find.text('2')), findsOneWidget);
      expect(find.descendant(of: blankCell12, matching: find.text('?')), findsOneWidget);

      // Attempt drop on operator cell
      await dragFinderToFinder(tester, trayTile7, opCell11);
      expect(find.descendant(of: opCell11, matching: find.text('x')), findsOneWidget);
      expect(find.descendant(of: blankCell12, matching: find.text('?')), findsOneWidget);
    });

    testWidgets('5. Moving a placed tile to another valid empty cell', (tester) async {
      await setupPortraitDevice(tester);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: PuzzleScreen(
            difficulty: DifficultyTier.easy,
            levelNumber: 99,
            customLevel: createTwoBlankLevel(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final trayTile7 = find.byKey(const Key('tray_tile_tile_1_7'));
      final cell02 = find.byKey(const Key('cell_0_2'));
      final cell22 = find.byKey(const Key('cell_2_2'));

      // Place 7 into cell (0, 2)
      await dragFinderToFinder(tester, trayTile7, cell02);
      expect(find.descendant(of: cell02, matching: find.text('7')), findsOneWidget);
      expect(find.descendant(of: cell22, matching: find.text('?')), findsOneWidget);

      // Drag placed 7 from cell (0, 2) to cell (2, 2)
      await dragFinderToFinder(tester, cell02, cell22);

      // Cell (0, 2) is now empty; cell (2, 2) now contains 7
      expect(find.descendant(of: cell02, matching: find.text('?')), findsOneWidget);
      expect(find.descendant(of: cell22, matching: find.text('7')), findsOneWidget);
    });

    testWidgets('6. Returning a placed tile to tray by dragging', (tester) async {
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

      final trayTile7 = find.byKey(const Key('tray_tile_tile_1_7'));
      final cell12 = find.byKey(const Key('cell_1_2'));
      final trayTarget = find.byKey(const Key('number_tray'));

      // Place 7
      await dragFinderToFinder(tester, trayTile7, cell12);
      expect(find.descendant(of: cell12, matching: find.text('7')), findsOneWidget);

      // Drag 7 from cell (1, 2) back to the number tray
      await dragFinderToFinder(tester, cell12, trayTarget);

      // Cell (1, 2) is empty again
      expect(find.descendant(of: cell12, matching: find.text('?')), findsOneWidget);
    });

    testWidgets('7. Undo and Restart work seamlessly after drag-and-drop', (tester) async {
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

      final trayTile7 = find.byKey(const Key('tray_tile_tile_1_7'));
      final cell12 = find.byKey(const Key('cell_1_2'));
      final undoButton = find.byKey(const Key('puzzle_undo_button'));
      final restartButton = find.byKey(const Key('puzzle_restart_button'));

      // Place 7 via drag
      await dragFinderToFinder(tester, trayTile7, cell12);
      expect(find.descendant(of: cell12, matching: find.text('7')), findsOneWidget);

      // Tap Undo
      await tester.tap(undoButton);
      await tester.pumpAndSettle();
      expect(find.descendant(of: cell12, matching: find.text('?')), findsOneWidget);

      // Place 7 again and tap Restart
      await dragFinderToFinder(tester, trayTile7, cell12);
      expect(find.descendant(of: cell12, matching: find.text('7')), findsOneWidget);

      await tester.tap(restartButton);
      await tester.pumpAndSettle();
      expect(find.descendant(of: cell12, matching: find.text('?')), findsOneWidget);
    });

    testWidgets('8. Shared-cell consistency: updates all intersecting equations simultaneously', (tester) async {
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

      final trayTile7 = find.byKey(const Key('tray_tile_tile_1_7'));
      final cell12 = find.byKey(const Key('cell_1_2'));
      final checkButton = find.byKey(const Key('puzzle_check_button'));

      // Drag 7 into intersection cell (1, 2)
      await dragFinderToFinder(tester, trayTile7, cell12);
      expect(find.descendant(of: cell12, matching: find.text('7')), findsOneWidget);

      // Check equations status notice - both intersecting equations are incorrect with 7
      await tester.tap(checkButton);
      await tester.pumpAndSettle();
      expect(find.text('2 equation(s) incorrect. Keep trying!'), findsOneWidget);
    });

    testWidgets('9 & 10. Completing a puzzle through drag-and-drop triggers Victory screen and Next Level works', (tester) async {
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

      final trayTile14 = find.byKey(const Key('tray_tile_tile_0_14'));
      final cell12 = find.byKey(const Key('cell_1_2'));

      // Drag 14 to complete the puzzle
      await dragFinderToFinder(tester, trayTile14, cell12);
      await tester.pumpAndSettle();

      // Victory screen is navigated to
      expect(find.byType(VictoryScreen), findsOneWidget);
      expect(find.text('Level Completed!'), findsOneWidget);

      // Next level button is present and tap navigates to Next Level
      final nextLevelButton = find.byKey(const Key('victory_next_level_button'));
      expect(nextLevelButton, findsOneWidget);

      await tester.tap(nextLevelButton);
      await tester.pumpAndSettle();

      // PuzzleScreen for Level 2 is loaded
      expect(find.byType(PuzzleScreen), findsOneWidget);
      expect(find.text('Easy • Level 2'), findsOneWidget);
    });

    testWidgets('11. Immediate touch-and-drag response: tile follows finger immediately without long-press delay', (tester) async {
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

      final trayTile7 = find.byKey(const Key('tray_tile_tile_1_7'));
      final cell12 = find.byKey(const Key('cell_1_2'));

      // Start gesture and immediately move without any delay
      final gesture = await tester.startGesture(tester.getCenter(trayTile7));
      await gesture.moveTo(tester.getCenter(cell12));
      await tester.pump(); // Feedback rendered over cell
      await gesture.up();
      await tester.pumpAndSettle();

      // Placed immediately
      expect(find.descendant(of: cell12, matching: find.text('7')), findsOneWidget);
    });

    testWidgets('12. Short drags and long drags execute accurately and smoothly', (tester) async {
      await setupPortraitDevice(tester);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: PuzzleScreen(
            difficulty: DifficultyTier.easy,
            levelNumber: 99,
            customLevel: createTwoBlankLevel(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final trayTile7 = find.byKey(const Key('tray_tile_tile_1_7'));
      final trayTile5 = find.byKey(const Key('tray_tile_tile_2_5'));
      final cell02 = find.byKey(const Key('cell_0_2')); // top row blank (long drag from tray)
      final cell22 = find.byKey(const Key('cell_2_2')); // bottom row blank (short drag from tray)

      // Short drag from tray to row 2
      await dragFinderToFinder(tester, trayTile7, cell22);
      expect(find.descendant(of: cell22, matching: find.text('7')), findsOneWidget);

      // Long drag from tray across entire board to row 0
      await dragFinderToFinder(tester, trayTile5, cell02);
      expect(find.descendant(of: cell02, matching: find.text('5')), findsOneWidget);
    });

    testWidgets('13. Fast quick drag between tray and puzzle cell places tile reliably', (tester) async {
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

      final trayTile7 = find.byKey(const Key('tray_tile_tile_1_7'));
      final cell12 = find.byKey(const Key('cell_1_2'));

      // Fast drag: rapid pointer movement
      final gesture = await tester.startGesture(tester.getCenter(trayTile7));
      final start = tester.getCenter(trayTile7);
      final end = tester.getCenter(cell12);

      // Quick 3-step interpolation without waiting
      await gesture.moveTo(Offset.lerp(start, end, 0.33)!);
      await tester.pump();
      await gesture.moveTo(Offset.lerp(start, end, 0.66)!);
      await tester.pump();
      await gesture.moveTo(end);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.descendant(of: cell12, matching: find.text('7')), findsOneWidget);
    });

    testWidgets('14. Drag-and-drop and tap-to-place work side-by-side without gesture conflict', (tester) async {
      await setupPortraitDevice(tester);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: PuzzleScreen(
            difficulty: DifficultyTier.easy,
            levelNumber: 99,
            customLevel: createTwoBlankLevel(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final trayTile7 = find.byKey(const Key('tray_tile_tile_1_7'));
      final trayTile5 = find.byKey(const Key('tray_tile_tile_2_5'));
      final cell02 = find.byKey(const Key('cell_0_2'));
      final cell22 = find.byKey(const Key('cell_2_2'));

      // Action 1: Drag tile 7 to cell (2, 2)
      await dragFinderToFinder(tester, trayTile7, cell22);
      expect(find.descendant(of: cell22, matching: find.text('7')), findsOneWidget);

      // Action 2: Tap-to-place tile 5 to cell (0, 2)
      await tester.tap(cell02); // select cell
      await tester.pumpAndSettle();
      await tester.tap(trayTile5); // tap tray tile
      await tester.pumpAndSettle();
      expect(find.descendant(of: cell02, matching: find.text('5')), findsOneWidget);

      // Action 3: Tap placed cell (2, 2) returns tile 7 to tray (leaving cell selected)
      await tester.tap(cell22);
      await tester.pumpAndSettle();
      expect(find.descendant(of: cell22, matching: find.text('?')), findsOneWidget);

      // Tap tray tile 7 places it back into selected cell (2, 2)
      await tester.tap(trayTile7);
      await tester.pumpAndSettle();
      expect(find.descendant(of: cell22, matching: find.text('7')), findsOneWidget);
    });
  });
}
