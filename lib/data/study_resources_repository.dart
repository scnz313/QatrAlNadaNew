import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/arabic_text_utils.dart';

/// Curated classical Arabic grammar (*Naḥw*) glossary entry.
@immutable
class NahwGlossaryEntry {
  final String key;
  final String arabic;
  final String transliteration;
  final String english;
  final String definition;
  final int chapterId;

  const NahwGlossaryEntry({
    required this.key,
    required this.arabic,
    required this.transliteration,
    required this.english,
    required this.definition,
    required this.chapterId,
  });

  factory NahwGlossaryEntry.fromJson(Map<String, dynamic> json) =>
      NahwGlossaryEntry(
        key: json['key'] as String? ?? '',
        arabic: json['ar'] as String? ?? '',
        transliteration: json['tr'] as String? ?? '',
        english: json['en'] as String? ?? '',
        definition: json['def'] as String? ?? '',
        chapterId: json['ch'] as int? ?? 1,
      );
}

/// Compact offline dictionary entry (Wiktionary Arabic→English via Kaikki.org, CC BY-SA 4.0).
@immutable
class LexiconEntry {
  final String vocalized;
  final String pos;
  final List<String> glosses;
  final String? root;

  const LexiconEntry({
    required this.vocalized,
    required this.pos,
    required this.glosses,
    this.root,
  });

  factory LexiconEntry.fromJson(Map<String, dynamic> json) {
    final g = (json['g'] as List?)?.whereType<String>().toList() ?? const [];
    return LexiconEntry(
      vocalized: json['w'] as String? ?? '',
      pos: json['p'] as String? ?? 'word',
      glosses: g,
      root: json['r'] as String?,
    );
  }
}

/// Result returned when a reader taps any Arabic word.
@immutable
class WordLookupResult {
  final String surfaceWord;
  final String matchedKey;
  final bool matchedViaStem;
  final NahwGlossaryEntry? glossaryTerm;
  final List<LexiconEntry> dictionaryEntries;

  const WordLookupResult({
    required this.surfaceWord,
    required this.matchedKey,
    required this.matchedViaStem,
    this.glossaryTerm,
    this.dictionaryEntries = const [],
  });

  bool get hasResults => glossaryTerm != null || dictionaryEntries.isNotEmpty;
}

/// Pilot AI-assisted paragraph translation + optional word-by-word glosses.
@immutable
class ParagraphTranslation {
  final int chapterIndex;
  final int paragraphIndex;
  final String english;

  /// Interlinear word-by-word glosses: `[arabicWord, shortEnglishGloss]`.
  final List<(String, String)> wordGlosses;

  const ParagraphTranslation({
    required this.chapterIndex,
    required this.paragraphIndex,
    required this.english,
    this.wordGlosses = const [],
  });

  factory ParagraphTranslation.fromJson(
    int chapterIndex,
    int paragraphIndex,
    Map<String, dynamic> json,
  ) {
    final rawWbw = json['wbw'] as List? ?? const [];
    final pairs = <(String, String)>[];
    for (final item in rawWbw) {
      if (item is List && item.length >= 2) {
        pairs.add(('${item[0]}', '${item[1]}'));
      }
    }
    return ParagraphTranslation(
      chapterIndex: chapterIndex,
      paragraphIndex: paragraphIndex,
      english: json['en'] as String? ?? '',
      wordGlosses: pairs,
    );
  }
}

/// Loads & queries all offline English study resources (zero network calls):
/// 1. `assets/nahw_glossary.json` — curated classical grammar terminology.
/// 2. `assets/lexicon_ar_en.json` — Kaikki.org Wiktionary Arabic→English (CC BY-SA 4.0).
/// 3. `assets/translations/en_pilot.json` — AI-assisted draft (all 90 chapters, 391 paragraphs).
class StudyResources {
  final Map<String, NahwGlossaryEntry> glossary;
  final Map<String, List<LexiconEntry>> lexicon;
  final Map<String, ParagraphTranslation> translations; // key: "$chIdx:$pIdx"
  final String translationStatus;

  const StudyResources({
    this.glossary = const {},
    this.lexicon = const {},
    this.translations = const {},
    this.translationStatus = 'ai_draft_unreviewed',
  });

  ParagraphTranslation? translationFor(int chapterIndex, int paragraphIndex) =>
      translations['$chapterIndex:$paragraphIndex'];

