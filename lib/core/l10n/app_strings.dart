import 'package:material_ui/material_ui.dart';

import '../../core/design/app_colors.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../data/models/book_models.dart';
import 'chapter_titles_en.dart';

/// Supported interface languages. The original book text by Ibn Hishām remains
/// authentic vowelled Arabic in both modes.
enum AppLanguage {
  ar('ar', 'العربية', 'Arabic'),
  en('en', 'English', 'الإنجليزية');

  final String code;
  final String nativeLabel;
  final String secondaryLabel;

  const AppLanguage(this.code, this.nativeLabel, this.secondaryLabel);

  bool get isEnglish => this == AppLanguage.en;
  bool get isArabic => this == AppLanguage.ar;
  Locale get locale => Locale(code);
  TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  static AppLanguage fromCode(String? code) {
    if (code == 'en') return AppLanguage.en;
    return AppLanguage.ar;
  }
}

/// Complete compile-time-safe bilingual strings for Arabic (RTL) and English (LTR).
class AppStrings {
  final AppLanguage lang;

  const AppStrings(this.lang);

  bool get isEn => lang == AppLanguage.en;
  bool get isAr => lang == AppLanguage.ar;

  static AppStrings of(AppLanguage lang) => AppStrings(lang);

  // App / Book identity
  String get appTitle =>
      isEn ? 'Sharh Qatr al-Nada' : 'شرح قطر الندى وبلّ الصدى';
  String get appShortTitle => isEn ? 'Qatr al-Nada' : 'قطر الندى';
  String get authorShort =>
      isEn ? 'Imam Ibn Hisham al-Ansari' : 'الإمام ابن هشام الأنصاري';
  String get authorYears =>
      isEn ? '708–761 AH · 1309–1360 CE' : '٧٠٨ – ٧٦١ هـ  ·  ١٣٠٩ – ١٣٦٠ م';

  // Common actions
  String get back => isEn ? 'Back' : 'رجوع';
  String get close => isEn ? 'Close' : 'إغلاق';
  String get clear => isEn ? 'Clear' : 'مسح';
  String get reset => isEn ? 'Default' : 'افتراضي';
  String get resetProgressAction => isEn ? 'Reset' : 'تصفير';
  String get remove => isEn ? 'Remove' : 'إزالة';
  String get delete => isEn ? 'Delete' : 'حذف';
  String get save => isEn ? 'Save' : 'حفظ';
  String get add => isEn ? 'Add' : 'إضافة';
  String get cancel => isEn ? 'Cancel' : 'إلغاء';
  String get undo => isEn ? 'Undo' : 'تراجع';
  String get retry => isEn ? 'Try again' : 'إعادة المحاولة';
  String get showAll => isEn ? 'Show all' : 'إظهار الكل';
  String get openBook => isEn ? 'Open book' : 'فتح الكتاب';
  String get start => isEn ? 'Start' : 'ابدأ';
  String get options => isEn ? 'Options' : 'خيارات';
  String get filter => isEn ? 'Filter' : 'تصفية';
  String get settings => isEn ? 'Settings' : 'الإعدادات';
  String get library => isEn ? 'Library' : 'المكتبة';
  String get libraryAndBookmarks =>
      isEn ? 'Library & bookmarks' : 'المكتبة والعلامات';

  // Home & Switcher
  String get allParts => isEn ? 'All Parts' : 'كل الأبواب';
  String get matnOnlyLabel => isEn ? 'Matn Only' : 'المتن فقط';
  String get continueReading => isEn ? 'Continue reading' : 'متابعة القراءة';
  String get bookSection => isEn ? 'Book' : 'الكتاب';
  String get searchHint =>
      isEn ? 'Search Matn or Sharh...' : 'ابحث في المتن أو الشرح...';
  String get filterChaptersTitle => isEn ? 'Filter chapters' : 'تصفية الفصول';
  String get filterAll => isEn ? 'All' : 'الكل';
  String get filterUnread => isEn ? 'Unread' : 'غير مقروء';
  String get filterCompleted => isEn ? 'Completed' : 'مقروء';
  String get filterBookmarked => isEn ? 'Bookmarked' : 'العلامات المرجعية';
  String get noMatchingChaptersTitle =>
      isEn ? 'No matching chapters' : 'لا توجد فصول مطابقة';
  String get noMatchingChaptersBody => isEn
      ? 'No chapters match the current filter. You can show all parts.'
      : 'لا توجد فصول ضمن التصفية الحالية. يمكنك عرض كل الأبواب.';
  String get loadBookErrorTitle =>
      isEn ? 'Could not load book' : 'تعذّر تحميل الكتاب';
  String get loadBookErrorBody =>
      isEn ? 'Please try again.' : 'يرجى إعادة المحاولة.';

  // Parts switcher sheet
  String get partsAndLibrary => isEn ? 'Parts & Library' : 'الأبواب والمكتبة';
  String get filterPartsHint => isEn ? 'Filter parts...' : 'تصفية الأبواب...';
  String get noMatchingParts =>
      isEn ? 'No parts match your filter.' : 'لا توجد أبواب مطابقة.';
  String get matnChaptersTitle =>
      isEn ? 'Chapters with standalone Matn' : 'الفصول ذات المتن المستقل';
  String get matnChaptersSubtitle => isEn
      ? 'For quick review of Qatr al-Nada rules'
      : 'للمراجعة السريعة لقواعد قطر الندى';
  String get myLibrary => isEn ? 'My Library' : 'مكتبتي';
  String get bookParts => isEn ? 'Book Parts' : 'أبواب الكتاب';
  String get bookmarksTitle => isEn ? 'Bookmarks' : 'العلامات المرجعية';
  String get highlightsTitle =>
      isEn ? 'Highlights & Notes' : 'التظليلات والحواشي';
  String get progressAndHistoryTitle =>
      isEn ? 'Progress & Reading History' : 'التقدّم وسجل القراءة';

