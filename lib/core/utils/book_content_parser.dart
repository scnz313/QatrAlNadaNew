/// Kind of display segment produced from a canonical *Sharḥ* paragraph without
/// altering, adding, or omitting a single word of Ibn Hishām's original text.
enum TextSegmentKind {
  prose,
  heading,
  question,
  answer,
  note,
  citation,
  verse,
}

/// A display-time segment of a canonical paragraph.
/// Joining all segments for a paragraph with a single space reproduces the
/// exact normalized paragraph text verbatim.
class TextSegment {
  final TextSegmentKind kind;
  final String text;

  /// Inclusive start offset into the canonical trimmed paragraph.
  final int startInRaw;

  /// Exclusive end offset into the canonical trimmed paragraph.
  final int endInRaw;

  const TextSegment({
    required this.kind,
    required this.text,
    this.startInRaw = 0,
    int? endInRaw,
  }) : endInRaw = endInRaw ?? (startInRaw + text.length);
}

/// Cleans known Shamela split-boundary artifacts and optionally breaks dense
/// classical Arabic wall-of-text paragraphs at verified discourse transitions
/// (e.g. `فَإِنْ قُلْتَ`, `قُلْتُ`, `وَالثَّانِي`, `وَأَمَّا`, `تَنْبِيهٌ`, `قَالَ تَعَالَى`)
/// strictly at display time without modifying Ibn Hishām's wording.
///
/// The three restored leading letters were clipped by automated chapter
/// splitting in `assets/data.json`:
/// - Chapter 47 (id 47): `َذَا الْفَصْل` -> `هَذَا الْفَصْل`
/// - Chapter 52 (id 52): `َالْمَفْعُول لَهُ` -> `وَالْمَفْعُول لَهُ`
/// - Chapter 72 (id 72): `لنَّعْت` -> `النَّعْت`
class BookContentParser {
  BookContentParser._();

  static const Map<int, String> _leadingPrefixFixes = {
    47: 'ه',
    52: 'و',
    72: 'ا',
  };

