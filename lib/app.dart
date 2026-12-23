import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/design/app_colors.dart';
import 'core/design/app_theme.dart';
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

    return MaterialApp(
      title: 'شرح قطر الندى وبلّ الصدى',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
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

/// Main 4-destination RTL application shell preserving tab state via [IndexedStack].
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  void _openReader(
    BuildContext context,
    int chapterIndex, {
    String? highlightQuery,
    bool matnOnly = false,
  }) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, animation, __) => ReaderScreen(
          initialChapterIndex: chapterIndex,
          highlightQuery: highlightQuery,
          openInMatnOnlyMode: matnOnly,
        ),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(-0.04, 0),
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
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final activeTab = ref.watch(shellTabProvider);

    final pages = [
      HomeScreen(
        onOpenChapter: (idx, {highlightQuery}) =>
            _openReader(context, idx, highlightQuery: highlightQuery),
        onOpenSearch: () => ref.read(shellTabProvider.notifier).state = 1,
        onOpenBookOverview: () => _openPage(
          context,
          BookOverviewScreen(
            onStartReading: () => _openReader(
              context,
              ref.read(readingProgressProvider).lastChapterIndex,
            ),
          ),
        ),
        onOpenMatnOnlyReader: () => _openReader(
          context,
          ref.read(readingProgressProvider).lastChapterIndex,
          matnOnly: true,
        ),
      ),
      SearchScreen(
        onOpenChapter: (idx, {highlightQuery}) =>
            _openReader(context, idx, highlightQuery: highlightQuery),
      ),
      LibraryScreen(
        onOpenChapter: (idx, {highlightQuery}) =>
            _openReader(context, idx, highlightQuery: highlightQuery),
      ),
      SettingsScreen(
        onOpenBookOverview: () => _openPage(
          context,
          BookOverviewScreen(
            onStartReading: () => _openReader(
              context,
              ref.read(readingProgressProvider).lastChapterIndex,
            ),
          ),
        ),
        onOpenDevelopers: () =>
            _openPage(context, const AboutDevelopersScreen()),
        onOpenPrivacyPolicy: () =>
            _openPage(context, const PrivacyPolicyScreen()),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: activeTab,
          children: pages,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: p.hairline, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: activeTab,
          onDestinationSelected: (idx) =>
              ref.read(shellTabProvider.notifier).state = idx,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_outlined),
              selectedIcon: Icon(Icons.search_rounded),
              label: 'البحث',
            ),
            NavigationDestination(
              icon: Icon(Icons.collections_bookmark_outlined),
              selectedIcon: Icon(Icons.collections_bookmark_rounded),
              label: 'المكتبة',
            ),
            NavigationDestination(
              icon: Icon(Icons.tune_outlined),
              selectedIcon: Icon(Icons.tune_rounded),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }
}