  // Counts & formatting
  String formatSavedBookmarks(int count, {required bool useArabicIndic}) {
    final n =
        ArabicTextUtils.formatNumber(count, useArabicIndic: useArabicIndic);
    if (isEn) return '$n saved';
    return '$n محفوظ';
  }

  String formatNotesCount(int count, {required bool useArabicIndic}) {
    final n =
        ArabicTextUtils.formatNumber(count, useArabicIndic: useArabicIndic);
    if (isEn) return count == 1 ? '1 note' : '$n notes';
    return '$n ملاحظة';
  }

  String formatCompletedOfTotal(
    int done,
    int total, {
    required bool useArabicIndic,
  }) {
    final d =
        ArabicTextUtils.formatNumber(done, useArabicIndic: useArabicIndic);
    final t =
        ArabicTextUtils.formatNumber(total, useArabicIndic: useArabicIndic);
    if (isEn) return '$d of $t completed';
    return 'أُنجز $d من $t';
  }

  String formatCompletedChaptersSentence(
    int done,
    int total, {
    required bool useArabicIndic,
  }) {
    final d =
        ArabicTextUtils.formatNumber(done, useArabicIndic: useArabicIndic);
    final t =
        ArabicTextUtils.formatNumber(total, useArabicIndic: useArabicIndic);
    if (isEn) return '$d of $t chapters completed';
    return 'أُنجز $d من $t فصلاً';
  }

  String formatChaptersCount(int count, {required bool useArabicIndic}) {
    if (isEn) {
      return count == 1 ? '1 chapter' : '$count chapters';
    }
    return ArabicTextUtils.formatChaptersCount(
      count,
      useArabicIndic: useArabicIndic,
    );
  }

  String formatPartProgress(
    int chapterCount,
    int done, {
    required bool useArabicIndic,
  }) {
    final chaptersStr = formatChaptersCount(
      chapterCount,
      useArabicIndic: useArabicIndic,
    );
    final d =
        ArabicTextUtils.formatNumber(done, useArabicIndic: useArabicIndic);
    if (isEn) return '$chaptersStr · $d done';
    return '$chaptersStr · أُنجز $d';
  }

  String formatMatchesSummary(
    int hits,
    int chapterCount, {
    required bool useArabicIndic,
  }) {
    if (isEn) {
      final m = hits == 1 ? '1 match' : '$hits matches';
      final c = chapterCount == 1 ? '1 chapter' : '$chapterCount chapters';
      return '$m in $c';
    }
    return '${ArabicTextUtils.formatMatchesCount(hits, useArabicIndic: useArabicIndic)} في ${ArabicTextUtils.formatChaptersCount(chapterCount, useArabicIndic: useArabicIndic)}';
  }

  String formatReadingTime(int wordCount, {required bool useArabicIndic}) {
    if (isEn) {
      final minutes = (wordCount / 170).ceil().clamp(1, 240);
      return '$minutes min read';
    }
    return ArabicTextUtils.formatReadingTime(
      wordCount,
      useArabicIndic: useArabicIndic,
    );
  }

  String chapterLabel(int id, {required bool useArabicIndic}) {
    final n = ArabicTextUtils.formatNumber(id, useArabicIndic: useArabicIndic);
    return isEn ? 'Chapter $n' : 'الفصل $n';
  }

  String formatPercent(int pct, {required bool useArabicIndic}) {
    final n = ArabicTextUtils.formatNumber(pct, useArabicIndic: useArabicIndic);
    return isEn ? '$n%' : '$n٪';
  }

  String formatRelativeDate(DateTime date, {required bool useArabicIndic}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diffDays = today.difference(target).inDays;
    if (diffDays <= 0) return isEn ? 'Today' : 'اليوم';
    if (diffDays == 1) return isEn ? 'Yesterday' : 'أمس';
    final d =
        ArabicTextUtils.formatNumber(date.day, useArabicIndic: useArabicIndic);
    final m = ArabicTextUtils.formatNumber(date.month,
        useArabicIndic: useArabicIndic);
    final y =
        ArabicTextUtils.formatNumber(date.year, useArabicIndic: useArabicIndic);
    return isEn ? '$y-$m-$d' : '$d/$m/$y';
  }

