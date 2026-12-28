import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qatar_al_nada/app.dart';
import 'package:qatar_al_nada/core/design/app_colors.dart';
import 'package:qatar_al_nada/core/design/app_typography.dart';
import 'package:qatar_al_nada/core/l10n/app_strings.dart';
import 'package:qatar_al_nada/core/utils/arabic_text_utils.dart';
import 'package:qatar_al_nada/core/utils/book_content_parser.dart';
import 'package:qatar_al_nada/core/utils/highlight_span_builder.dart';
import 'package:qatar_al_nada/data/book_catalog.dart';
import 'package:qatar_al_nada/data/book_repository.dart';
import 'package:qatar_al_nada/data/local_storage_service.dart';
import 'package:qatar_al_nada/data/models/book_models.dart';
import 'package:qatar_al_nada/data/models/flashcard_models.dart';
import 'package:qatar_al_nada/data/study_resources_repository.dart';
import 'package:qatar_al_nada/features/reader/widgets/english_study_widgets.dart';
import 'package:qatar_al_nada/state/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ArabicTextUtils', () {
    test('normalizes diacritics, hamza variants, alif maqsura, and ta marbuta',
        () {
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

    test('formats Arabic-Indic digits, thousands separator, and pluralization',
        () {
      expect(ArabicTextUtils.formatNumber(90), equals('٩٠'));
      expect(ArabicTextUtils.formatNumber(90, useArabicIndic: false),
          equals('90'));
      expect(ArabicTextUtils.formatCount(36744), equals('٣٦٬٧٤٤'));
      expect(ArabicTextUtils.formatChaptersCount(1), equals('فصل واحد'));
      expect(ArabicTextUtils.formatChaptersCount(2), equals('فصلان'));
      expect(ArabicTextUtils.formatChaptersCount(5), equals('٥ فصول'));
      expect(ArabicTextUtils.formatChaptersCount(14), equals('١٤ فصلاً'));
      expect(ArabicTextUtils.formatMatchesCount(2), equals('موضعان'));
      expect(ArabicTextUtils.formatMatchesCount(55), equals('٥٥ موضعاً'));
    });

    test('whole-word highlight preserves word boundaries for cursive shaping',
        () {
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

    test(
        'loads all 90 chapters, fixes split boundaries, and searches normalized Arabic',
        () async {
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
      final paras =
          BookContentParser.parseParagraphs(1, 'بِسم الله\n\nالْحَمد لله');
      expect(paras.length, equals(2));
      expect(paras.first, equals('بِسم الله'));
    });
  });

  testWidgets(
      'Antigravity Mobile UI renders Home, Switcher, Search, Library, Settings, and Reader on phone width',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final chapters =
        await tester.runAsync(() => BookRepository().loadChapters());
    expect(chapters, isNotNull);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chaptersProvider.overrideWith((ref) async => chapters!),
          studyResourcesProvider
              .overrideWith((ref) async => const StudyResources()),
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

    // Verify English Home chrome (LTR) with English chapter titles
    expect(find.text('All Parts'), findsOneWidget);
    expect(find.text('Search Matn or Sharh...'), findsOneWidget);
    expect(find.text('Continue reading'), findsOneWidget);
    expect(find.text('Signs of the Noun'), findsWidgets);

    // Verify English Switcher sheet
    await tester.tap(find.text('All Parts'));
    await tester.pumpAndSettle();
    expect(find.text('Parts & Library'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    // Verify English Reader chrome while authentic Arabic title & Matn stay RTL
    await tester.tap(find.text('Signs of the Noun').first);
    await tester.pumpAndSettle();
    expect(find.text('علامات الاسم'), findsOneWidget);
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
    test(
        'segmentSharhParagraph preserves 100% of text verbatim across all 90 chapters',
        () async {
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
      final ch20Segs = BookContentParser.segmentSharhParagraph(
          chapters[19].sharhParagraphs.first);
      expect(ch20Segs.length, greaterThanOrEqualTo(5));
      expect(ch20Segs.any((s) => s.kind == TextSegmentKind.question), isTrue);
      expect(ch20Segs.any((s) => s.kind == TextSegmentKind.answer), isTrue);
    });

    test(
        'ReaderSettings.fromJson stays backward-compatible with older persisted JSON',
        () {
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

    test(
        'optical font scaling normalizes perceived size across Arabic typefaces',
        () {
      final amiri = AppTypography.effectiveFontSize('Amiri', 20);
      final scheherazade =
          AppTypography.effectiveFontSize('ScheherazadeNew', 20);
      final plex = AppTypography.effectiveFontSize('IBMPlexSansArabic', 20);
      expect(amiri, equals(20.0));
      expect(scheherazade, greaterThan(amiri));
      expect(plex, lessThan(amiri));
    });
  });

  testWidgets(
      'Reader supports In-Chapter Find, Focus/Zen mode, and quick font stepper',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final chapters =
        await tester.runAsync(() => BookRepository().loadChapters());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chaptersProvider.overrideWith((ref) async => chapters!),
          studyResourcesProvider
              .overrideWith((ref) async => const StudyResources()),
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

  group('Notes v2 & English Study v3.4.0', () {
    test(
        'segmentSharhParagraph startInRaw/endInRaw slice raw paragraphs verbatim across all 90 chapters',
        () async {
      final chapters = await BookRepository().loadChapters();
      for (final ch in chapters) {
        for (final raw in ch.sharhParagraphs) {
          final clean = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
          if (clean.isEmpty) continue;
          final segs = BookContentParser.segmentSharhParagraph(raw);
          for (final seg in segs) {
            expect(
              clean.substring(seg.startInRaw, seg.endInRaw),
              equals(seg.text),
              reason: 'Offset mismatch in chapter ${ch.id}',
            );
          }
        }
      }
    });

    test(
        'stripTashkeelWithMap & findPhraseOffsets locate diacritic-stripped and repeated phrases',
        () {
      const raw = 'قَالَ زَيْدٌ وَقَالَ زَيْدٌ ثَانِيَةً';
      final first = ArabicTextUtils.findPhraseOffsets(raw, 'زيد');
      expect(first, isNotNull);
      expect(raw.substring(first!.$1, first.$2), equals('زَيْدٌ'));

      final second = ArabicTextUtils.findPhraseOffsets(
        raw,
        'زيد',
        hintStart: first.$2,
      );
      expect(second, isNotNull);
      expect(second!.$1, greaterThan(first.$2));
      expect(raw.substring(second.$1, second.$2), equals('زَيْدٌ'));
    });

    test(
        'HighlightSpanBuilder projects raw span offsets accurately when tashkeel is hidden',
        () {
      const raw = 'الْكَلِمَةُ قَوْلٌ مُفْرَدٌ';
      final start = raw.indexOf('قَوْلٌ');
      final end = start + 'قَوْلٌ'.length;
      final entry = HighlightEntry(
        id: 'h1',
        chapterIndex: 1,
        paragraphIndex: 0,
        startOffset: start,
        endOffset: end,
        text: 'قَوْلٌ',
        colorToken: 'purple',
        note: 'جنس قريب',
        tags: const ['definition'],
        createdAt: DateTime(2026, 12, 24),
      );
      final projected = HighlightSpanBuilder.projectToDisplay(
        rawParagraph: raw,
        segStartInRaw: 0,
        segEndInRaw: raw.length,
        showTashkeel: false,
        highlights: [entry],
      );
      expect(projected, hasLength(1));
      final stripped = ArabicTextUtils.stripTashkeel(raw);
      expect(
        stripped.substring(projected.first.start, projected.first.end),
        equals('قول'),
      );
    });

    test(
        'HighlightsNotifier supports multiple highlights per paragraph, standalone notes, JSON & Markdown export-import',
        () async {
      SharedPreferences.setMockInitialValues({});
      final storage = LocalStorageService();
      final notifier = HighlightsNotifier(storage);
      final chapters = await BookRepository().loadChapters();

      notifier.saveHighlight(
        chapterIndex: 1,
        paragraphIndex: 0,
        startOffset: 0,
        endOffset: 10,
        text: 'تطلق الكلمة',
        colorToken: 'amber',
        tags: const ['definition'],
      );
      notifier.saveHighlight(
        chapterIndex: 1,
        paragraphIndex: 0,
        startOffset: 20,
        endOffset: 30,
        text: 'القول المفرد',
        colorToken: 'purple',
        note: 'تعريف مهم',
        tags: const ['rule'],
      );
      notifier.saveHighlight(
        chapterIndex: 1,
        paragraphIndex: -1,
        text: '',
        colorToken: 'blue',
        title: 'ملخص الفصل',
        note: 'أقسام الكلمة ثلاثة بالاستقراء',
        isStandalone: true,
      );

      expect(notifier.forParagraph(1, 0), hasLength(2));
      expect(notifier.standaloneForChapter(1), hasLength(1));

      final md = notifier.exportAsMarkdown(
        chapters,
        AppStrings.of(AppLanguage.en),
      );
      expect(md, contains('تطلق الكلمة'));
      expect(md, contains('القول المفرد'));
      expect(md, contains('ملخص الفصل'));
      expect(md, contains('#Definition'));

      final backup = notifier.exportAsJson();
      notifier.clearAll();
      expect(notifier.state, isEmpty);
      final imported = notifier.importFromJson(backup);
      expect(imported, equals(3));
      expect(notifier.state, hasLength(3));
    });

    test(
        'StudyResources loads Nahw glossary, Kaikki lexicon, and all 90 chapters (391 paragraphs) 1:1 translations',
        () async {
      final resources = await StudyResourcesRepository().load();
      final chapters = await BookRepository().loadChapters();

      expect(resources.glossary.length, greaterThanOrEqualTo(125));
      expect(resources.lexicon.length, greaterThanOrEqualTo(3000));

      // Verify stem stripping + glossary lookup
      final hit1 = resources.lookupWord('التَّنْوِين');
      expect(hit1.glossaryTerm, isNotNull);
      expect(hit1.glossaryTerm!.transliteration, contains('tanw'));

      final hit2 = resources.lookupWord('وبالتنوين');
      expect(hit2.glossaryTerm, isNotNull);
      expect(hit2.matchedViaStem, isTrue);

      final hit3 = resources.lookupWord('المستتر');
      expect(hit3.glossaryTerm, isNotNull);
      expect(hit3.glossaryTerm!.english, contains('Covert'));

      // Verify verified OCR corrections across batches (including v1.1 Q. 34:10 & Ch. 90)
      expect(chapters[88].paragraphs[1], contains('وإن شَجَرَة'));
      expect(chapters[88].paragraphs[1], isNot(contains('ووإن')));
      expect(chapters[9].paragraphs[1], isNot(contains('لَيْسَ لَيْسَ')));
      expect(chapters[12].paragraphs[2], isNot(contains('الزول')));
      expect(chapters[17].paragraphs[18], contains('الطلبيتين'));
      expect(
          chapters[46].paragraphs[1], contains('يَا جِبَالُ أَوِّبِي مَعَهُ'));
      expect(chapters[46].paragraphs[1], isNot(contains('يَا جبان')));
      expect(chapters[46].paragraphs[4], contains('وَقَالَ الْمبرد'));
      expect(chapters[69].paragraphs[1], contains('الأفضلون'));
      expect(chapters[71].paragraphs[7], contains('سيبويه'));
      expect(chapters[74].paragraphs[2], contains('جاء زيد'));
      expect(chapters[74].paragraphs[10], contains('الهمزة'));
      expect(chapters[86].paragraphs[0], contains('وتأثير الثَّالِث'));
      expect(chapters[87].paragraphs[1], contains('الشاعر'));
      expect(chapters[89].paragraphs[2], contains('فهمزاته همزات قطع'));
      expect(chapters[89].paragraphs[2], isNot(contains('همزاته همزاته')));

      // Verify all 90 chapter titles have distinct English translations
      final enStrings = AppStrings.of(AppLanguage.en);
      for (final ch in chapters) {
        final enTitle = enStrings.chapterTitle(ch);
        expect(enTitle, isNotEmpty, reason: 'Empty EN title for ch ${ch.id}');
        expect(enTitle, isNot(equals(ch.title)),
            reason: 'Missing EN title for ch ${ch.id}');
      }

      // Verify ALL 90 chapters / 391 paragraphs align verbatim 1:1 with canonical tokens
      var verifiedParagraphs = 0;
      var verifiedWords = 0;
      for (int chIdx = 0; chIdx < chapters.length; chIdx++) {
        final paras = chapters[chIdx].paragraphs;
        for (int pIdx = 0; pIdx < paras.length; pIdx++) {
          final tr = resources.translationFor(chIdx, pIdx);
          expect(tr, isNotNull,
              reason: 'Missing translation ch${chIdx + 1} p$pIdx');
          expect(tr!.english, isNotEmpty);
          final rawTokens = paras[pIdx].split(' ');
          expect(
            tr.wordGlosses.map((e) => e.$1).toList(),
            equals(rawTokens),
            reason: 'Word-by-word misalignment in ch${chIdx + 1} p$pIdx',
          );
          verifiedParagraphs++;
          verifiedWords += rawTokens.length;
        }
      }
      expect(verifiedParagraphs, equals(391));
      expect(verifiedWords, equals(36739));
    });

    testWidgets(
        'WordByWordInterlinearView highlights single-word and multi-word search queries',
        (tester) async {
      final resources =
          await tester.runAsync(() => StudyResourcesRepository().load());
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark().copyWith(extensions: const [AgyPalette.dark]),
          home: Scaffold(
            body: WordByWordInterlinearView(
              pairs: const [
                ('تطلق', 'is-applied'),
                ('الْكَلِمَةُ', 'the-word'),
                ('فِي', 'in'),
                ('اللُّغَةِ', 'the-language'),
              ],
              fontFamily: 'Amiri',
              fontSize: 20,
              showTashkeel: true,
              isMatn: false,
              resources: resources!,
              strings: AppStrings.of(AppLanguage.en),
              searchQuery: 'الكلمة في',
              isActiveSearchMatch: true,
              onTapWord: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final mats = tester.widgetList<Material>(find.byType(Material)).toList();
      final highlighted =
          mats.where((m) => m.color == AgyPalette.dark.searchMatchBg).toList();
      expect(highlighted.length, equals(2));
    });

    testWidgets(
        'Reader switches to Parallel EN and Word by word, and Library filters standalone notes',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      final chapters =
          await tester.runAsync(() => BookRepository().loadChapters());
      final resources =
          await tester.runAsync(() => StudyResourcesRepository().load());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            chaptersProvider.overrideWith((ref) async => chapters!),
            studyResourcesProvider.overrideWith((ref) async => resources!),
          ],
          child: const QatrAlNadaApp(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Open Chapter 2 (included in pilot)
      await tester.tap(find.text('تعريف الكلمة وأقسامها').first);
      await tester.pumpAndSettle();

      // Test direct on-page EN header toggle (no need to visit settings!)
      await tester.tap(find.byTooltip('إظهار/إخفاء الترجمة الإنجليزية'));
      await tester.pumpAndSettle();
      expect(find.text('مسودة آلية'), findsOneWidget);
      expect(find.text('موازية'), findsOneWidget);
      expect(find.text('كلمة بكلمة'), findsOneWidget);
      expect(find.textContaining('qawl mufrad'), findsOneWidget);
      expect(find.textContaining('[Matn:]'), findsNothing);

      // Switch to Word by word mode directly via the inline bar and tap a glossary word
      await tester.tap(find.text('كلمة بكلمة'));
      await tester.pumpAndSettle();
      expect(find.text('the word'), findsWidgets);

      await tester.tap(find.text('الْكَلِمَة').first);
      await tester.pumpAndSettle();
      expect(find.text('مصطلح نحوي'), findsOneWidget);
      expect(find.textContaining('al-kalimah'), findsOneWidget);

      // Close lookup sheet and hide translation directly via the inline bar × icon
      await tester.tap(find.byTooltip('إغلاق'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('إخفاء'));
      await tester.pumpAndSettle();
      expect(find.text('مسودة آلية'), findsNothing);
    });

    test(
        'parseEnglishPieces strips raw markers and formatWordGloss preserves Arabic al-',
        () {
      final pieces = parseEnglishPieces(
        'Intro text. [Note: source typo.] [Matn:] As for the noun.',
      );
      expect(pieces, hasLength(3));
      expect(pieces[0].kind, EnglishPieceKind.prose);
      expect(pieces[1].kind, EnglishPieceKind.note);
      expect(pieces[1].text, equals('source typo.'));
      expect(pieces[2].kind, EnglishPieceKind.matn);
      expect(pieces[2].text, equals('As for the noun.'));

      expect(formatWordGloss('in-the-name-of'), equals('in the name of'));
      expect(formatWordGloss('and-al-ʿUqaylī'), equals('and al-ʿUqaylī'));
      expect(formatWordGloss('[Matn]'), equals('Matn'));

      final isolated = ArabicTextUtils.isolateArabicRuns(
        'reads "موظعة" for "موعظة" (الحديث عنه).',
      );
      expect(isolated, contains('\u2067موظعة\u2069'));
      expect(isolated, contains('\u2067موعظة\u2069'));
      expect(isolated, contains('\u2067الحديث\u00A0عنه\u2069'));
    });

    test(
        'DESIGN.md palettes keep high monochrome contrast across all four themes',
        () {
      double contrastRatio(Color a, Color b) {
        final l1 = a.computeLuminance();
        final l2 = b.computeLuminance();
        final hi = l1 > l2 ? l1 : l2;
        final lo = l1 > l2 ? l2 : l1;
        return (hi + 0.05) / (lo + 0.05);
      }

      for (final mode in ReadingThemeMode.values) {
        final p = AgyPalette.forMode(mode);
        expect(
          contrastRatio(p.accent, p.onAccent),
          greaterThanOrEqualTo(10.0),
          reason: 'accent/onAccent contrast failed for $mode',
        );
        expect(
          contrastRatio(p.readingInk, p.canvas),
          greaterThanOrEqualTo(10.0),
          reason: 'readingInk/canvas contrast failed for $mode',
        );
        expect(
          contrastRatio(p.inkMuted, p.canvas),
          greaterThanOrEqualTo(4.5),
          reason: 'inkMuted/canvas AA contrast failed for $mode',
        );
      }
    });

    test('FlashcardReviewState SM-2 schedules intervals and persists via JSON',
        () async {
      SharedPreferences.setMockInitialValues({});
      final t0 = DateTime.utc(2026, 12, 26, 12, 0);
      const fresh = FlashcardReviewState();
      expect(fresh.isNew, isTrue);
      expect(fresh.isDue(t0), isTrue);

      final good1 = fresh.schedule(ReviewQuality.good, now: t0);
      expect(good1.repetitions, equals(1));
      expect(good1.intervalDays, equals(1));
      expect(good1.isDue(t0), isFalse);

      final good2 = good1.schedule(ReviewQuality.good, now: t0);
      expect(good2.intervalDays, equals(6));

      final good3 = good2.schedule(ReviewQuality.good, now: t0);
      expect(good3.intervalDays, equals(15));

      final easy1 = fresh.schedule(ReviewQuality.easy, now: t0);
      expect(easy1.intervalDays, equals(4));
      expect(easy1.easeFactor, equals(2.65));

      final hard1 = fresh.schedule(ReviewQuality.hard, now: t0);
      expect(hard1.intervalDays, equals(1));
      expect(hard1.easeFactor, equals(2.35));

      final lapsed = good3.schedule(ReviewQuality.again, now: t0);
      expect(lapsed.repetitions, equals(0));
      expect(lapsed.intervalDays, equals(0));
      expect(lapsed.lapses, equals(1));
      expect(lapsed.easeFactor, equals(2.3));

      final storage = LocalStorageService();
      await storage.saveFlashcardReviews({'g_test': good2});
      final loaded = await storage.loadFlashcardReviews();
      expect(loaded['g_test']?.intervalDays, equals(6));
      expect(loaded['g_test']?.repetitions, equals(2));
    });

    testWidgets(
        'FlashcardsScreen opens from Library, reveals SM-2 buttons, grades, and persists',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      final chapters =
          await tester.runAsync(() => BookRepository().loadChapters());
      final resources =
          await tester.runAsync(() => StudyResourcesRepository().load());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            chaptersProvider.overrideWith((ref) async => chapters!),
            studyResourcesProvider.overrideWith((ref) async => resources!),
          ],
          child: const QatrAlNadaApp(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Navigate Home -> Library -> Flashcards
      await tester.tap(find.byTooltip('المكتبة والعلامات'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('المراجعة بالبطاقات'));
      await tester.pumpAndSettle();

      expect(find.text('المراجعة بالبطاقات'), findsOneWidget);
      expect(find.text('انقر البطاقة لإظهار الجواب'), findsWidgets);
      expect(find.textContaining('مستحقة'), findsOneWidget);
      expect(find.textContaining('١ / '), findsOneWidget);

      // Tap reveal button -> shows 4 SM-2 buttons with interval previews
      await tester.tap(find.byType(FilledButton).first);
      await tester.pumpAndSettle();
      expect(find.text('إعادة'), findsOneWidget);
      expect(find.text('صعب'), findsOneWidget);
      expect(find.text('جيد'), findsOneWidget);
      expect(find.text('سهل'), findsOneWidget);

      await tester.tap(find.text('جيد'));
      await tester.pumpAndSettle();
      expect(find.text('انقر البطاقة لإظهار الجواب'), findsWidgets);
      expect(find.textContaining('٢ / '), findsOneWidget);
      expect(find.textContaining('١١٧ مستحقة'), findsOneWidget);

      // Grading Again re-queues the card and keeps it counted as due
      await tester.tap(find.byType(FilledButton).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('إعادة'));
      await tester.pumpAndSettle();
      expect(find.textContaining('٢ / '), findsOneWidget);
      expect(find.textContaining('١١٧ مستحقة'), findsOneWidget);

      final saved = await tester.runAsync(
        () => LocalStorageService().loadFlashcardReviews(),
      );
      expect(saved, isNotEmpty);
      expect(saved!.values.first.intervalDays, equals(1));
    });
  });
}
