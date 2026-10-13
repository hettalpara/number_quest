/// Star calculation rules as defined in the Crossmath Game Blueprint:
/// - 3 stars: Perfect solve (no hints used and 0 incorrect equation submissions).
/// - 2 stars: 1 hint used or a few minor mistakes (up to 2).
/// - 1 star: Puzzle completed.
abstract final class StarRatingRule {
  static const int maxStars = 3;

  /// Calculates star rating earned for completing a level.
  static int calculate({required int hintsUsed, required int mistakesCount}) {
    final sanitizedHints = hintsUsed < 0 ? 0 : hintsUsed;
    final sanitizedMistakes = mistakesCount < 0 ? 0 : mistakesCount;

    if (sanitizedHints == 0 && sanitizedMistakes == 0) {
      return 3;
    }
    if (sanitizedHints <= 1 && sanitizedMistakes <= 2) {
      return 2;
    }
    return 1;
  }

  /// User-facing descriptive praise based on earned stars.
  static String descriptionFor(int stars) {
    switch (stars) {
      case 3:
        return 'Flawless Victory! Perfect solve without hints or errors.';
      case 2:
        return 'Great Job! Completed with minimal assistance.';
      case 1:
      default:
        return 'Completed! Puzzle solved.';
    }
  }
}