  // Reader
  String get openChapterErrorTitle =>
      isEn ? 'Could not open chapter' : 'تعذّر فتح الفصل';
  String get addBookmark => isEn ? 'Save bookmark' : 'حفظ علامة مرجعية';
  String get removeBookmark =>
      isEn ? 'Remove bookmark' : 'إزالة العلامة المرجعية';
  String get bookmarkAdded => isEn ? 'Saved to bookmarks' : 'حُفظ في العلامات';
  String get bookmarkRemoved =>
      isEn ? 'Bookmark removed' : 'أُزيلت العلامة المرجعية';
  String get showMatnAndSharh =>
      isEn ? 'Show Matn & Sharh' : 'عرض المتن والشرح';
  String get showMatnOnly => isEn ? 'Show Matn only' : 'عرض المتن فقط';
  String get hideTashkeel => isEn ? 'Hide diacritics' : 'إخفاء التشكيل';
  String get showTashkeel => isEn ? 'Show diacritics' : 'إظهار التشكيل';
  String get markCompleted => isEn ? 'Mark as completed' : 'وضع علامة «مقروء»';
  String get unmarkCompleted =>
      isEn ? 'Unmark as completed' : 'إلغاء علامة «مقروء»';
  String get chapterCompleted =>
      isEn ? 'Chapter completed' : 'أُنجزت قراءة هذا الفصل';
  String get displayAndFontSettings =>
      isEn ? 'Display & font settings' : 'إعدادات العرض والخط';
  String get displaySettingsTitle =>
      isEn ? 'Display settings' : 'إعدادات العرض';
  String get editorialMethod => isEn ? 'Editorial note' : 'منهج عرض النص';
  String get previousChapter => isEn ? 'Previous chapter' : 'الفصل السابق';
  String get nextChapter => isEn ? 'Next chapter' : 'الفصل التالي';
  String get nextLabel => isEn ? 'Next' : 'التالي';
  String get prevLabel => isEn ? 'Previous' : 'السابق';
  String get matnLabel => isEn ? 'Matn' : 'المتن';
  String get sharhLabel => isEn ? 'Sharh' : 'الشرح';
  String get noStandaloneMatn => isEn
      ? 'This chapter continues the commentary without a standalone Matn header.'
      : 'هذا الفصل يتابع الشرح دون متنٍ مستقل في أوله';
  String get showFullSharh =>
      isEn ? 'Show full commentary' : 'عرض الشرح الكامل';
  String highlightingResultsFor(String q) => isEn
      ? 'Highlighting search matches for “$q”'
      : 'تم تمييز نتائج البحث عن «$q»';
  String get highlightSaved =>
      isEn ? 'Highlight & note saved' : 'حُفظ التظليل والملاحظة';
  String get highlightRemoved => isEn ? 'Highlight removed' : 'أُزيل التظليل';
  String get findInChapter => isEn ? 'Find in chapter' : 'البحث داخل الفصل';
  String get findInChapterHint =>
      isEn ? 'Find word or phrase...' : 'ابحث عن كلمة أو عبارة...';
  String get noMatchesInChapter => isEn ? 'No matches' : 'لا توجد مطابقة';
  String get nextMatch => isEn ? 'Next match' : 'الموضع التالي';
  String get previousMatch => isEn ? 'Previous match' : 'الموضع السابق';
  String get enterZenMode => isEn ? 'Focus mode' : 'وضع القراءة الصافية';
  String get exitZenMode => isEn ? 'Exit focus mode' : 'إظهار الأدوات';
  String get copyChapterText => isEn ? 'Copy chapter text' : 'نسخ نص الفصل';
  String get copiedChapterText =>
      isEn ? 'Chapter text copied' : 'تم نسخ نص الفصل';
  String get decreaseFont => isEn ? 'Decrease font size' : 'تصغير الخط';
  String get increaseFont => isEn ? 'Increase font size' : 'تكبير الخط';
  String get endOfChapterLabel => isEn ? 'End of chapter' : 'نهاية الفصل';
  String get questionCueLabel => isEn ? 'Objection' : 'سؤال';
  String get answerCueLabel => isEn ? 'Reply' : 'جواب';
  String get noteCueLabel => isEn ? 'Note' : 'تنبيه';
  String get readingBrightnessLabel =>
      isEn ? 'Reading dimmer' : 'إضاءة القراءة';
  String get smartParagraphsToggle =>
      isEn ? 'Smart paragraph breaks' : 'تقسيم الفقرات الذكي';
  String get focusRulerToggle => isEn ? 'Reading focus ruler' : 'مسطرة التركيز';
  String get tapEdgesToTurnToggle =>
      isEn ? 'Tap edges to flip pages' : 'النقر على الحواف للتقليب';
  String get keepScreenAwakeToggle =>
      isEn ? 'Keep screen awake' : 'إبقاء الشاشة مضاءة';
  String get readingComfortSection => isEn ? 'Reading comfort' : 'راحة القراءة';
  String get readingToolsSection => isEn ? 'Reading tools' : 'أدوات القراءة';

