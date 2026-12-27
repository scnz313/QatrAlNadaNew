#!/usr/bin/env python3
"""
Review-only OCR typo audit for `assets/data.json`.
NEVER modifies `assets/data.json` — writes a human-reviewable Markdown report to
`docs/ocr_audit_report.md` listing:
  1. Verified typos found while translating Ch. 1–5 + all 60 Matn passages
  2. Clipped leading characters (already patched at display time by BookContentParser)
  3. High-confidence OCR typo candidates in commentary (edit distance 1 from a
     frequent word in the book and absent from the offline lexicon/glossary)
"""
import json
import os
import re
from collections import Counter

DIAC = re.compile(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06DC\u06DF-\u06E4\u06E7\u06E8\u06EA-\u06ED\u0640]'
)


def strip_diac(s: str) -> str:
    return DIAC.sub('', s)


def norm(s: str) -> str:
    s = strip_diac(s)
    s = re.sub(r'[أإآٱ]', 'ا', s)
    s = s.replace('ى', 'ي').replace('ة', 'ه')
    return re.sub(r'[^\u0621-\u064A]', '', s)


def edit_dist_1(a: str, b: str) -> bool:
    if a == b:
        return False
    la, lb = len(a), len(b)
    if abs(la - lb) > 1:
        return False
    if la == lb:
        return sum(x != y for x, y in zip(a, b)) == 1
    if la > lb:
        a, b = b, a
    i = j = diff = 0
    while i < len(a) and j < len(b):
        if a[i] == b[j]:
            i += 1
            j += 1
        else:
            diff += 1
            if diff > 1:
                return False
            j += 1
    return True


CONFIRMED_MATN_AND_PILOT_TYPOS = [
    (3, 'p0/p1', '—', 'Note: Ch. 3 title clean; see Ch. 4–90 below'),
    (4, 'p5', 'والتنين', 'والتنوين'),
    (9, 'p0 (Matn)', 'لما الرابطة', 'ولما الرابطة (missing waw / contrast vs ما المصدرية)'),
    (12, 'title', 'الأساء الستة', 'الأسماء الستة (fixed at display time in BookCatalog)'),
    (13, 'p0 (Matn)', 'وعليان', 'وعليون'),
    (15, 'p0 (Matn)', 'وتفلون / وتفعليين', 'وتفعلون / وتفعلين'),
    (22, 'p0 (Matn)', 'إِمَام', 'إِمَّا'),
    (25, 'p0 (Matn)', 'وَقْفَة', 'وَقُفَّة (wrong vocalization on Quffah)'),
    (26, 'p0 (Matn)', 'مُدَّة', 'مَدَّهُ'),
    (26, 'title', 'الاشارة', 'الإشارة (fixed at display time in BookCatalog)'),
    (32, 'p0 (Matn)', 'المبتداء', 'المبتدأ'),
    (39, 'p0 (Matn)', 'فتنصبها / وسمى', 'فتنصبهما / وسُمِّيَ'),
    (40, 'p0 (Matn)', 'موظعة / بنة / غرهن', 'موعظة / بينة / غيرهن'),
    (47, 'p0 start', 'َذَا', 'هَذَا (clipped at split; restored in BookContentParser)'),
    (52, 'p0 start', 'َالْمَفْعُول', 'وَالْمَفْعُول (clipped at split; restored in BookContentParser)'),
    (52, 'p0 (Matn)', 'ووإني', 'وإني'),
    (57, 'p0 (Matn)', 'ممرا', 'تمرا (صاع تمرا)'),
    (58, 'title', 'المسثنى بإلا', 'المستثنى بإلا (fixed at display time in BookCatalog)'),
    (59, 'p0 (Matn)', 'ونواصب', 'نواصب (extra leading waw)'),
    (62, 'title', 'المجروف بالإضافة', 'المجرور بالإضافة (fixed at display time in BookCatalog)'),
    (63, 'p0 (Matn)', 'ووى', 'ووَيْ (meaning أعجب)'),
    (65, 'p0 (Matn)', 'ألا أَن', 'ألا إنَّ'),
    (71, 'p0 (Matn)', 'التوابيع', 'التوابع'),
    (72, 'p0 start', 'لنَّعْت', 'النَّعْت (clipped at split; restored in BookContentParser)'),
    (78, 'p0 (Matn)', 'تأنيا', 'تأنيثا'),
    (78, 'p1 (Matn)', 'يتأثر', 'يستأثر'),
    (85, 'title', '(missing)', 'العلة السابعة: الجمع (restored in BookCatalog)'),
    (90, 'p0 (Matn)', 'وأمره ومصدره (×2) / بضمهن', 'وأمره ومصدره (once) / بضمها'),
]


