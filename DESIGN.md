---
version: "1.0"
name: Qatr al-Nada Design System
description: >
  A calm, monochrome, content-first design system for the Flutter mobile app
  "Sharh Qatr al-Nada wa-Ball al-Sada" (شرح قطر الندى وبلّ الصدى) by Imam
  Ibn Hisham al-Ansari. Grounded in warm dark reading surfaces, warm ivory
  paper, crisp hairline dividers, optically normalized Arabic typography, and
  strict RTL/LTR discipline — inspired by structural principles from
  VoltAgent/awesome-design-md (anthropic, suno, linear.app, and threads),
  re-authored specifically for classical Arabic book reading on mobile.

source_principles:
  - "https://github.com/VoltAgent/awesome-design-md (MIT)"
  - "Anthropic — warm ivory paper, monochrome controls, hairline rules over boxed cards"
  - "Suno — warm dark reading room, soft ivory primary pills on near-black"
  - "Linear — crisp OLED/near-black surface ladder and sharp neutral hairlines"
  - "Threads — monochrome content-first shell and single calm reading column"

colors:
  dark:
    canvas: "#101012"
    surface: "#17171A"
    surface-elevated: "#1F1F23"
    surface-pressed: "#29292F"
    matn-surface: "#151518"
    border: "#2A2A30"
    divider: "#222227"
    ink: "#F7F4EF"
    reading-ink: "#DFDDD6"
    reading-ink-matn: "#F0EDE6"
    ink-muted: "#9B9891"
    ink-subtle: "#696761"
    primary: "#F7F4EF"
    on-primary: "#101012"
    primary-soft: "#1AF7F4EF"
  paper:
    canvas: "#FAF9F5"
    surface: "#F5F4ED"
    surface-elevated: "#FFFEFA"
    surface-pressed: "#EAE8DF"
    matn-surface: "#F3F1E9"
    border: "#DEDCD1"
    divider: "#E6E4DA"
    ink: "#141413"
    reading-ink: "#242320"
    reading-ink-matn: "#141413"
    ink-muted: "#5E5D59"
    ink-subtle: "#87867F"
    primary: "#141413"
    on-primary: "#FAF9F5"
    primary-soft: "#12141413"
  light:
    canvas: "#FFFFFF"
    surface: "#F5F5F5"
    surface-elevated: "#FFFFFF"
    surface-pressed: "#EBEBEB"
    matn-surface: "#F6F6F6"
    border: "#DFDFDF"
    divider: "#EAEAEA"
    ink: "#111111"
    reading-ink: "#1D1D1D"
    reading-ink-matn: "#090909"
    ink-muted: "#5E5E5E"
    ink-subtle: "#8E8E8E"
    primary: "#111111"
    on-primary: "#FFFFFF"
    primary-soft: "#12111111"
  oled:
    canvas: "#000000"
    surface: "#0F1011"
    surface-elevated: "#18191B"
    surface-pressed: "#23252A"
    matn-surface: "#0D0E10"
    border: "#23252A"
    divider: "#1A1C20"
    ink: "#F4F2ED"
    reading-ink: "#D9D7D0"
    reading-ink-matn: "#EEECE6"
    ink-muted: "#969590"
    ink-subtle: "#62615D"
    primary: "#F4F2ED"
    on-primary: "#000000"
    primary-soft: "#1CF4F2ED"
  semantic-annotation-tokens:
    amber: "#E07A3D"
    blue: "#4F8FF7"
    green: "#22C55E"
    purple: "#A78BFA"
    red: "#F87171"

typography:
  ui-font: "IBMPlexSansArabic"
  reading-default: "Amiri"
  reading-options:
    - "Amiri (opticalScale 1.00, recommendedLineHeight 1.95)"
    - "ScheherazadeNew (opticalScale 1.12, recommendedLineHeight 2.00)"
    - "IBMPlexSansArabic (opticalScale 0.90, recommendedLineHeight 1.80)"
    - "Noor (opticalScale 1.02, recommendedLineHeight 1.95)"
  scale:
    chapter-title: "24–36px, Amiri Bold, height 1.35, letterSpacing 0"
    reading-body: "15–34px (user adjustable), height 1.80–2.00+, letterSpacing 0"
    parallel-en: "14.2px, IBMPlexSansArabic Regular, height 1.62, LTR"
    wbw-gloss: "11px, IBMPlexSansArabic Regular, height 1.25, LTR"
    page-header: "15px, IBMPlexSansArabic SemiBold"
    body-ui: "13.5–15px, IBMPlexSansArabic Regular, height 1.55"
    section-label: "12.5px, IBMPlexSansArabic Medium, inkMuted"
    micro-cue: "11px, IBMPlexSansArabic Medium, inkSubtle (sentence case)"