  /// Generates ordered proclitic/enclitic/tanwin-alif candidates matching `tool/build_lexicon.py`.
  static List<String> stemCandidates(String normalized) {
    final seen = <String>{};
    final out = <String>[];
    void add(String x) {
      if (x.isNotEmpty && seen.add(x)) out.add(x);
    }

    add(normalized);
    if (normalized.endsWith('ا') && normalized.length >= 3) {
      add(normalized.substring(0, normalized.length - 1));
    }
    const prefixes = [
      'وال',
      'فال',
      'بال',
      'كال',
      'لل',
      'ال',
      'و',
      'ف',
      'ب',
      'ل',
      'ك',
    ];
    final prefBases = <String>[normalized];
    for (final p in prefixes) {
      if (normalized.startsWith(p) && normalized.length - p.length >= 2) {
        final b = normalized.substring(p.length);
        add(b);
        prefBases.add(b);
        if (b.endsWith('ا') && b.length >= 3) {
          add(b.substring(0, b.length - 1));
        }
      }
    }
    for (final base in List<String>.from(prefBases)) {
      for (final p in const ['ال', 'و', 'ف', 'ب', 'ل']) {
        if (base.startsWith(p) && base.length - p.length >= 3) {
          final b2 = base.substring(p.length);
          add(b2);
          prefBases.add(b2);
        }
      }
    }
    const suffixes = [
      'هما',
      'كما',
      'هم',
      'هن',
      'كم',
      'كن',
      'نا',
      'ها',
      'ني',
      'ات',
      'ون',
      'ين',
      'ان',
      'تان',
      'تين',
      'ه',
      'ك',
      'ي',
      'ا',
    ];
    for (final base in prefBases) {
      for (final s in suffixes) {
        if (base.endsWith(s) && base.length - s.length >= 2) {
          final stem = base.substring(0, base.length - s.length);
          add(stem);
          if (stem.endsWith('ت')) {
            add('${stem.substring(0, stem.length - 1)}ه');
          }
        }
      }
    }
    return out;
  }

  /// Looks up a single Arabic word against both the *Naḥw* glossary and offline lexicon.
  WordLookupResult lookupWord(String surfaceWord) {
    final cleaned = ArabicTextUtils.cleanWordForLookup(surfaceWord);
    final norm = ArabicTextUtils.normalizeForSearch(cleaned);
    if (norm.isEmpty) {
      return WordLookupResult(
        surfaceWord: surfaceWord,
        matchedKey: '',
        matchedViaStem: false,
      );
    }

    final candidates = stemCandidates(norm);
    NahwGlossaryEntry? term;
    var termKey = '';
    for (final c in candidates) {
      final hit = glossary[c];
      if (hit != null) {
        term = hit;
        termKey = c;
        break;
      }
    }

    List<LexiconEntry> dict = const [];
    var dictKey = '';
    for (final c in candidates) {
      final hit = lexicon[c];
      if (hit != null && hit.isNotEmpty) {
        dict = hit;
        dictKey = c;
        break;
      }
    }

    final bestKey = dictKey.isNotEmpty ? dictKey : termKey;
    return WordLookupResult(
      surfaceWord: cleaned.isNotEmpty ? cleaned : surfaceWord,
      matchedKey: bestKey,
      matchedViaStem: bestKey.isNotEmpty && bestKey != norm,
      glossaryTerm: term,
      dictionaryEntries: dict,
    );
  }
}

Map<String, dynamic> _decodeJsonMap(String raw) =>
    json.decode(raw) as Map<String, dynamic>;

class StudyResourcesRepository {
  StudyResources? _cached;

  Future<StudyResources> load() async {
    if (_cached != null) return _cached!;

    final glossary = <String, NahwGlossaryEntry>{};
    try {
      final raw = await rootBundle.loadString('assets/nahw_glossary.json');
      final decoded = _decodeJsonMap(raw);
      final list = decoded['terms'] as List? ?? const [];
      for (final item in list.whereType<Map<String, dynamic>>()) {
        final entry = NahwGlossaryEntry.fromJson(item);
        if (entry.key.isNotEmpty) {
          glossary[ArabicTextUtils.normalizeForSearch(entry.key)] = entry;
        }
      }
    } catch (_) {}

    final lexicon = <String, List<LexiconEntry>>{};
    try {
      final raw = await rootBundle.loadString('assets/lexicon_ar_en.json');
      final decoded = await compute(_decodeJsonMap, raw);
      final entries = decoded['entries'] as Map<String, dynamic>? ?? const {};
      entries.forEach((k, v) {
        if (v is List) {
          lexicon[k] = v
              .whereType<Map<String, dynamic>>()
              .map(LexiconEntry.fromJson)
              .toList(growable: false);
        }
      });
    } catch (_) {}

    final translations = <String, ParagraphTranslation>{};
    var status = 'ai_draft_unreviewed';
    try {
      final raw =
          await rootBundle.loadString('assets/translations/en_pilot.json');
      final decoded = await compute(_decodeJsonMap, raw);
      final meta = decoded['meta'] as Map<String, dynamic>?;
      status = meta?['status'] as String? ?? status;
      final chapters = decoded['chapters'] as Map<String, dynamic>? ?? const {};
      chapters.forEach((chIdxStr, paraMap) {
        final chIdx = int.tryParse(chIdxStr);
        if (chIdx != null && paraMap is Map<String, dynamic>) {
          paraMap.forEach((pIdxStr, data) {
            final pIdx = int.tryParse(pIdxStr);
            if (pIdx != null && data is Map<String, dynamic>) {
              translations['$chIdx:$pIdx'] =
                  ParagraphTranslation.fromJson(chIdx, pIdx, data);
            }
          });
        }
      });
    } catch (_) {}

    return _cached = StudyResources(
      glossary: glossary,
      lexicon: lexicon,
      translations: translations,
      translationStatus: status,
    );
  }
}

final studyResourcesRepositoryProvider =
    Provider<StudyResourcesRepository>((ref) {
  return StudyResourcesRepository();
});

final studyResourcesProvider = FutureProvider<StudyResources>((ref) async {
  return ref.read(studyResourcesRepositoryProvider).load();
});
