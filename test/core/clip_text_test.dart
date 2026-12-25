import 'package:flutter_test/flutter_test.dart';
import 'package:notes/core/util/clip_text.dart';

void main() {
  test('text within the limit is left alone', () {
    expect(clipText('Oat milk', 8), 'Oat milk');
  });

  test('longer text is cut at the limit', () {
    expect(clipText('Oat milk', 3), 'Oat');
  });

  test('an emoji on the limit is left out whole, not cut in half', () {
    expect(clipText('Oat 🥛 milk', 5), 'Oat ');
    expect(clipText('Oat 🥛 milk', 6), 'Oat 🥛');
  });
}
