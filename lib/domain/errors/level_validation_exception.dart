/// Exception thrown when a level JSON or structure fails validation.
class LevelValidationException implements Exception {
  final String message;

  const LevelValidationException(this.message);

  @override
  String toString() => 'LevelValidationException: $message';
}