  static final RegExp _diacriticsRegex = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06DC\u06DF-\u06E4\u06E7\u06E8\u06EA-\u06ED\u0640]',
  );

  static const Set<String> _blockPrevTokens = {
    'القسم',
    'النوع',
    'المفعول',
    'المعني',
    'الجزء',
    'الحرف',
    'الوجه',
    'المثال',
    'الشرط',
    'الباب',
    'العله',
    'الامر',
    'الضرب',
    'الشاهد',
    'في',
    'من',
    'الي',
    'علي',
    'عن',
    'نحو',
    'وذلك',
    'مثل',
    'او',
    'بين',
    'ان',
    'هو',
    'هي',
    'وهو',
    'وهي',
    'احدها',
    'احدهما',
    'الاول',
    'الثاني',
    'الثالث',
    'الرابع',
    'الخامس',
    'السادس',
    'السابع',
    'الموضع',
    'القول',
    'الفصل',
    'الصنف',
    'كقوله',
    'وقوله',
  };

  static const Set<String> _singleStartHeadings = {
    'احدهما',
    'احدها',
    'احداهما',
    'احداها',
    'والثاني',
    'والثانيه',
    'والثالث',
    'والثالثه',
    'والرابع',
    'والرابعه',
    'والخامس',
    'والخامسه',
    'والسادس',
    'والسادسه',
    'والسابع',
    'والسابعه',
    'والثامن',
    'والثامنه',
    'والتاسع',
    'والتاسعه',
    'والعاشر',
  };

  static const Set<String> _singleStartAnswers = {
    'والجواب',
    'فالجواب',
    'الجواب',
  };

  static const Set<String> _singleStartNotes = {
    'تنبيه',
    'فائده',
    'خاتمه',
    'والحاصل',
  };

  static const Set<String> _numberedNouns = {
    'الحاله',
    'القسم',
    'النوع',
    'الضرب',
    'الشرط',
    'المرتبه',
    'الدرجه',
    'المساله',
  };

  static const Set<String> _ordinals = {
    'الاول',
    'الاولي',
    'الثاني',
    'الثانيه',
    'الثالث',
    'الثالثه',
    'الرابع',
    'الرابعه',
    'الخامس',
    'الخامسه',
    'السادس',
    'السادسه',
    'السابع',
    'السابعه',
  };

  static const Set<String> _citationBlockPrev = {
    'نحو',
    'وذلك',
    'مثل',
    'كقوله',
    'في',
    'من',
    'الي',
    'علي',
    'عن',
    'او',
    'و',
    'بل',
    'ان',
  };

  /// Normalizes a single Arabic token for transition-marker matching.
  static String _normWord(String word) {
    final s = word.replaceAll(_diacriticsRegex, '');
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final ch = s[i];
      switch (ch) {
        case 'أ':
        case 'إ':
        case 'آ':
        case 'ٱ':
          buf.write('ا');
          break;
        case 'ى':
          buf.write('ي');
          break;
        case 'ة':
          buf.write('ه');
          break;
        default:
          buf.write(ch);
      }
    }
    return buf.toString();
  }

  /// Splits raw chapter text into clean trimmed paragraphs and restores the 3
  /// clipped initial letters when present. Canonical paragraph indices are
  /// preserved so saved highlights, bookmarks, and Matn tags remain stable.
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

  /// Segments a single *Sharḥ* paragraph into readable, zero-data-loss blocks
  /// at verified classical Arabic discourse markers. Short paragraphs are
  /// returned as a single `prose` segment.
  static List<TextSegment> segmentSharhParagraph(String rawParagraph) {
    final clean = rawParagraph.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (clean.isEmpty) return const [];

    if (isShortQuoteOrVerse(clean)) {
      return [
        TextSegment(
          kind: TextSegmentKind.verse,
          text: clean,
          startInRaw: 0,
          endInRaw: clean.length,
        ),
      ];
    }

    final words = clean.split(' ');
    if (words.length < 32) {
      return [
        TextSegment(
          kind: TextSegmentKind.prose,
          text: clean,
          startInRaw: 0,
          endInRaw: clean.length,
        ),
      ];
    }

    final norm = words.map(_normWord).toList(growable: false);
    final segments = <TextSegment>[];
    final buffer = <String>[];
    var currentKind = TextSegmentKind.prose;
    var currentChars = 0;
    var segStart = 0;
    var cursor = 0;
    var awaitingAnswer = false;

    void flush() {
      if (buffer.isNotEmpty) {
        final joined = buffer.join(' ');
        segments.add(
          TextSegment(
            kind: currentKind,
            text: joined,
            startInRaw: segStart,
            endInRaw: segStart + joined.length,
          ),
        );
        buffer.clear();
        currentChars = 0;
      }
    }

    for (int i = 0; i < words.length; i++) {
      final w = words[i];
      final wn = norm[i];
      final wnNext = i + 1 < norm.length ? norm[i + 1] : '';
      final wnNext2 = i + 2 < norm.length ? norm[i + 2] : '';
      final prevN = i > 0 ? norm[i - 1] : '';
      TextSegmentKind? nextKind;

      if (i > 0) {
        // Explicit objection -> reply dialogue pair (`فإن قلت ... قلت ...`).
        if (currentChars >= 60 && wn == 'فان' && wnNext == 'قلت') {
          nextKind = TextSegmentKind.question;
          awaitingAnswer = true;
        } else if (awaitingAnswer && currentChars >= 24 && wn == 'قلت') {
          nextKind = TextSegmentKind.answer;
          awaitingAnswer = false;
        } else if (currentChars >= 100 &&
            _singleStartAnswers.contains(wn) &&
            !_blockPrevTokens.contains(prevN)) {
          nextKind = TextSegmentKind.answer;
          awaitingAnswer = false;
        } else if (currentChars >= 100 &&
            _singleStartNotes.contains(wn) &&
            !_blockPrevTokens.contains(prevN)) {
          nextKind = TextSegmentKind.note;
        } else if (currentChars >= 110 &&
            _numberedNouns.contains(wn) &&
            _ordinals.contains(wnNext) &&
            !_citationBlockPrev.contains(prevN)) {
          nextKind = TextSegmentKind.heading;
        } else if (currentChars >= 140 &&
            _singleStartHeadings.contains(wn) &&
            !_blockPrevTokens.contains(prevN)) {
          nextKind = TextSegmentKind.heading;
        } else if (currentChars >= 190 &&
            !_citationBlockPrev.contains(prevN) &&
            ((wn == 'قال' && wnNext == 'تعالي') ||
                (wn == 'قال' && wnNext == 'الله' && wnNext2 == 'تعالي'))) {
          nextKind = TextSegmentKind.citation;
        } else if (currentChars >= 190 &&
            !_citationBlockPrev.contains(prevN) &&
            ((wn == 'قال' &&
                    (wnNext == 'الشاعر' ||
                        wnNext == 'الراجز' ||
                        wnNext == 'الاخر')) ||
                wn == 'انشد')) {
          nextKind = TextSegmentKind.verse;
        } else if (currentChars >= 220 &&
            (wn == 'واما' || wn == 'فاما' || wn == 'اما') &&
            prevN != 'ان' &&
            prevN != 'اذا' &&
            wnNext != 'بعد') {
          nextKind = TextSegmentKind.heading;
        }
      }

      if (nextKind != null) {
        flush();
        currentKind = nextKind;
        segStart = cursor;
      }

      buffer.add(w);
      currentChars += w.length + 1;
      cursor += w.length + 1;
    }

    flush();
    return segments;
  }

  /// Detects if a standalone short paragraph is a citation or poetic *shāhid* cue.
  static bool isShortQuoteOrVerse(String paragraph) {
    final len = paragraph.length;
    if (len < 22 || len > 160) return false;
    return paragraph.startsWith('وَقَوْل') ||
        paragraph.startsWith('قَالَ الشَّاعِر') ||
        paragraph.startsWith('قَالَ الشَّاعِر') ||
        (paragraph.startsWith('(') && paragraph.endsWith(')'));
  }
}
