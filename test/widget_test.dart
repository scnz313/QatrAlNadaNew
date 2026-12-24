import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qatar_al_nada/app.dart';
import 'package:qatar_al_nada/core/design/app_colors.dart';
import 'package:qatar_al_nada/core/design/app_typography.dart';
import 'package:qatar_al_nada/core/utils/arabic_text_utils.dart';
import 'package:qatar_al_nada/core/utils/book_content_parser.dart';
import 'package:qatar_al_nada/data/book_catalog.dart';
import 'package:qatar_al_nada/data/book_repository.dart';
import 'package:qatar_al_nada/data/models/book_models.dart';
import 'package:qatar_al_nada/state/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ArabicTextUtils', () {
    test('normalizes diacritics, hamza variants, alif maqsura, and ta marbuta', () {
      expect(
        ArabicTextUtils.normalizeForSearch('إِنَّ الْمُبْتَدَأَ وَالْخَبَرَ'),
        equals('ان المبتدا والخبر'),
      );
      expect(
        ArabicTextUtils.normalizeForSearch('مُصْطَفَىٰ وَرَحْمَةٌ'),
        equals('مصطفي ورحمه'),
      );
    });

    test('strips tashkeel while keeping original letters', () {
      expect(
        ArabicTextUtils.stripTashkeel('فَأَمَّا الاِسْمُ فَيُعْرَفُ بِأَلْ'),
        equals('فأما الاسم فيعرف بأل'),
      );
    });

    test('formats Arabic-Indic digits, thousands separator, and pluralization', () {
      expect(ArabicTextUtils.formatNumber(90), equals('٩٠'));
      expect(ArabicTextUtils.formatNumber(90, useArabicIndic: false), equals('90'));
      expect(ArabicTextUtils.formatCount(36744), equals('٣٦٬٧٤٤'));
      expect(ArabicTextUtils.formatChaptersCount(1), equals('فصل واحد'));
      expect(ArabicTextUtils.formatChaptersCount(2), equals('فصلان'));
      expect(ArabicTextUtils.formatChaptersCount(5), equals('٥ فصول'));
      expect(ArabicTextUtils.formatChaptersCount(14), equals('١٤ فصلاً'));
      expect(ArabicTextUtils.formatMatchesCount(2), equals('موضعان'));
      expect(ArabicTextUtils.formatMatchesCount(55), equals('٥٥ موضعاً'));
    });

    test('whole-word highlight preserves word boundaries for cursive shaping', () {
      final spans = ArabicTextUtils.buildHighlightedSpans(
        text: 'فَأَمَّا الِاسْمُ فَيعرف بأل',
        query: 'الاسم',
        baseStyle: const TextStyle(fontWeight: FontWeight.w400),
        highlightStyle: const TextStyle(fontWeight: FontWeight.w700),
      );
      expect(spans.length, equals(4));
      expect(spans[1].text?.trim(), equals('الِاسْمُ'));
      expect(spans[1].style?.fontWeight, equals(FontWeight.w700));
      expect(spans[0].style?.fontWeight, equals(FontWeight.w400));
    });
  });

  group('BookCatalog & Repository Integrity', () {
    test('10 major parts cover chapters 1..90 continuously without gaps', () {
      expect(BookCatalog.parts.length, equals(10));
      int expected = 1;
      for (final part in BookCatalog.parts) {
        expect(part.startChapterId, equals(expected));
        expected = part.endChapterId + 1;
      }
      expect(expected, equals(91));
    });

    test('loads all 90 chapters, fixes split boundaries, and searches normalized Arabic', () async {
      final repo = BookRepository();
      final chapters = await repo.loadChapters();

      expect(chapters.length, equals(90));
      expect(chapters[11].title, equals('الأسماء الستة'));
      expect(chapters[25].title, equals('القسم الثالث: اسم الإشارة'));
      expect(chapters[57].title, equals('المستثنى بإلا'));
      expect(chapters[61].title, equals('المجرور بالإضافة'));
      expect(chapters[84].title, equals('العلة السابعة: الجمع'));

      expect(chapters[46].paragraphs.first.startsWith('هَ'), isTrue);
      expect(chapters[51].paragraphs.first.startsWith('وَ'), isTrue);
      expect(chapters[71].paragraphs.first.startsWith('الن'), isTrue);

      final results = repo.search(
        chapters: chapters,
        query: 'المبتدا',
        scope: SearchScope.all,
      );
      expect(results, isNotEmpty);
      expect(results.first.chapter.id, equals(31));

      final matnResults = repo.search(
        chapters: chapters,
        query: 'كان',
        scope: SearchScope.matn,
      );
      expect(matnResults, isNotEmpty);
      expect(matnResults.every((r) => r.matchedInMatn), isTrue);
    });

    test('BookContentParser leaves clean text untouched', () {
      final paras = BookContentParser.parseParagraphs(1, 'بِسم الله\n\nالْحَمد لله');
      expect(paras.length, equals(2));
      expect(paras.first, equals('بِسم الله'));
    });
  });

  testWidgets('Antigravity Mobile UI renders Home, Switcher, Search, Library, Settings, and Reader on phone width', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final chapters = await tester.runAsync(() => BookRepository().loadChapters());
    expect(chapters, isNotNull);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chaptersProvider.overrideWith((ref) async => chapters!),
        ],
        child: const QatrAlNadaApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify Antigravity-style Home bar & floating search pill (no bottom nav bar)
    expect(find.text('كل الأبواب'), findsOneWidget);
    expect(find.text('ابحث في المتن أو الشرح...'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    // Open Parts Switcher bottom sheet
    await tester.tap(find.text('كل الأبواب'));
    await tester.pumpAndSettle();
    expect(find.text('الأبواب والمكتبة'), findsOneWidget);
    await tester.tap(find.byTooltip('إغلاق'));
    await tester.pumpAndSettle();

    // Open Search via floating bottom pill
    await tester.tap(find.text('ابحث في المتن أو الشرح...'));
    await tester.pumpAndSettle();
    expect(find.text('موضوعات شائعة'), findsOneWidget);
    await tester.tap(find.byTooltip('رجوع'));
    await tester.pumpAndSettle();

    // Open Settings via top capsule gear icon
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('المظهر'), findsOneWidget);
    await tester.tap(find.byTooltip('رجوع'));
    await tester.pumpAndSettle();

    // Open Chapter 3 Reader in Arabic
    await tester.tap(find.text('علامات الاسم').first);
    await tester.pumpAndSettle();
    expect(find.text('المتن'), findsOneWidget);
    expect(find.text('الشرح'), findsOneWidget);

    // Bookmark chapter 3 and navigate back
    await tester.tap(find.byTooltip('خيارات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ علامة مرجعية'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('رجوع'));
    await tester.pumpAndSettle();

    // Verify bookmark badge & Library Progress tab shows Recently read
    await tester.tap(find.byTooltip('المكتبة والعلامات'));
    await tester.pumpAndSettle();
    expect(find.text('العلامات'), findsOneWidget);
    await tester.tap(find.text('التقدّم'));
    await tester.pumpAndSettle();
    expect(find.text('سجل القراءة'), findsOneWidget);
    await tester.tap(find.byTooltip('رجوع'));
    await tester.pumpAndSettle();

    // Switch app language live to English (LTR)
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    // Verify English Home chrome (LTR) with authentic Arabic titles preserved
    expect(find.text('All Parts'), findsOneWidget);
    expect(find.text('Search Matn or Sharh...'), findsOneWidget);
    expect(find.text('Continue reading'), findsOneWidget);
    expect(find.text('علامات الاسم'), findsWidgets);

    // Verify English Switcher sheet
    await tester.tap(find.text('All Parts'));
    await tester.pumpAndSettle();
    expect(find.text('Parts & Library'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    // Verify English Reader chrome while Matn stays RTL
    await tester.tap(find.text('علامات الاسم').first);
    await tester.pumpAndSettle();
    expect(find.text('Matn'), findsOneWidget);
    expect(find.text('Sharh'), findsOneWidget);
  });

  test('HighlightEntry.copyWith clears notes explicitly when requested', () {
    final entry = HighlightEntry(
      id: 'h1',
      chapterIndex: 2,
      paragraphIndex: 0,
      text: 'فأما الاسم',
      colorToken: 'amber',
      note: 'ملاحظة قديمة',
      createdAt: DateTime(2026, 1, 1),
    );
    final updated = entry.copyWith(colorToken: 'blue', clearNote: true);
    expect(updated.colorToken, equals('blue'));
    expect(updated.note, isNull);
  });

  group('Reading Engine v3.3.0 Integrity', () {
    test('segmentSharhParagraph preserves 100% of text verbatim across all 90 chapters', () async {
      final chapters = await BookRepository().loadChapters();
      var totalBefore = 0;
      var totalAfter = 0;

      for (final ch in chapters) {
        for (final raw in ch.sharhParagraphs) {
          final expected = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
          if (expected.isEmpty) continue;
          totalBefore++;
          final segs = BookContentParser.segmentSharhParagraph(raw);
          expect(segs, isNotEmpty);
          totalAfter += segs.length;
          final rejoined = segs.map((s) => s.text).join(' ');
          expect(
            rejoined,
            equals(expected),
            reason: 'Text drift in chapter ${ch.id}',
          );
        }
      }

      expect(totalAfter, greaterThan(totalBefore + 120));

      // Verify chapter 20 (longest wall of text) breaks cleanly & flags objection/reply.
      final ch20Segs =
          BookContentParser.segmentSharhParagraph(chapters[19].sharhParagraphs.first);
      expect(ch20Segs.length, greaterThanOrEqualTo(5));
      expect(ch20Segs.any((s) => s.kind == TextSegmentKind.question), isTrue);
      expect(ch20Segs.any((s) => s.kind == TextSegmentKind.answer), isTrue);
    });

    test('ReaderSettings.fromJson stays backward-compatible with older persisted JSON', () {
      final legacy = ReaderSettings.fromJson(const {
        'themeMode': 'parchment',
        'fontFamily': 'Amiri',
        'fontSize': 22,
      });
      expect(legacy.themeMode.id, equals('paper'));
      expect(legacy.fontSize, equals(22.0));
      expect(legacy.smartParagraphs, isTrue);
      expect(legacy.focusRulerMode, isFalse);
      expect(legacy.tapEdgesToTurn, isTrue);
      expect(legacy.keepScreenAwake, isFalse);
      expect(legacy.readingBrightness, equals(1.0));
      expect(legacy.justifyText, isFalse);
    });

    test('optical font scaling normalizes perceived size across Arabic typefaces', () {
      final amiri = AppTypography.effectiveFontSize('Amiri', 20);
      final scheherazade =
          AppTypography.effectiveFontSize('ScheherazadeNew', 20);
      final plex = AppTypography.effectiveFontSize('IBMPlexSansArabic', 20);
      expect(amiri, equals(20.0));
      expect(scheherazade, greaterThan(amiri));
      expect(plex, lessThan(amiri));
    });
  });

  testWidgets('Reader supports In-Chapter Find, Focus/Zen mode, and quick font stepper', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final chapters = await tester.runAsync(() => BookRepository().loadChapters());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chaptersProvider.overrideWith((ref) async => chapters!),
        ],
        child: const QatrAlNadaApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Open Chapter 20 (long discourse chapter with objection/reply)
    await tester.scrollUntilVisible(
      find.text('ما يجزم فعلاً واحداً'),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('ما يجزم فعلاً واحداً').first);
    await tester.pumpAndSettle();

    // Verify smart discourse cue labels rendered cleanly inside Ch 20
    expect(find.text('سؤال'), findsWidgets);
    expect(find.text('جواب'), findsWidgets);

    // Open In-Chapter Find bar and search "الطلب"
    await tester.tap(find.byTooltip('خيارات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('البحث داخل الفصل'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'الطلب');
    await tester.pumpAndSettle();
    expect(find.textContaining('/'), findsWidgets);
    await tester.tap(find.byTooltip('الموضع التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('إغلاق'));
    await tester.pumpAndSettle();

    // Open Quick Display Settings sheet and test A+ stepper
    await tester.tap(find.byTooltip('إعدادات العرض'));
    await tester.pumpAndSettle();
    expect(find.text('تقسيم الفقرات الذكي'), findsOneWidget);
    expect(find.text('إضاءة القراءة'), findsOneWidget);
    await tester.tap(find.text('أ+'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('إغلاق'));
    await tester.pumpAndSettle();

    // Enter & exit Focus / Zen mode
    await tester.tap(find.byTooltip('خيارات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('وضع القراءة الصافية'));
    await tester.pumpAndSettle();
    expect(find.text('إظهار الأدوات'), findsOneWidget);
    await tester.tap(find.text('إظهار الأدوات'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('خيارات'), findsOneWidget);
  });
}
