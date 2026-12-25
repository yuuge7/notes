/// The start of [text], at most [limit] UTF-16 units long.
///
/// Never cuts between the two halves of an emoji or another character
/// outside the basic plane: half of one is not valid text, and shows as a
/// replacement mark or fails to encode where it is sent on.
String clipText(String text, int limit) {
  if (text.length <= limit) return text;
  final splits =
      limit > 0 && _isHigh(text.codeUnitAt(limit - 1)) && _isLow(text.codeUnitAt(limit));
  return text.substring(0, splits ? limit - 1 : limit);
}

bool _isHigh(int unit) => unit & 0xFC00 == 0xD800;

bool _isLow(int unit) => unit & 0xFC00 == 0xDC00;