  // Highlight / annotation sheet
  String get editNoteTitle => isEn ? 'Edit note' : 'تعديل الملاحظة';
  String get addHighlightTitle => isEn ? 'Highlight & note' : 'تظليل وحاشية';
  String get addChapterNoteTitle =>
      isEn ? 'Add chapter note' : 'إضافة حاشية للفصل';
  String get editChapterNoteTitle =>
      isEn ? 'Edit chapter note' : 'تعديل حاشية الفصل';
  String get standaloneNoteLabel => isEn ? 'Chapter note' : 'حاشية فصل';
  String get chapterNotesSection => isEn ? 'Chapter notes' : 'حواشي الفصل';
  String get noteTitleHint =>
      isEn ? 'Short title (optional)...' : 'عنوان مختصر (اختياري)...';
  String get copyWithCitation => isEn ? 'Copy with citation' : 'نسخ مع الإحالة';
  String get copiedWithCitation =>
      isEn ? 'Copied quote with citation' : 'تم نسخ النص مع الإحالة';
  String get noteHint => isEn
      ? 'Add a note or grammatical parse (optional)...'
      : 'أضف ملاحظة أو إعراباً (اختياري)...';
  String get standaloneNoteHint => isEn
      ? 'Write your summary, rule, or question...'
      : 'اكتب ملخصك أو القاعدة أو سؤالك...';
  String get noteSaved => isEn ? 'Note saved' : 'حُفظت الملاحظة';
  String get noteRequired =>
      isEn ? 'Write a note before saving.' : 'اكتب ملاحظة قبل الحفظ.';
  String get highlightAction => isEn ? 'Highlight' : 'تظليل';
  String get addNoteAction => isEn ? 'Note' : 'حاشية';
  String get lookupAction => isEn ? 'Look up' : 'معجم';
  String get selectedQuoteLabel => isEn ? 'Selected quote' : 'النص المحدّد';
  String get tagsLabel => isEn ? 'Tags' : 'الوسوم';
  String get editLabel => isEn ? 'Edit' : 'تعديل';
  String get filterHighlightsOnly => isEn ? 'Highlights' : 'التظليلات';
  String get filterNotesOnly => isEn ? 'Notes' : 'الحواشي';
  String get searchNotesHint =>
      isEn ? 'Search quotes, notes, tags...' : 'ابحث في الاقتباسات والحواشي...';
  String get exportLabel => isEn ? 'Export' : 'تصدير';
  String get copyMarkdownLabel => isEn ? 'Copy Markdown' : 'نسخ كـ Markdown';
  String get copyJsonLabel => isEn ? 'Copy JSON backup' : 'نسخ احتياطي JSON';
  String get importJsonLabel => isEn ? 'Import JSON backup' : 'استيراد JSON';
  String get importJsonHint =>
      isEn ? 'Paste exported JSON here...' : 'الصق نص JSON الاحتياطي هنا...';
  String get copiedExport =>
      isEn ? 'Notes copied to clipboard' : 'تم نسخ الحواشي إلى الحافظة';
  String importedCountMsg(int n) =>
      isEn ? 'Imported $n entries' : 'تم استيراد $n عنصراً';
  String get invalidImportMsg =>
      isEn ? 'Invalid JSON backup.' : 'صيغة JSON غير صالحة.';
  String get jumpToPassage => isEn ? 'Open in chapter' : 'فتح الموضع';

  // English translation & word lookup
  String get englishStudySection =>
      isEn ? 'English study aid' : 'الدعم الإنجليزي للدراسة';
  String get englishModeLabel =>
      isEn ? 'English text mode' : 'وضع الترجمة الإنجليزية';
  String get englishArabicOnly => isEn ? 'Arabic only' : 'العربية فقط';
  String get englishParallel => isEn ? 'Parallel EN' : 'ترجمة أسفل النص';
  String get englishWordByWord => isEn ? 'Word by word' : 'كلمة بكلمة';
  String get tapWordLookupToggle =>
      isEn ? 'Tap word for dictionary' : 'انقر الكلمة للمعجم';
  String get aiDraftBadge => isEn
      ? 'AI draft · not scholar-reviewed'
      : 'مسودة ترجمة آلية · غير محقّقة';
  String get pilotCoverageNote => isEn
      ? 'Includes complete AI-draft English for all 90 chapters (Matn + Sharh, 391 paragraphs — parallel & word-by-word). Tap any word for the offline dictionary. Verify key rulings against a printed edition and teacher.'
      : 'تشمل المسودة الآلية جميع الفصول الـ ٩٠ بالكامل (المتن والشرح، ٣٩١ فقرة، موازيةً وكلمةً بكلمة). انقر أي كلمة للمعجم الفوري. تُراجع المسائل المهمة على طبعة محقّقة ومعلم مختص.';
  String get toggleTranslationTooltip =>
      isEn ? 'Toggle English translation' : 'إظهار/إخفاء الترجمة الإنجليزية';
  String get parallelShort => isEn ? 'Parallel' : 'موازية';
  String get wordByWordShort => isEn ? 'Word by word' : 'كلمة بكلمة';
  String get aiDraftShort => isEn ? 'AI draft' : 'مسودة آلية';
  String get hideTranslationShort => isEn ? 'Hide' : 'إخفاء';
  String get hideEnglishShort => isEn ? 'Hide English' : 'إخفاء الإنجليزية';
  String get showFullTranslation =>
      isEn ? 'Show full translation' : 'عرض الترجمة الكاملة';
  String get hideFullTranslation =>
      isEn ? 'Hide full translation' : 'إخفاء الترجمة الكاملة';
  String get pilotShortNotice => isEn
      ? 'All 90 chapters translated (AI draft) · tap any word for dictionary.'
      : 'جميع الفصول الـ ٩٠ مترجمة (مسودة آلية) · انقر أي كلمة للمعجم.';
  String get noMatchingNotesBody => isEn
      ? 'No highlights or notes match this filter. Clear filters to view all saved entries.'
      : 'لا توجد حواشٍ أو تظليلات ضمن التصفية الحالية. امسح التصفية لعرض جميع المحفوظات.';
  String get dictionaryTitle =>
      isEn ? 'Word & Grammar Lookup' : 'المعجم والمصطلح';
  String get grammarTermBadge => isEn ? 'Grammar term' : 'مصطلح نحوي';
  String get rootLabel => isEn ? 'Root' : 'الجذر';
  String get lemmaLabel => isEn ? 'Form' : 'الأصل';
  String get noDictionaryMatch => isEn
      ? 'No offline entry found for this inflected word.'
      : 'لم يُعثر على مدخل لهذه الكلمة في المعجم المحلي.';
  String get reportMistake => isEn ? 'Copy report note' : 'نسخ ملاحظة تصحيح';
  String get reportCopied =>
      isEn ? 'Copied word report to clipboard' : 'تم نسخ ملاحظة التصحيح';
  String get highlightWordAction => isEn ? 'Highlight word' : 'تظليل الكلمة';
  String get attributionLexicon => isEn
      ? 'Offline glossary & dictionary entries include Wiktionary Arabic→English data via Kaikki.org \u2066(CC\u00A0BY\u2011SA\u00A04.0)\u2069 and an in-house classical Nahw terminology glossary. English sentences and word-by-word glosses are AI-assisted study drafts.'
      : 'يعتمد المعجم المحلي على بيانات Wiktionary العربية-الإنجليزية عبر Kaikki.org \u2066(CC\u00A0BY\u2011SA\u00A04.0)\u2069 إلى جانب معجم مصطلحات نحوية مُعدّ للكتاب. الجمل والترجمة الحرفية مسودات دراسية آلية غير محقّقة.';