---

# Qatr al-Nada Design System (`DESIGN.md`)

> Single source of truth for **every** UI change in `QatrAlNadaNew` (`lib/core/design/app_colors.dart`, `app_theme.dart`, `app_typography.dart`, `app_spacing.dart`, and all screens).

## Overview

This app presents a 14th-century Arabic grammar primer and commentary — **«شرح قطر الندى وبلّ الصدى»** (*Sharḥ Qaṭr al-Nadā wa-Ball al-Ṣadā*). The interface must disappear behind the text.

- **Mood**: Quiet, scholarly, timeless, zero visual noise.
- **Hierarchy**: Typography, spacing, and subtle tonal steps carry the structure — never bright colored bars, gradients, shadows, or nested boxes.
- **Dual-mode chrome**: UI chrome follows the user's chosen language (`ar` RTL or `en` LTR). Ibn Hishām's canonical Arabic prose and page flipping **always** stay strictly RTL.

## Colors

All colors flow through `AgyPalette` (`Theme.of(context).extension<AgyPalette>()`) in [`lib/core/design/app_colors.dart`](lib/core/design/app_colors.dart).

- **Four themes** (`dark`, `paper`, `light`, `oled`):
  - **Dark** (default) — warm near-black reading room (`#101012`) with soft ivory primary controls (`#F7F4EF`), avoiding cold blue glare.
  - **Paper** — warm ivory folio (`#FAF9F5`) with deep charcoal controls (`#141413`) and subtle stone hairlines (`#DEDCD1`).
  - **Light** — crisp neutral monochrome (`#FFFFFF` / `#111111`).
  - **OLED** — pure `#000000` canvas with layered dark-slate panels (`#0F1011` → `#18191B` → `#23252A`) and warm off-white anti-halation reading ink (`#D9D7D0`).
- **Monochrome chrome**: Primary buttons, active pills (`EN`), selected tabs, switches, sliders, checkmarks, and progress hairlines use `p.accent` / `p.ink` (monochrome ivory or charcoal) — **never** saturated brand blues on reading chrome.
- **Reserved color**: Chromatic hues (`amber`, `blue`, `green`, `purple`, `red`) are strictly reserved for **user-created highlights, annotation dots, tag cues, and search match indicators** (`searchMatchBg` uses a warm translucent amber wash).
- **Anti-halation text**: Long Arabic prose uses `p.readingInk` (slightly softer than `p.ink`) on dark/OLED canvases to eliminate eye strain during extended sessions.

## Typography

- **UI sans**: `IBMPlexSansArabic` for all chrome, labels, English prose, sheets, and controls.
- **Classical Arabic**: `Amiri` default, with optically scaled alternatives (`ScheherazadeNew`, `IBMPlexSansArabic`, `Noor`) via `AppTypography.effectiveFontSize`.
- **Arabic script protection**:
  - **Always** `letterSpacing: 0` on Arabic text (positive or negative tracking breaks cursive letter joining).
  - **Always** generous line heights (`1.80`–`2.20`) so *tashkīl* marks never collide vertically.
  - Use **sentence case** for labels (`Matn`, `Sharh`, `Question`, `Answer`, `Note`) rather than ALL-CAPS.
- **Dynamic numerals**: Always apply `FontFeature.tabularFigures()` to counters, percentages, chapter numbers, and badges.
- **Bidi isolation**: When embedding short Arabic phrases inside English prose (e.g., glossary definitions), isolate Arabic runs with Unicode `RLI`/`PDI` (`\u2067…\u2069`) so punctuation never flips across line breaks.

## Layout

- **4pt spatial scale** (`AppSpacing`): `4, 8, 12, 16, 20, 24, 32, 40`.
- **Content measures**:
  - Reader column: `maxWidth: 720` (`AppSpacing.maxReaderContentWidth`).
  - Shell screens (Home, Search, Library, Settings): `maxWidth: 840` (`AppSpacing.maxShellContentWidth`).
- **Scrolling**: Never wrap vertical scrollable lists in `SafeArea`; let content scroll beneath system bars with `MediaQuery.viewPaddingOf(context).bottom` padding and a `Scrollbar` attached to the shared `ScrollController`.
- **Reader structure**: Open-canvas flow with no stacked card clutter. On-page `EN` pill toggles translation directly in the header; borderless `InlineTranslationBar` switches `Parallel` / `Word by word` / `Hide` only when English is enabled.

## Elevation & Depth

