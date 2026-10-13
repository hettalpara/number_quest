import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/domain/rules/star_rating.dart';

void main() {
  group('StarRatingRule - Star Calculation Specifications', () {
    test('Perfect game (0 hints, 0 mistakes) awards 3 stars', () {
      final stars = StarRatingRule.calculate(hintsUsed: 0, mistakesCount: 0);
      expect(stars, 3);
      expect(StarRatingRule.descriptionFor(stars), contains('Flawless'));
    });

    test('1 hint and 0 mistakes awards 2 stars', () {
      final stars = StarRatingRule.calculate(hintsUsed: 1, mistakesCount: 0);
      expect(stars, 2);
    });

    test('0 hints and 1 mistake awards 2 stars', () {
      final stars = StarRatingRule.calculate(hintsUsed: 0, mistakesCount: 1);
      expect(stars, 2);
    });

    test('1 hint and 2 mistakes awards 2 stars (boundary condition)', () {
      final stars = StarRatingRule.calculate(hintsUsed: 1, mistakesCount: 2);
      expect(stars, 2);
      expect(StarRatingRule.descriptionFor(stars), contains('Great'));
    });

    test('2 hints awards 1 star (exceeds 2-star hint allowance)', () {
      final stars = StarRatingRule.calculate(hintsUsed: 2, mistakesCount: 0);
      expect(stars, 1);
      expect(StarRatingRule.descriptionFor(stars), contains('Completed'));
    });

    test('3 mistakes awards 1 star (exceeds 2-star mistake allowance)', () {
      final stars = StarRatingRule.calculate(hintsUsed: 0, mistakesCount: 3);
      expect(stars, 1);
    });

    test(
      'Many hints and mistakes still awards minimum 1 star for completion',
      () {
        final stars = StarRatingRule.calculate(
          hintsUsed: 10,
          mistakesCount: 15,
        );
        expect(stars, 1);
      },
    );

    test('Negative values are normalized safely to 0', () {
      final stars = StarRatingRule.calculate(hintsUsed: -1, mistakesCount: -5);
      expect(stars, 3);
    });
  });
}
