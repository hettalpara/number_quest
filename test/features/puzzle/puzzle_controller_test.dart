import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/domain/domain.dart';
import 'package:number_quest/features/puzzle/puzzle_controller.dart';
import 'package:number_quest/features/puzzle/sample_level.dart';

void main() {
  group('PuzzleController - State Management & Moves', () {
    late PuzzleController controller;

    setUp(() {
      controller = PuzzleController(createSamplePuzzleLevel());
    });

    test('initial state has correct defaults', () {
      final state = controller.state;
      expect(state.level.rows, equals(6));
      expect(state.level.cols, equals(5));
      expect(state.won, isFalse);
      expect(state.canUndo, isFalse);
      expect(state.history, isEmpty);

      // Blank at Pos(1, 2) is auto-selected initially
      expect(state.selectedPos, equals(const Pos(1, 2)));

      // All 4 tray tiles are available (isPlaced == false)
      expect(state.trayTiles.length, equals(4));
      expect(state.trayTiles.every((t) => !t.isPlaced), isTrue);

      // Both intersecting strips are incomplete initially
      expect(
        state.stripStates.values,
        everyElement(equals(StripState.incomplete)),
      );
    });

    test('selecting an invalid or fixed cell does not corrupt selection', () {
      // Pos(1, 0) is fixed cell with value 2
      controller.selectCell(const Pos(1, 0));
      expect(
        controller.state.selectedPos,
        equals(const Pos(1, 2)),
      ); // Remains at Pos(1, 2)

      // Pos(0, 0) is empty cell
      controller.selectCell(const Pos(0, 0));
      expect(controller.state.selectedPos, equals(const Pos(1, 2)));
    });

    test(
      'placing a tray number updates board, tray availability, and strips',
      () {
        final tile14 = controller.state.trayTiles.firstWhere(
          (t) => t.value == 14,
        );

        // Place 14 into the selected Pos(1, 2)
        controller.placeTile(tile14);

        final state = controller.state;
        expect(state.level.grid[1][2].placed, equals(14));

        // The tile instance is now marked isPlaced
        final updatedTile14 = state.trayTiles.firstWhere(
          (t) => t.id == tile14.id,
        );
        expect(updatedTile14.isPlaced, isTrue);

        // Other tiles remain available
        final otherTiles = state.trayTiles.where((t) => t.id != tile14.id);
        expect(otherTiles.every((t) => !t.isPlaced), isTrue);

        // Both strips (2 * 14 = 28 and 14 + 18 = 32) are now correct!
        expect(
          state.stripStates.values,
          everyElement(equals(StripState.correct)),
        );
        expect(state.won, isTrue);
        expect(state.canUndo, isTrue);
      },
    );

    test(
      'placing a wrong tray number evaluates both intersecting strips as wrong',
      () {
        final tile7 = controller.state.trayTiles.firstWhere(
          (t) => t.value == 7,
        );

        // Place 7 into Pos(1, 2)
        controller.placeTile(tile7);

        final state = controller.state;
        expect(state.level.grid[1][2].placed, equals(7));

        // Both strips evaluate to wrong (2 * 7 != 28 and 7 + 18 != 32)
        expect(
          state.stripStates.values,
          everyElement(equals(StripState.wrong)),
        );
        expect(state.won, isFalse);
      },
    );

    test(
      'tapping a filled cell returns its tile to tray and leaves it selected',
      () {
        final tile7 = controller.state.trayTiles.firstWhere(
          (t) => t.value == 7,
        );
        controller.placeTile(tile7);
        expect(controller.state.level.grid[1][2].placed, equals(7));

        // Tap the filled blank cell at Pos(1, 2)
        controller.selectCell(const Pos(1, 2));

        final state = controller.state;
        expect(state.level.grid[1][2].placed, isNull);
        expect(state.selectedPos, equals(const Pos(1, 2)));

        // Tile 7 is restored to available in the tray
        final restoredTile = state.trayTiles.firstWhere(
          (t) => t.id == tile7.id,
        );
        expect(restoredTile.isPlaced, isFalse);

        // Strips return to incomplete
        expect(
          state.stripStates.values,
          everyElement(equals(StripState.incomplete)),
        );
      },
    );

    test('undo restores previous board and tray state', () {
      final tile7 = controller.state.trayTiles.firstWhere((t) => t.value == 7);
      controller.placeTile(tile7);
      expect(controller.state.canUndo, isTrue);

      controller.undo();

      final state = controller.state;
      expect(state.level.grid[1][2].placed, isNull);
      expect(state.canUndo, isFalse);
      expect(state.selectedPos, equals(const Pos(1, 2)));

      final restoredTile = state.trayTiles.firstWhere((t) => t.id == tile7.id);
      expect(restoredTile.isPlaced, isFalse);
    });

    test('undo restores replaced tile when a move replaced an existing placed tile', () {
      final tile7 = controller.state.trayTiles.firstWhere((t) => t.value == 7);
      controller.placeTile(tile7);
      expect(controller.state.level.grid[1][2].placed, equals(7));

      // Explicitly select Pos(1, 2) to test replacing 7 with 14
      controller.setSelectedPos(const Pos(1, 2));

      final tile14 = controller.state.trayTiles.firstWhere(
        (t) => t.value == 14,
      );
      controller.placeTile(tile14);

      expect(controller.state.level.grid[1][2].placed, equals(14));

      // Undo should restore 7 to the cell and return 14 to tray
      controller.undo();
      expect(controller.state.level.grid[1][2].placed, equals(7));
      expect(
        controller.state.trayTiles
            .firstWhere((t) => t.id == tile14.id)
            .isPlaced,
        isFalse,
      );
    });

    test('restart restores all initial blanks and resets win state', () {
      final tile14 = controller.state.trayTiles.firstWhere(
        (t) => t.value == 14,
      );
      controller.placeTile(tile14);
      expect(controller.state.won, isTrue);

      controller.restart();

      final state = controller.state;
      expect(state.won, isFalse);
      expect(state.canUndo, isFalse);
      expect(state.level.grid[1][2].placed, isNull);
      expect(state.selectedPos, equals(const Pos(1, 2)));
      expect(state.trayTiles.every((t) => !t.isPlaced), isTrue);
    });

    test('handles duplicate tray values as distinct tile instances', () {
      // Create level with duplicate tray values: [14, 14, 7]
      final duplicateLevel = Level(
        id: 2,
        difficulty: 'Easy',
        rows: 6,
        cols: 5,
        grid: createSamplePuzzleLevel().grid,
        strips: createSamplePuzzleLevel().strips,
        tray: [14, 14, 7],
      );

      final dupController = PuzzleController(duplicateLevel);
      final tiles = dupController.state.trayTiles;
      expect(tiles.length, equals(3));
      expect(tiles[0].value, equals(14));
      expect(tiles[1].value, equals(14));
      expect(tiles[0].id, isNot(equals(tiles[1].id)));

      // Place the first 14
      dupController.placeTile(tiles[0]);

      // First tile is placed, second tile with value 14 remains available!
      expect(dupController.state.trayTiles[0].isPlaced, isTrue);
      expect(dupController.state.trayTiles[1].isPlaced, isFalse);
    });
  });
}