- **Flat tonal hierarchy over drop shadows**: Separate surfaces using `canvas → surface → surfaceElevated → surfacePressed` and hairline `0.6–0.9px` borders (`p.divider` / `p.border`).
- **No heavy shadows**: Shadows are reserved solely for floating overlays (the Reader bottom pill, popup menus) at low opacity (`0.06` light / `0.38–0.45` dark).

## Shapes

- Controls, header buttons, search bars, segmented toggles, and floating pills: **full stadium / pill** (`999`).
- Tonal cards, Matn wash, and grouped settings containers: **`12–14px`** (`radiusSm` / `radiusMd`).
- Dialogs: **`20px`** (`radiusLg`).
- Bottom sheets: **`24–28px`** top corners (`radiusXl`), always with a pinned drag handle + header + hairline divider over a clipped scroll body.

## Components

- **`MatnCard`**: Borderless `p.matnSurface` tonal band (`12px` radius, `16px` padding), quiet sentence-case `Matn` label aligned with `t.lang.textDirection` (`labelDirection`). **Zero vertical sidebars, zero outer border.**
- **`Sharh` discourse segments**:
  - `question` / `answer`: `12px` RTL indentation + muted sentence-case cue label (`p.inkSubtle`).
  - `verse` / `citation`: balanced `14px` horizontal inset.
  - `note`: borderless soft tonal wash (`p.surface.withValues(alpha: 0.72)`).
- **`ParallelEnglishBlock`**: Borderless LTR prose directly on the same surface as the Arabic block beneath a short hairline rule (`28–36px`, `0.75px`, `p.divider`). Strips raw `[Matn:]` / `[Note: ...]` markers into clean inline cues/footnotes.
- **`WordByWordInterlinearView`**: Borderless RTL `Wrap` (`spacing: 14`, `runSpacing: 18`) with Arabic above humanized English glosses (`formatWordGloss`), subtle `16×1px` monochrome underline beneath *Naḥw* glossary terms, zero boxed word pills, automatic smooth translation on short passages (≤ 45 words), collapsible link on longer passages.
- **`RelatedSectionsCard`**: Open-canvas footer with `0.6–0.75px` hairline dividers and monochrome icons (`Chapter completed`, `Next`, `Previous`).
- **`AgyCircleButton` / `AgyActionCapsule` / `AgyGroupedCard` / `AgySegmentedToggle`**: Reusable monochrome primitives from [`lib/core/widgets/agy_primitives.dart`](lib/core/widgets/agy_primitives.dart).
- **Switches & Sliders**: Selected `Switch` thumb **must** use `p.onAccent` (never hardcoded `Colors.white`) so monochrome ivory tracks remain crisp in dark/OLED themes.

## Do's and Don'ts

### Do
- Keep UI chrome monochrome (`p.ink`, `p.inkMuted`, `p.inkSubtle`, `p.accent`) across all four themes.
- Group settings/navigation rows with `p.surface` fills and hairline `p.divider` rules.
- Preserve `TextDirection.rtl` on all Arabic prose, headings, and page flipping — even when UI language is English.
- Keep reading controls (`EN`, `Parallel`, `Word by word`, `TT`, `Find`) effortless to reach without opening deep menus.
- Honor `HitTestBehavior.opaque` or `InkWell` on interactive gestures so padding around icons/text stays tappable.
- Label AI-assisted translations honestly as unreviewed drafts.

### Don't
- **Don't** add vertical blue/orange/green accent bars to `Matn`, `Sharh`, or English translation blocks.
- **Don't** nest bordered cards inside other bordered cards (e.g., no box inside `MatnCard`).
- **Don't** wrap individual words in bordered pills or bright colored boxes in Word-by-Word mode.
- **Don't** apply non-zero `letterSpacing` or `.toUpperCase()` to Arabic text.
- **Don't** introduce decorative gradients, stars, geometric rosettes, or unnecessary chrome clutter.
- **Don't** hardcode `Colors.white` for active `Switch` thumbs or buttons; always pair `p.accent` with `p.onAccent`.
- **Don't** modify Ibn Hishām's original Arabic wording in `assets/data.json`.

## Agent Guide

Before editing any widget or screen in `QatrAlNadaNew`:
1. Read this `DESIGN.md` and reuse `AgyPalette` tokens (`context.palette`) and `agy_primitives.dart`.
2. Verify both **Dark/OLED** and **Paper/Light** contrast — especially inverted controls (`p.accent` / `p.onAccent`).
3. Verify both **Arabic (RTL)** and **English (LTR)** UI directions on `390×844` mobile width with zero overflow.
4. Run `dart format`, `flutter analyze --no-fatal-infos lib test`, and `flutter test` after every UI change.
