import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/design/app_colors.dart';
import 'core/design/app_theme.dart';
import 'core/l10n/app_strings.dart';
import 'data/study_resources_repository.dart';
import 'features/about/about_developers_screen.dart';
import 'features/about/book_overview_screen.dart';
import 'features/about/privacy_policy_screen.dart';
import 'features/home/home_screen.dart';
import 'features/library/library_screen.dart';
import 'features/reader/reader_screen.dart';
import 'features/search/search_screen.dart';
import 'features/settings/settings_screen.dart';
import 'state/providers.dart';

class QatrAlNadaApp extends ConsumerWidget {
  const QatrAlNadaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(
      readerSettingsProvider.select((s) => s.themeMode),
    );
    final lang = ref.watch(appLanguageProvider);
    final strings = AppStrings.of(lang);

    return MaterialApp(
      title: strings.appTitle,
      debugShowCheckedModeBanner: false,
      locale: lang.locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildQatrTheme(themeMode),
      home: const AppShell(),
    );
  }
}

/// Adaptive Antigravity Mobile shell:
/// - Phones (<840px): single-hand Home dashboard with floating bottom pill bar (no bulky bottom nav bar).
/// - Tablets / Foldables / Desktop (>=840px): side-by-side split workspace matching `fold.jpg` & `ios.jpg`.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _selectedSplitChapter = 0;
  bool _splitWasWide = false;
  String? _splitHighlightQuery;
  String? _splitTargetHighlightId;
  int? _splitTargetParagraphIndex;
  bool _splitMatnOnly = false;
  int _splitRequestToken = 0;

  @override
  void initState() {
    super.initState();
    // Pre-warm offline glossary, lexicon, and pilot translation pack after first frame
    // so the very first word tap or English toggle opens instantaneously.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(studyResourcesProvider);
    });
  }

  void _openReader(
    BuildContext context,
    int chapterIndex, {
    String? highlightQuery,
    String? targetHighlightId,
    int? targetParagraphIndex,
    bool matnOnly = false,
    bool isWide = false,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (isWide) {
      setState(() {
        _selectedSplitChapter = chapterIndex;
        _splitHighlightQuery = highlightQuery;
        _splitTargetHighlightId = targetHighlightId;
        _splitTargetParagraphIndex = targetParagraphIndex;
        _splitMatnOnly = matnOnly;
        _splitRequestToken++;
      });
      return;
    }

    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (_, __, ___) => ReaderScreen(
          initialChapterIndex: chapterIndex,
          highlightQuery: highlightQuery,
          targetHighlightId: targetHighlightId,
          targetParagraphIndex: targetParagraphIndex,
          openInMatnOnlyMode: matnOnly,
        ),
        transitionsBuilder: (_, animation, __, child) {
          final curved =
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.025),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _openPage(BuildContext context, Widget page) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _openSearch(BuildContext context, bool isWide) {
    _openPage(
      context,
      SearchScreen(
        onOpenChapter: (idx, {highlightQuery}) {
          Navigator.of(context).pop();
          _openReader(
            context,
            idx,
            highlightQuery: highlightQuery,
            isWide: isWide,
          );
        },
      ),
    );
  }

  void _openLibrary(BuildContext context, int initialTab, bool isWide) {
    _openPage(
      context,
      LibraryScreen(
        initialTab: initialTab,
        onOpenChapter: (
          idx, {
          highlightQuery,
          targetHighlightId,
          targetParagraphIndex,
        }) {
          Navigator.of(context).pop();
          _openReader(
            context,
            idx,
            highlightQuery: highlightQuery,
            targetHighlightId: targetHighlightId,
            targetParagraphIndex: targetParagraphIndex,
            isWide: isWide,
          );
        },
      ),
    );
  }

  void _openSettings(BuildContext context, bool isWide) {
    _openPage(
      context,
      SettingsScreen(
        onOpenBookOverview: () => _openPage(
          context,
          BookOverviewScreen(
            onStartReading: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              _openReader(
                context,
                ref.read(readingProgressProvider).lastChapterIndex,
                isWide: isWide,
              );
            },
          ),
        ),
        onOpenDevelopers: () =>
            _openPage(context, const AboutDevelopersScreen()),
        onOpenPrivacyPolicy: () =>
            _openPage(context, const PrivacyPolicyScreen()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 840;
        if (isWide && !_splitWasWide) {
          _selectedSplitChapter =
              ref.read(readingProgressProvider).lastChapterIndex;
        }
        _splitWasWide = isWide;

        final home = HomeScreen(
          activeChapterIndex: isWide ? _selectedSplitChapter : null,
          onOpenChapter: (idx, {highlightQuery, matnOnly = false}) =>
              _openReader(
            context,
            idx,
            highlightQuery: highlightQuery,
            matnOnly: matnOnly,
            isWide: isWide,
          ),
          onOpenSearch: () => _openSearch(context, isWide),
          onOpenSettings: () => _openSettings(context, isWide),
          onOpenLibraryTab: (tab) => _openLibrary(context, tab, isWide),
        );

        if (!isWide) {
          return Scaffold(backgroundColor: p.canvas, body: home);
        }

        return Scaffold(
          backgroundColor: p.canvas,
          body: Row(
            children: [
              SizedBox(width: 340, child: home),
              VerticalDivider(width: 1, thickness: 0.75, color: p.divider),
              Expanded(
                child: ReaderScreen(
                  initialChapterIndex: _selectedSplitChapter,
                  highlightQuery: _splitHighlightQuery,
                  targetHighlightId: _splitTargetHighlightId,
                  targetParagraphIndex: _splitTargetParagraphIndex,
                  openInMatnOnlyMode: _splitMatnOnly,
                  requestToken: _splitRequestToken,
                  embedded: true,
                  onChapterChanged: (idx) {
                    if (_selectedSplitChapter != idx && mounted) {
                      setState(() => _selectedSplitChapter = idx);
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