  // Flashcards / Study Review (SM-2)
  String get studyFlashcards => isEn ? 'Flashcards' : 'المراجعة بالبطاقات';
  String get flashcardsGlossary => isEn ? 'Glossary' : 'المصطلحات';
  String get flashcardsNotes => isEn ? 'My notes' : 'حواشيّ';
  String get flashcardsAll => isEn ? 'All' : 'الكل';
  String get tapToReveal =>
      isEn ? 'Tap card to reveal' : 'انقر البطاقة لإظهار الجواب';
  String get reviewAgain => isEn ? 'Again' : 'إعادة';
  String get reviewHard => isEn ? 'Hard' : 'صعب';
  String get gotIt => isEn ? 'Good' : 'جيد';
  String get reviewEasy => isEn ? 'Easy' : 'سهل';
  String get sessionCompleteTitle =>
      isEn ? 'All caught up' : 'أتممت بطاقات اليوم';
  String sessionCompleteBody(int count, {required bool useArabicIndic}) {
    final n =
        ArabicTextUtils.formatNumber(count, useArabicIndic: useArabicIndic);
    return isEn
        ? 'You reviewed $n cards. Come back when more are due, or practice ahead.'
        : 'راجعت $n بطاقة. عد عند استحقاق المزيد، أو تدرّب مبكراً.';
  }

  String flashcardsSummary({
    required int due,
    required int mastered,
    required bool useArabicIndic,
  }) {
    final d = ArabicTextUtils.formatNumber(due, useArabicIndic: useArabicIndic);
    final m =
        ArabicTextUtils.formatNumber(mastered, useArabicIndic: useArabicIndic);
    return isEn ? '$d due · $m mastered' : '$d مستحقة · $m متقنة';
  }

  String get practiceAll => isEn ? 'Practice all' : 'مراجعة الكل';
  String get resetReviewTooltip =>
      isEn ? 'Reset review schedule' : 'تصفير جدول المراجعة';
  String get resetReviewTitle =>
      isEn ? 'Reset review schedule?' : 'تصفير جدول المراجعة؟';
  String get resetReviewBody => isEn
      ? 'This clears spaced-repetition intervals for all flashcards. Your highlights and notes are kept.'
      : 'سيُمسح تقدّم التكرار المتباعد لجميع البطاقات، مع بقاء تظليلاتك وحواشيك كما هي.';
  String get resetConfirm => isEn ? 'Reset' : 'تصفير';
  String get restartSession => isEn ? 'Restart' : 'إعادة البدء';
  String get emptyFlashcardsTitle =>
      isEn ? 'No cards yet' : 'لا توجد بطاقات بعد';
  String get emptyFlashcardsNotesBody => isEn
      ? 'Highlight text or add a note while reading to review it here.'
      : 'ظلّل عبارة أو أضف حاشية أثناء القراءة لمراجعتها هنا.';
  String get openSourceChapter => isEn ? 'Open chapter' : 'فتح الفصل';
  String get shuffleCards => isEn ? 'Shuffle' : 'ترتيب عشوائي';

  String colorLabel(String token) {
    switch (token) {
      case 'blue':
        return isEn ? 'Blue' : 'أزرق';
      case 'green':
        return isEn ? 'Green' : 'أخضر';
      case 'purple':
        return isEn ? 'Purple' : 'بنفسجي';
      case 'red':
      case 'rose':
        return isEn ? 'Red' : 'أحمر';
      case 'amber':
      default:
        return isEn ? 'Orange' : 'برتقالي';
    }
  }

  String noteTagLabel(String tag) {
    switch (tag) {
      case 'rule':
        return isEn ? 'Rule' : 'قاعدة';
      case 'definition':
        return isEn ? 'Definition' : 'تعريف';
      case 'example':
        return isEn ? 'Example' : 'شاهد';
      case 'irab':
        return isEn ? 'Iʿrāb' : 'إعراب';
      case 'question':
        return isEn ? 'Question' : 'إشكال';
      default:
        return tag;
    }
  }

