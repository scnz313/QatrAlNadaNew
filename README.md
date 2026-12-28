# Sharḥ Qaṭr al-Nadā wa-Ball al-Ṣadā (شرح قطر الندى وبلّ الصدى)

An offline-first Flutter reading and study app for Imam Ibn Hishām al-Anṣārī’s classical Arabic grammar primer **Sharḥ Qaṭr al-Nadā wa-Ball al-Ṣadā** (**Version 1.1**).

## Features

- **Complete 90-chapter Arabic text**: Vowelled *Matn* and *Sharḥ* organized across 10 traditional parts with 70 verified OCR corrections (`docs/ocr_audit_report.md`).
- **Full bilingual interface (AR / EN)**: Localized Arabic (RTL) and English (LTR) UI including all 10 part headings and all 90 chapter titles.
- **Complete English study translation (AI draft)**: 1-tap `EN` toggle in the reader with borderless **Parallel EN** and **Word-by-Word** interlinear glosses across all 90 chapters (391 paragraphs, 36,739 aligned tokens). Marked `ai_draft_unreviewed` until scholar verification.
- **Minimal monochrome reading experience**: Four high-contrast themes (Dark, Paper, Light, OLED), optical Arabic font scaling (Amiri, Scheherazade, IBM Plex Arabic, Noor Hira), *tashkīl* toggle, *Matn*-only filter, Focus/Zen mode, dimmer, reading focus ruler, and in-chapter Find (including word-by-word highlighting).
- **Offline word lookup & glossary**: Instant tap-to-lookup dictionary backed by Wiktionary Arabic→English data via Kaikki.org (`CC BY-SA 4.0`, 3,428 entries) and a 130-term curated *Naḥw* terminology glossary.
- **Notes v2 & Library**: Sub-paragraph highlights (even with *tashkīl* hidden), standalone chapter notes, tags, JSON/Markdown backup export & import, bookmarks, and reading progress/history.
- **Spaced-repetition Flashcards (SM-2)**: Review *Naḥw* glossary terms and your own saved notes with persistent SM-2 scheduling stored locally in `SharedPreferences`.

## Tech Stack

- **Flutter 3.50** / Dart (standalone `material_ui` & `cupertino_ui`)
- **State management**: `flutter_riverpod`
- **Local persistence**: `shared_preferences` (100% offline, no account or cloud backend)
- **Bundled assets**: `assets/data.json`, `assets/translations/en_pilot.json`, `assets/nahw_glossary.json`, `assets/lexicon_ar_en.json`

## Getting Started

```bash
git clone https://github.com/scnz313/QatrAlNadaNew.git
cd QatrAlNadaNew
flutter pub get
flutter test
flutter run
```

For optional Android production keystore signing, see [`docs/RELEASE_SIGNING.md`](docs/RELEASE_SIGNING.md).

## Attribution & License

- **App code**: MIT License.
- **Offline dictionary data**: Wiktionary Arabic→English entries via Kaikki.org (`CC BY-SA 4.0`).
- **English prose & word-by-word glosses**: AI-assisted study drafts (`ai_draft_unreviewed`); verify key rulings against a printed critical edition.

## Authors

- Original developer: **Usman Bhat**
- Redesign & feature updates: Contributors to `scnz313/QatrAlNadaNew`
