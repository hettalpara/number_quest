/// Star calculation rules as defined in the Crossmath Game Blueprint:
/// - 3 stars: Perfect solve (no hints used and 0 incorrect equation submissions).
/// - 2 stars: 1 hint used or a few minor mistakes (up to 2).
/// - 1 star: Puzzle completed.
abstract final class StarRatingRule {
  static const int maxStars = 3;

  /// Calculates star rating earned for completing a level.
  static int calculate({
    required int hintsUsed,
    required int mistakesCount,
  }) {
    if (hintsUsed == 0 && mistakesCount == 0) {
      return 3;
    }
    if (hintsUsed <= 1 && mistakesCount <= 2) {
      return 2;
    }
    return 1;
  }
}