  // Editorial note sheet
  String get editorialSourceTitle => isEn ? 'Source text' : 'أصل النص';
  String get editorialSourceBody => isEn
      ? 'The complete vowelled digital edition of Imam Ibn Hisham al-Ansari’s Sharh Qatr al-Nada wa-Ball al-Sada (90 chapters), preserving the author’s original Arabic prose.'
      : 'النص الرقمي الكامل المتداول من كتاب «شرح قطر الندى وبلّ الصدى» للإمام ابن هشام الأنصاري (٩٠ فصلاً، مشكولاً) دون تعديل في أسلوب المؤلف.';
  String get editorialMatnTitle =>
      isEn ? 'Matn & Sharh separation' : 'تمييز المتن والشرح';
  String get editorialMatnBody => isEn
      ? 'Verified opening passages from the concise Matn (Qatr al-Nada) are set in a quiet open-canvas frame distinct from the commentary (Sharh).'
      : 'يُميّز «المتن» (أصل قطر الندى) بإطار هادئ واضح يفصله عن «الشرح» فقط في المواضع المتحقق كونها من ألفاظ المتن.';
  String get editorialFixesTitle =>
      isEn ? 'Typographical corrections' : 'التصحيحات الطباعية';
  String get editorialFixesBody => isEn
      ? 'Corrected 5 OCR typos in digital index headings (IDs 12, 26, 58, 62, 85), restored 3 leading letters truncated at file-split boundaries (IDs 47, 52, 72), and applied 70 verified OCR typo fixes across the body text.'
      : 'صُحّحت ٥ أخطاء إملائية في عناوين الفهرس الرقمي (الأساء، الاشارة، المسثنى، المجروف، العلة السابعة)، وأُعيدت ٣ حروف مقتطعة عند حدود التقطيع (هَذَا، وَالْمَفْعُول، النَّعْت)، وصُحّح ٧٠ خطأً طباعياً محققاً في متن الكتاب وشرحه.';

  // Search
  String get recentSearches => isEn ? 'Recent' : 'الأخيرة';
  String get popularTopics => isEn ? 'Arabic topics' : 'موضوعات شائعة';
  String get searchErrorTitle => isEn ? 'Search unavailable' : 'تعذّر البحث';
  String get noResultsTitle => isEn ? 'No results' : 'لا توجد نتائج';
  String get searchAllScopeAction =>
      isEn ? 'Search everywhere' : 'البحث في الكل';
  String noResultsBody(String query, String scopeLabel) => isEn
      ? 'No matches found for “$query” in $scopeLabel.'
      : 'لم يُعثر على «$query» ضمن نطاق $scopeLabel.';
  String searchScopeLabel(SearchScope scope) {
    switch (scope) {
      case SearchScope.all:
        return isEn ? 'All' : 'الكل';
      case SearchScope.titles:
        return isEn ? 'Titles' : 'العناوين';
      case SearchScope.matn:
        return isEn ? 'Matn' : 'المتن';
      case SearchScope.sharh:
        return isEn ? 'Sharh' : 'الشرح';
    }
  }

  // Library
  String get tabBookmarks => isEn ? 'Bookmarks' : 'العلامات';
  String get tabHighlights => isEn ? 'Notes' : 'الحواشي';
  String get tabProgress => isEn ? 'Progress' : 'التقدّم';
  String get emptyBookmarksTitle =>
      isEn ? 'No bookmarks yet' : 'لا توجد علامات مرجعية';
  String get emptyBookmarksBody => isEn
      ? 'Save any chapter from the reader options menu for quick access.'
      : 'احفظ أي فصل من قائمة خيارات القارئ للوصول إليه بسرعة.';
  String get emptyHighlightsTitle =>
      isEn ? 'No highlights or notes' : 'لا توجد حواشٍ أو تظليلات';
  String get emptyHighlightsBody => isEn
      ? 'Select any word or phrase while reading to highlight it, or add a standalone chapter note from the reader menu.'
      : 'حدّد أي كلمة أو عبارة أثناء القراءة لتظليلها، أو أضف حاشية للفصل من قائمة القارئ.';
  String get loadErrorTitle => isEn ? 'Could not load' : 'تعذّر التحميل';
  String get recentlyRead => isEn ? 'Recently read' : 'سجل القراءة';
  String get resetProgressTitle =>
      isEn ? 'Reset reading progress?' : 'تصفير تقدّم القراءة؟';
  String get resetProgressBody => isEn
      ? 'This clears completed chapters, scroll positions, and reading history. Your bookmarks and notes will stay.'
      : 'سيتم مسح الفصول المكتملة ومواضع التمرير وسجل القراءة، مع بقاء علاماتك وحواشيك.';

