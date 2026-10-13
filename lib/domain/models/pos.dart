/// Immutable 2D grid position coordinates (row, column).
class Pos {
  final int r;
  final int c;

  const Pos(this.r, this.c);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Pos &&
          runtimeType == other.runtimeType &&
          r == other.r &&
          c == other.c;

  @override
  int get hashCode => r * 1000 + c;

  @override
  String toString() => 'Pos($r, $c)';
}
