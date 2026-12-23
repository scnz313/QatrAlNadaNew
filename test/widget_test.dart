import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qatar_al_nada/app.dart';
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

    test('formats Arabic-Indic digits and thousands separator', () {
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

    test('loads all 90 authentic chapters, fixes split boundaries, and searches normalized Arabic', () async {
      final repo = BookRepository();
      final chapters = await repo.loadChapters();

      expect(chapters.length, equals(90));
      // Verify OCR heading corrections
      expect(chapters[11].title, equals('الأسماء الستة'));
      expect(chapters[25].title, equals('القسم الثالث: اسم الإشارة'));
      expect(chapters[57].title, equals('المستثنى بإلا'));
      expect(chapters[61].title, equals('المجرور بالإضافة'));
      expect(chapters[84].title, equals('العلة السابعة: الجمع'));

      // Verify split-boundary leading letters restored
      expect(chapters[46].paragraphs.first.startsWith('هَ'), isTrue);
      expect(chapters[51].paragraphs.first.startsWith('وَ'), isTrue);
      expect(chapters[71].paragraphs.first.startsWith('الن'), isTrue);

      // Verify diacritic-insensitive search finds vowelled text
      final results = repo.search(
        chapters: chapters,
        query: 'المبتدا',
        scope: SearchScope.all,
      );
      expect(results, isNotEmpty);
      expect(results.first.chapter.id, equals(31));

      // Verify Matn-only search works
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

  testWidgets('App launches in RTL Arabic with v3.0 navigation and renders Home, Search, Settings, and Reader', (tester) async {
    SharedPreferences.setMockInitialValues({});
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
    await tester.pump(const Duration(milliseconds: 700));

    // Verify authentic Arabic book masthead & navigation destinations
    expect(find.text('شَرحُ قَطْرِ النَّدَى'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('البحث'), findsOneWidget);
    expect(find.text('المكتبة'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);

    // Switch to Search tab
    await tester.tap(find.text('البحث'));
    await tester.pumpAndSettle();
    expect(find.text('البحث في الكتاب'), findsOneWidget);

    // Switch to Library tab
    await tester.tap(find.text('المكتبة'));
    await tester.pumpAndSettle();
    expect(find.text('مكتبتي'), findsOneWidget);

    // Switch to Settings tab and verify live preview
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.text('معاينة مباشرة لصفحة القراءة'), findsOneWidget);

    // Return to Home and open ReaderScreen via Continue Reading bar
    await tester.tap(find.text('الرئيسية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ قراءة الكتاب من المقدمة'));
    await tester.pumpAndSettle();
    expect(find.text('مقدمة'), findsWidgets);
  });
}
