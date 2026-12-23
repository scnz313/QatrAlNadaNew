/// Cleans known Shamela split-boundary artifacts without altering Ibn Hisham's wording.
///
/// The three restored leading letters were literally cut off by automated chapter
/// splitting in the source JSON (`data.json`):
/// - Chapter 47 (id 47): `َذَا الْفَصْل` -> `هَذَا الْفَصْل`
/// - Chapter 52 (id 52): `َالْمَفْعُول لَهُ` -> `وَالْمَفْعُول لَهُ`
/// - Chapter 72 (id 72): `لنَّعْت` -> `النَّعْت`
///
/// This restoration is transparently documented inside the app's Editorial Note screen.
class BookContentParser {
  BookContentParser._();

  static const Map<int, String> _leadingPrefixFixes = {
    47: 'ه',
    52: 'و',
    72: 'ا',
  };

  /// Splits raw chapter text into clean trimmed paragraphs and restores the 3
  /// clipped initial letters when present.
  static List<String> parseParagraphs(int chapterId, String rawContent) {
    final normalized = rawContent
        .replaceAll('\t', ' ')
        .replaceAll(RegExp(r' {2,}'), ' ')
        .trim();

    if (normalized.isEmpty) return const [];

    final paras = normalized
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (paras.isEmpty) return const [];

    final fix = _leadingPrefixFixes[chapterId];
    if (fix != null) {
      final first = paras[0];
      if (chapterId == 47 && first.startsWith('\u064Eذَا')) {
        paras[0] = '$fix$first';
      } else if (chapterId == 52 && first.startsWith('\u064Eالْمَفْعُول')) {
        paras[0] = '$fix$first';
      } else if (chapterId == 72 && first.startsWith('لنَّعْت')) {
        paras[0] = '$fix$first';
      }
    }

    return paras;
  }

  /// Detects if a paragraph is predominantly a Qur'anic/citation short line or classical
  /// poetic *shāhid* cue, helping render subtle visual breathing room without inventing text.
  static bool isShortQuoteOrVerse(String paragraph) {
    final len = paragraph.length;
    if (len < 22 || len > 160) return false;
    return paragraph.startsWith('وَقَوْل') ||
        paragraph.startsWith('قَالَ الشَّاعِر') ||
        paragraph.startsWith('قَالَ الشَّاعِر') ||
        (paragraph.startsWith('(') && paragraph.endsWith(')'));
  }
}
