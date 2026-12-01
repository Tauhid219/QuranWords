/// Same normalisation as the backend's App\Support\Arabic::plain():
/// strips harakat, Quranic marks and tatweel, and unifies alef variants,
/// so "ٱسْمِ", "اسْم" and "اسم" compare equal.
String arabicPlain(String text) {
  var s = text.replaceAll(
    RegExp('[ً-ٰٟۖ-ۭـ]'),
    '',
  );
  s = s.replaceAll(RegExp('[ٱأإآ]'), 'ا');
  return s.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// A span of an ayah, flagged when it is the word being taught.
class AyahPart {
  const AyahPart(this.text, {this.highlight = false});
  final String text;
  final bool highlight;
}

/// Splits [ayah] into parts, marking every token whose plain form equals the
/// plain form of [wordForm]. Falls back to a single un-highlighted part.
List<AyahPart> splitAyahForHighlight(String ayah, String? wordForm) {
  if (wordForm == null || wordForm.trim().isEmpty) return [AyahPart(ayah)];

  final target = arabicPlain(wordForm);
  final tokens = ayah.split(' ');
  final parts = <AyahPart>[];
  var found = false;

  for (var i = 0; i < tokens.length; i++) {
    final isMatch = arabicPlain(tokens[i]) == target;
    found = found || isMatch;
    parts.add(AyahPart(tokens[i], highlight: isMatch));
    if (i < tokens.length - 1) parts.add(const AyahPart(' '));
  }

  return found ? parts : [AyahPart(ayah)];
}
