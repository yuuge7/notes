/// Fractional indexing over the alphabet `a`-`z`.
///
/// A note's position is a string that sorts lexicographically. Inserting
/// between two neighbours means generating a string that sits between their
/// keys, so a drag-reorder writes exactly one row and never renumbers the
/// table. Keys grow one character at a time under repeated subdivision, which
/// is fine: reordering the same gap 20 times costs 20 characters.
abstract final class SortKey {
  /// Character before `a`, used as the lower bound of an open range.
  static const int _below = 96;

  /// Character after `z`, used as the upper bound of an open range.
  static const int _above = 123;

  /// The key for the first item in an empty list.
  static const String first = 'n';

  /// A key that sorts between [prev] and [next].
  ///
  /// Pass an empty string for an open end: `between('', 'm')` yields a key
  /// before `m`, `between('m', '')` one after it.
  static String between(String prev, String next) {
    if (prev.isEmpty && next.isEmpty) return first;
    if (prev.isEmpty) return before(next);
    if (next.isEmpty) return after(prev);
    return _halve(prev, next);
  }

  /// The key halfway between [prev] and [next], either of which may be open.
  static String _halve(String prev, String next) {
    assert(
      prev.isEmpty || next.isEmpty || prev.compareTo(next) < 0,
      'prev must sort before next, got "$prev" and "$next"',
    );

    var p = 0;
    var n = 0;
    var pos = 0;

    // Walk past the shared prefix.
    while (p == n) {
      p = pos < prev.length ? prev.codeUnitAt(pos) : _below;
      n = pos < next.length ? next.codeUnitAt(pos) : _above;
      pos++;
    }

    var result = prev.substring(0, pos - 1);

    if (p == _below) {
      // prev ran out. Copy leading 'a's from next so we stay above prev.
      while (n == 97) {
        n = pos < next.length ? next.codeUnitAt(pos++) : _above;
        result += 'a';
      }
      if (n == 98) {
        result += 'a';
        n = _above;
      }
    } else if (p + 1 == n) {
      // The two keys are adjacent. Extend prev instead of splitting.
      result += String.fromCharCode(p);
      n = _above;
      while ((p = pos < prev.length ? prev.codeUnitAt(pos++) : _below) == 122) {
        result += 'z';
      }
    }

    // Round up. Rounding down can produce a key ending in 'a', and no key
    // sorts between such a key and its prefix, so the next insert above it
    // would land in the wrong place.
    return result + String.fromCharCode((p + n + 1) ~/ 2);
  }

  /// [count] keys in ascending order, all between [after] and [before], with
  /// an empty string for an open end.
  ///
  /// Each key halves the gap left to it, so the keys stay short however many
  /// are placed: a thousand fit in three characters. Placing them one after
  /// another would add a character every few keys.
  static List<String> spread(
    int count, {
    String after = '',
    String before = '',
  }) {
    final keys = List.filled(count, '');
    void fill(int low, int high, String prev, String next) {
      if (low > high) return;
      final middle = (low + high) ~/ 2;
      final key = _halve(prev, next);
      keys[middle] = key;
      fill(low, middle - 1, prev, key);
      fill(middle + 1, high, key, next);
    }

    fill(0, count - 1, after, before);
    return keys;
  }

  /// How many characters an open end is counted in; see [before].
  static const int _step = 4;

  /// A key that sorts before [key].
  ///
  /// Counts down one from the first characters of [key], rather than halving
  /// the space below it: every new note takes a key before all others, and
  /// halving would add a character every few notes, for good. Counting takes
  /// hundreds of thousands of notes to add four.
  static String before(String key) {
    final digits = _head(key, unless: 97);
    do {
      _count(digits, -1);
    } while (digits.last == 97 && digits.any((digit) => digit != 97));
    final counted = String.fromCharCodes(digits);
    // Counted all the way down: carry on in the space below, from its top.
    return digits.last == 97 ? '$counted${'z' * _step}' : counted;
  }

  /// A key that sorts after [key], counting up as [before] counts down.
  static String after(String key) {
    final digits = _head(key, unless: 122);
    do {
      _count(digits, 1);
    } while (digits.last == 97);
    return String.fromCharCodes(digits);
  }

  /// The start of [key], filled out with `a`s to a whole number of steps, and
  /// long enough to hold a character other than [unless], so that there is
  /// room to count.
  static List<int> _head(String key, {required int unless}) {
    var length = _step;
    while (true) {
      final digits = [
        for (var i = 0; i < length; i++)
          if (i < key.length) key.codeUnitAt(i) else 97,
      ];
      if (digits.any((digit) => digit != unless)) return digits;
      length += _step;
    }
  }

  /// Adds [by], one up or one down, to [digits] read as a number.
  static void _count(List<int> digits, int by) {
    for (var i = digits.length - 1; i >= 0; i--) {
      digits[i] += by;
      if (digits[i] >= 97 && digits[i] <= 122) return;
      digits[i] = by > 0 ? 97 : 122;
    }
  }
}
