import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/data/repositories/level_repository.dart';
import 'package:number_quest/domain/domain.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AssetLevelRepository - Bundled Asset Loading', () {
    late AssetLevelRepository repository;

    setUp(() {
      repository = AssetLevelRepository();
    });

    test('loads and validates valid_unique_level.json asset', () async {
      final level = await repository.loadLevel(
        'assets/levels/valid_unique_level.json',
      );

      expect(level.id, equals(1));
      expect(level.difficulty, equals('Easy'));
      expect(level.strips.length, equals(2));
      expect(level.blankCount, equals(1));
      expect(level.tray, equals([14, 7, 21, 5]));

      // Verify with solver
      expect(PuzzleSolver.isUniquelySolvable(level), isTrue);
    });

    test('loads and validates impossible_level.json asset', () async {
      final level = await repository.loadLevel(
        'assets/levels/impossible_level.json',
      );

      expect(level.id, equals(2));
      expect(PuzzleSolver.countSolutions(level), equals(0));
    });

    test('loads and validates ambiguous_level.json asset', () async {
      final level = await repository.loadLevel(
        'assets/levels/ambiguous_level.json',
      );

      expect(level.id, equals(3));
      expect(PuzzleSolver.countSolutions(level), equals(2));
      expect(PuzzleSolver.isUniquelySolvable(level), isFalse);
    });

    test(
      'rejects malformed_level.json with LevelValidationException',
      () async {
        expect(
          () => repository.loadLevel('assets/levels/malformed_level.json'),
          throwsA(isA<LevelValidationException>()),
        );
      },
    );

    test(
      'throws LevelValidationException for nonexistent asset path',
      () async {
        expect(
          () => repository.loadLevel('assets/levels/nonexistent_file.json'),
          throwsA(isA<LevelValidationException>()),
        );
      },
    );

    test('tryLoadLevel returns null for invalid or missing asset', () async {
      final missing = await repository.tryLoadLevel(
        'assets/levels/missing.json',
      );
      expect(missing, isNull);

      final malformed = await repository.tryLoadLevel(
        'assets/levels/malformed_level.json',
      );
      expect(malformed, isNull);
    });
  });
}