  // Settings
  String get languageSection => isEn ? 'Language' : 'اللغة';
  String get appearanceSection => isEn ? 'Appearance' : 'المظهر';
  String get fontsSection => isEn ? 'Fonts' : 'الخطوط';
  String get fontSingleSection => isEn ? 'Font' : 'الخط';
  String get sizeAndSpacingSection =>
      isEn ? 'Size & spacing' : 'القياس والتباعد';
  String get readingOptionsSection =>
      isEn ? 'Reading customization' : 'تخصيص القراءة';
  String get textOptionsSection => isEn ? 'Text options' : 'خيارات النص';
  String get aboutSection => isEn ? 'About' : 'حول';
  String get fontSizeLabel => isEn ? 'Font size' : 'حجم الخط';
  String get lineSpacingLabel => isEn ? 'Line spacing' : 'تباعد الأسطر';
  String get pageMarginsLabel => isEn ? 'Page margins' : 'الهوامش';
  String get showTashkeelToggle =>
      isEn ? 'Show diacritics (Tashkeel)' : 'إظهار التشكيل';
  String get highlightMatnToggle =>
      isEn ? 'Distinguish Matn from Sharh' : 'تمييز المتن عن الشرح';
  String get matnOnlyModeToggle => isEn ? 'Matn-only mode' : 'وضع المتن فقط';
  String get arabicNumeralsToggle =>
      isEn ? 'Arabic-Indic numerals (١٢٣)' : 'الأرقام العربية الهندية';
  String get justifyTextToggle =>
      isEn ? 'Justify paragraphs' : 'ضبط محاذاة السطور';
  String get aboutBookAndAuthor =>
      isEn ? 'About the book & author' : 'عن الكتاب والمؤلف';
  String get aboutDevelopers => isEn ? 'About developers' : 'عن المطوّرين';
  String get privacyPolicy => isEn ? 'Privacy policy' : 'سياسة الخصوصية';
  String versionLabel(String ver, {required bool useArabicIndic}) {
    final v = ArabicTextUtils.formatNumber(ver, useArabicIndic: useArabicIndic);
    return isEn ? 'Version $v' : 'الإصدار $v';
  }

  // Theme labels
  String themeLabel(ReadingThemeMode mode) {
    switch (mode) {
      case ReadingThemeMode.dark:
        return isEn ? 'Dark' : 'داكن';
      case ReadingThemeMode.light:
        return isEn ? 'Light' : 'فاتح';
      case ReadingThemeMode.paper:
        return isEn ? 'Paper' : 'ورقي';
      case ReadingThemeMode.oled:
        return isEn ? 'OLED' : 'أسود';
    }
  }

  String themeSubtitle(ReadingThemeMode mode) {
    switch (mode) {
      case ReadingThemeMode.dark:
        return isEn ? 'Warm dark reading room' : 'غرفة قراءة داكنة دافئة';
      case ReadingThemeMode.light:
        return isEn ? 'Crisp monochrome light' : 'أبيض نقي أحادي اللون';
      case ReadingThemeMode.paper:
        return isEn
            ? 'Warm ivory paper for long sessions'
            : 'ورق عاجي دافئ للقراءة الطويلة';
      case ReadingThemeMode.oled:
        return isEn ? 'Pure black for OLED displays' : 'أسود كامل لشاشات OLED';
    }
  }

  // Font labels
  String fontLabel(String family) {
    switch (family) {
      case 'Amiri':
        return isEn ? 'Amiri' : 'أميري';
      case 'ScheherazadeNew':
        return isEn ? 'Scheherazade' : 'شهرزاد';
      case 'IBMPlexSansArabic':
        return isEn ? 'IBM Plex Arabic' : 'بليكس العربي';
      case 'Noor':
        return isEn ? 'Noor Hira' : 'نور حراء';
      default:
        return family;
    }
  }

  String fontSubtitle(String family) {
    switch (family) {
      case 'Amiri':
        return isEn
            ? 'Clear Naskh tailored for diacritics'
            : 'نسخ واضح مناسب للتشكيل';
      case 'ScheherazadeNew':
        return isEn
            ? 'Spacious vocalization and breathing room'
            : 'تشكيل مريح ومساحات أوسع';
      case 'IBMPlexSansArabic':
        return isEn ? 'Modern crisp screen typeface' : 'خط حديث للشاشات';
      case 'Noor':
        return isEn
            ? 'Classic font from the previous release'
            : 'خط تقليدي من الإصدار السابق';
      default:
        return '';
    }
  }

  // Authentic chapter & major part titles
  String chapterTitle(BookChapter chapter) {
    if (!isEn) return chapter.title;
    return kChapterTitlesEn[chapter.id] ?? chapter.title;
  }

  String partTitle(BookPart part) {
    if (!isEn) return part.title;
    switch (part.number) {
      case 1:
        return 'Introduction & Parts of Speech';
      case 2:
        return 'Inflection & Secondary Signs';
      case 3:
        return 'Present-Tense Verb Moods';
      case 4:
        return 'Indefinite & Definite Nouns';
      case 5:
        return 'Subject, Predicate & Modifiers';
      case 6:
        return 'Nominative Constructions';
      case 7:
        return 'Accusative Constructions';
      case 8:
        return 'Genitive Nouns';
      case 9:
        return 'Verbal-Acting Nouns & Appositives';
      case 10:
        return 'Concluding Chapters & Topics';
      default:
        return part.title;
    }
  }

  String partSubtitle(BookPart part) {
    if (!isEn) return part.subtitle;
    switch (part.number) {
      case 1:
        return 'Preface, noun, verb, particle, and definition of speech';
      case 2:
        return 'Types of inflection and the seven exceptional categories';
      case 3:
        return 'Indicative, subjunctive, and jussive present verbs';
      case 4:
        return 'Indefinite and the six definite noun categories';
      case 5:
        return 'Kana, Ma/La/Lat, Inna, La of negation, and Zanna';
      case 6:
        return 'Subject, deputy subject, occupation, and contention';
      case 7:
        return 'Objects, vocative, state, specification, and exception';
      case 8:
        return 'Prepositional phrases and genitive annexation';
      case 9:
        return 'Seven verbal-acting nouns and five appositives';
      case 10:
        return 'Numbers, diptotes, wonder, pause, and Hamzat al-Wasl';
      default:
        return part.subtitle;
    }
  }