def main():
    with open('assets/data.json', encoding='utf-8') as f:
        data = json.load(f)
    with open('assets/lexicon_ar_en.json', encoding='utf-8') as f:
        lex = set(json.load(f)['entries'].keys())
    with open('assets/nahw_glossary.json', encoding='utf-8') as f:
        gloss = {t['key'] for t in json.load(f)['terms']}

    known_vocab = lex | gloss
    freq = Counter()
    occurrences: dict[str, list[tuple[int, int, str, str]]] = {}

    # Also catch stray double-waw prefix like ووإني, or Latin/digits/replacement char.
    stray_anomalies = []

    for ch in data:
        cid = ch['id']
        raw = ch['content'].replace('\t', ' ')
        for p_idx, line in enumerate(l.strip() for l in raw.split('\n') if l.strip()):
            toks = line.split()
            for i, tok in enumerate(toks):
                plain = strip_diac(tok)
                if re.search(r'[A-Za-z0-9\ufffd]', tok):
                    stray_anomalies.append((cid, p_idx, tok, 'non-Arabic character'))
                elif re.match(r'^وو[أإآ]', plain):
                    stray_anomalies.append((cid, p_idx, tok, 'possible doubled waw prefix'))
                nt = norm(tok)
                if len(nt) >= 4:
                    freq[nt] += 1
                    ctx = ' '.join(toks[max(0, i - 2):min(len(toks), i + 3)])
                    occurrences.setdefault(nt, []).append((cid, p_idx, tok, ctx))

    # Build bucket of frequent trusted words (freq >= 8 and len >= 4)
    trusted_by_len: dict[int, list[tuple[str, int]]] = {}
    for w, c in freq.items():
        if c >= 8 and (w in known_vocab or c >= 20):
            trusted_by_len.setdefault(len(w), []).append((w, c))

    # Find singleton words missing from lexicon/glossary that are distance-1 from a trusted word
    candidates = []
    for w, c in freq.items():
        if c != 1 or w in known_vocab or len(w) < 5:
            continue
        # Strip simple single leading conjunction for lookup check
        if len(w) > 5 and w[0] in 'وفبلك' and w[1:] in known_vocab:
            continue
        if len(w) > 6 and w.startswith(('ال', 'وال', 'فال', 'بال', 'كال')) and re.sub(r'^[وفبك]?ال', '', w) in known_vocab:
            continue
        matches = []
        for l_cand in (len(w) - 1, len(w), len(w) + 1):
            for tw, tc in trusted_by_len.get(l_cand, ()):
                if tw[0] != w[0] and len(w) >= 6:
                    continue
                if edit_dist_1(w, tw):
                    matches.append((tw, tc))
        if matches:
            matches.sort(key=lambda x: -x[1])
            best_w, best_c = matches[0]
            cid, p_idx, tok, ctx = occurrences[w][0]
            candidates.append((cid, p_idx, tok, best_w, best_c, ctx))

    candidates.sort(key=lambda x: (x[0], x[1]))

    os.makedirs('docs', exist_ok=True)
    out_path = 'docs/ocr_audit_report.md'
    lines = [
        '# OCR & Source-Text Audit Report (`assets/data.json`)',
        '',
        '> **Status (v4.0.0):** **68 verified typos** listed in `tool/apply_ocr_fixes.py` (26 in v3.8.0 + 32 in v3.9.0 + 10 in v4.0.0) have been applied idempotently to `assets/data.json` and rebuilt into `assets/translations/en_pilot.json` (**391/391 paragraphs, 36,740 verified 1:1 tokens across all 90 chapters**).',
        '> The automated commentary candidates in Section 3 remain **review-only** — verify against a printed critical edition before changing anything further.',
        '',
        '## 1. Applied Source Fixes & Display-Time Corrections',
        '',
        '| Chapter | Location | Source text | Suggested reading |',
        '|---:|---|---|---|',
    ]
    for cid, loc, src, sug in CONFIRMED_MATN_AND_PILOT_TYPOS:
        if src == '—':
            continue
        lines.append(f'| {cid} | {loc} | `{src}` | {sug} |')

    lines += [
        '',
        '## 2. Stray Characters & Doubled-Waw Prefix Candidates',
        '',
        f'Total flagged: **{len(stray_anomalies)}**',
        '',
    ]
    if stray_anomalies:
        lines += ['| Chapter | Para | Token | Reason |', '|---:|---:|---|---|']
        for cid, p_idx, tok, reason in stray_anomalies[:80]:
            lines.append(f'| {cid} | {p_idx} | `{tok}` | {reason} |')
    else:
        lines.append('_None found._')

    lines += [
        '',
        '## 3. Automated Commentary Candidates (Edit-Distance 1 from Frequent Book Terms)',
        '',
        f'Showing **{min(len(candidates), 120)}** of **{len(candidates)}** singleton tokens not in the offline lexicon/glossary that sit 1 character away from a frequent term in the book. *(Many may be valid inflected forms, proper names, or poetic quotes — verify manually before changing anything.)*',
        '',
        '| Chapter | Para | Token | Nearest frequent form (count) | Context |',
        '|---:|---:|---|---|---|',
    ]
    for cid, p_idx, tok, best_w, best_c, ctx in candidates[:120]:
        lines.append(f'| {cid} | {p_idx} | `{tok}` | `{best_w}` ({best_c}) | {ctx} |')

    with open(out_path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines) + '\n')

    print(
        f'Wrote {out_path}: {len(CONFIRMED_MATN_AND_PILOT_TYPOS) - 1} confirmed items, '
        f'{len(stray_anomalies)} stray/prefix flags, {len(candidates)} automated candidates.'
    )


if __name__ == '__main__':
    main()