  // Book overview
  String get overviewSectionBook => isEn ? 'About the book' : 'عن الكتاب';
  String get overviewBookBody => isEn
      ? 'Sharh Qatr al-Nada wa-Ball al-Sada is one of the most widely studied Arabic grammar works. Imam Ibn Hisham first wrote the concise Matn (Qatr al-Nada), then composed this lucid commentary covering morphology and syntax from words and speech through numbers, diptotes, wonder, pause, and Hamzat al-Wasl.'
      : '«شرح قطر الندى وبلّ الصدى» من أوسع كتب النحو العربي انتشاراً وتدريساً. صاغ الإمام ابن هشام أولاً أصله الموجز «متن قطر الندى»، ثم وضع عليه شرحاً محرَّراً يتناول أبواب النحو من الكلمة والكلام حتى العدد وموانع الصرف والتعجب والوقف وهمزة الوصل.';
  String get overviewCurriculumTitle =>
      isEn ? 'Traditional study sequence' : 'التدرّج النحوي';
  List<String> get overviewCurriculumSteps => isEn
      ? const [
          'Matn al-Ajurrumiyyah',
          'Qatr al-Nada wa-Ball al-Sada',
          'Shudhur al-Dhahab',
          'Awdah al-Masalik ila Alfiyyat Ibn Malik',
        ]
      : const [
          'متن الآجرومية',
          'قطر الندى وبلّ الصدى',
          'شذور الذهب',
          'أوضح المسالك إلى ألفية ابن مالك',
        ];
  String get overviewAuthorTitle => isEn ? 'Author biography' : 'ترجمة المؤلف';
  String get overviewAuthorBody => isEn
      ? 'Jamal al-Din Abu Muhammad Abd Allah ibn Yusuf ibn Ahmad ibn Hisham al-Ansari, born in Cairo in 708 AH (1309 CE) and passed away there in 761 AH (1360 CE). Among his celebrated works are Mughni al-Labib, Shudhur al-Dhahab, and Awdah al-Masalik.'
      : 'جمال الدين أبو محمد عبد الله بن يوسف بن أحمد بن هشام الأنصاري المصري، وُلد بالقاهرة سنة ٧٠٨ هـ (١٣٠٩ م) وتوفي بها سنة ٧٦١ هـ (١٣٦٠ م). من أشهر مؤلفاته: «مغني اللبيب»، و«شذور الذهب»، و«أوضح المسالك».';
  String get overviewCommentariesTitle =>
      isEn ? 'Notable commentaries & editions' : 'أبرز الشروح والتحقيقات';
  List<String> get overviewCommentaries => isEn
      ? const [
          'Mujib al-Nida by al-Fakihi (d. 972 AH)',
          'Mughith al-Nida by al-Khatib al-Shirbini (d. 977 AH)',
          'Hashiyat al-Suja‘i (d. 1177 AH)',
          'Glosses of al-Alusi and Ibn Ashur',
          'Critical edition by Muhammad Muhyi al-Din Abd al-Hamid',
        ]
      : const [
          '«مجيب الندا» للفاكهي (ت ٩٧٢ هـ)',
          '«مغيث الندا» للخطيب الشربيني (ت ٩٧٧ هـ)',
          '«حاشية السجاعي» (ت ١١٧٧ هـ)',
          '«حاشية الألوسي» وحاشية ابن عاشور',
          'تحقيق محمد محيي الدين عبد الحميد',
        ];

  // Developers
  String get originalDeveloper =>
      isEn ? 'Original developer' : 'المطوّر الأصلي';
  String get contributors => isEn ? 'Contributors' : 'المساهمون';
  String get devUsmanRole => isEn
      ? 'Software & app developer from Kashmir'
      : 'مطوّر تطبيقات وبرمجيات من كشمير';
  String get devHashimRole => isEn
      ? 'UI/UX and feature improvements'
      : 'تحسين تجربة الاستخدام والوظائف';
  String openUrlError(String url) =>
      isEn ? 'Could not open link: $url' : 'تعذّر فتح الرابط: $url';

  // Privacy Policy
  List<(String, String)> get privacyItems => isEn
      ? const [
          (
            'Privacy first',
            'The app requires no account, collects no personal data, and performs zero tracking.',
          ),
          (
            'Local storage only',
            'Your settings, reading position, bookmarks, and notes are stored strictly on your device.',
          ),
          (
            'Fully offline',
            'Works completely without internet access. External links open only when you tap them.',
          ),
          (
            'Contact',
            'USMAN BHAT · apps.usmanbhatt@gmail.com',
          ),
        ]
      : const [
          (
            'الخصوصية أولاً',
            'لا يطلب التطبيق حساباً ولا يجمع أي بيانات شخصية ولا يتتبع استخدامك.',
          ),
          (
            'تخزين محلي فقط',
            'تُحفظ الإعدادات وموضع القراءة والعلامات والملاحظات محلياً على جهازك بالكامل.',
          ),
          (
            'العمل دون اتصال',
            'يعمل التطبيق بالكامل دون إنترنت. ولا تُفتح الروابط الخارجية إلا عند نقرك عليها.',
          ),
          (
            'التواصل',
            'USMAN BHAT · apps.usmanbhatt@gmail.com',
          ),
        ];
}
