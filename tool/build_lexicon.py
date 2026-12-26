#!/usr/bin/env python3
"""
Builds a compact offline Arabic->English dictionary (`assets/lexicon_ar_en.json`)
filtered strictly to words & stripped stems occurring in `assets/data.json`
(Sharh Qatr al-Nada, 90 chapters).

Source: Wiktionary Arabic->English structured dump via Kaikki.org (CC BY-SA 4.0)
https://kaikki.org/dictionary/Arabic/kaikki.org-dictionary-Arabic.jsonl.gz

Usage:
  python3 tool/build_lexicon.py /path/to/kaikki.org-dictionary-Arabic.jsonl.gz
"""
import gzip
import json
import os
import re
import sys
from collections import defaultdict

DIACRITICS = re.compile(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06DC\u06DF-\u06E4\u06E7\u06E8\u06EA-\u06ED\u0640]'
)
SKIP_TAGS = {
    'slang', 'vulgar', 'offensive', 'colloquial', 'derogatory', 'informal',
    'egyptian-arabic', 'levantine-arabic', 'gulf-arabic', 'moroccan-arabic',
    'iraqi-arabic', 'hejaz-arabic', 'tunisian-arabic', 'algerian-arabic',
    'south-levantine-arabic', 'north-levantine-arabic', 'libyan-arabic',
    'sudanese-arabic', 'yemeni-arabic', 'najdi-arabic', 'chadian-arabic',
}
POS_PRIORITY = {
    'particle': 0, 'prep': 1, 'conj': 2, 'pron': 3, 'adv': 4,
    'noun': 5, 'verb': 6, 'adj': 7, 'num': 8, 'name': 9, 'intj': 10,
}


def norm(s: str) -> str:
    s = DIACRITICS.sub('', s)
    s = re.sub(r'[أإآٱ]', 'ا', s)
    s = s.replace('ى', 'ي').replace('ة', 'ه')
    s = s.replace('ؤ', 'و').replace('ئ', 'ي')
    return s.strip()


def stem_candidates(word: str) -> list[str]:
    """Generate ordered Arabic proclitic/enclitic/tanwin-alif candidates."""
    seen = set()
    out = []

    def add(x: str):
        if x and x not in seen:
            seen.add(x)
            out.append(x)

    add(word)
    if word.endswith('ا') and len(word) >= 3:
        add(word[:-1])

    prefixes = ('وال', 'فال', 'بال', 'كال', 'لل', 'ال', 'و', 'ف', 'ب', 'ل', 'ك')
    pref_bases = [word]
    for p in prefixes:
        if word.startswith(p) and len(word) - len(p) >= 2:
            b = word[len(p):]
            add(b)
            pref_bases.append(b)
            if b.endswith('ا') and len(b) >= 3:
                add(b[:-1])
    # Double prefix e.g. وب + ال
    for base in list(pref_bases):
        for p in ('ال', 'و', 'ف', 'ب', 'ل'):
            if base.startswith(p) and len(base) - len(p) >= 3:
                b2 = base[len(p):]
                add(b2)
                pref_bases.append(b2)

    suffixes = (
        'هما', 'كما', 'هم', 'هن', 'كم', 'كن', 'نا', 'ها',
        'ني', 'ات', 'ون', 'ين', 'ان', 'تان', 'تين', 'ه', 'ك', 'ي', 'ا',
    )
    for base in pref_bases:
        for s in suffixes:
            if base.endswith(s) and len(base) - len(s) >= 2:
                stem = base[:-len(s)]
                add(stem)
                if stem.endswith('ت'):
                    add(stem[:-1] + 'ه')
    # Single-char preposition + pronoun e.g. به / له / فيه -> covered by min length 2 on suffixes
    return out


def clean_gloss(text: str) -> str:
    t = re.sub(r'\s+', ' ', text).strip()
    t = re.sub(r'\s*\([^)]{35,}\)', '', t).strip()
    if len(t) > 95:
        t = t[:92].rsplit(' ', 1)[0] + '…'
    return t


def extract_root(entry: dict) -> str | None:
    for tpl in entry.get('etymology_templates') or []:
        if tpl.get('name') == 'ar-root':
            args = tpl.get('args') or {}
            letters = [
                args[k] for k in ('1', '2', '3', '4')
                if args.get(k) and re.match(r'^[\u0621-\u064A]+$', args[k])
            ]
            if len(letters) >= 3:
                return '-'.join(letters)
    return None


def main():
    if len(sys.argv) < 2:
        print('Usage: python3 tool/build_lexicon.py <kaikki_ar.jsonl.gz>')
        sys.exit(1)

    kaikki_path = sys.argv[1]
    with open('assets/data.json', encoding='utf-8') as f:
        book = json.load(f)

    book_words = []
    target_keys = set()
    for ch in book:
        for w in re.findall(r'[\u0621-\u064A\u0671\u064B-\u065F\u0670]+', ch['content']):
            nw = norm(w)
            if len(nw) >= 2:
                book_words.append(nw)
                target_keys.update(stem_candidates(nw))

    print(f'Book tokens: {len(book_words):,}, unique target/stem keys: {len(target_keys):,}')

    entries_by_key = defaultdict(list)
    seen_sig = set()
    scanned = 0

    with gzip.open(kaikki_path, 'rt', encoding='utf-8') as f:
        for line in f:
            scanned += 1
            d = json.loads(line)
            if d.get('lang_code') != 'ar':
                continue
            word_raw = d.get('word') or ''
            nw = norm(word_raw)
            if nw not in target_keys:
                continue

            pos = d.get('pos') or 'noun'
            if pos in ('character', 'symbol', 'punct', 'root', 'phrase', 'proverb'):
                continue

            senses = d.get('senses') or []
            glosses = []
            is_form_only = False
            for s in senses:
                tags = set(s.get('tags') or [])
                if tags & SKIP_TAGS:
                    continue
                for g in s.get('glosses') or []:
                    if g.startswith(('alternative form of', 'obsolete form of', 'misspelling of')):
                        continue
                    cg = clean_gloss(g)
                    if cg and cg not in glosses:
                        glosses.append(cg)
                    if len(glosses) >= 3:
                        break
                if len(glosses) >= 3:
                    break

            if not glosses:
                continue

            # Identify if all returned glosses are pure form-of pointers
            if all(
                any(kw in g.lower() for kw in ('inflection of', 'singular of', 'plural of', 'past of', 'non-past of', 'active of', 'passive of', 'participle of'))
                for g in glosses
            ):
                is_form_only = True

            vocalized = word_raw
            for fm in d.get('forms') or []:
                fv = fm.get('form') or ''
                if 'canonical' in set(fm.get('tags') or []) and re.search(r'[\u0621-\u064A]', fv):
                    vocalized = fv
                    break

            root = extract_root(d)
            sig = (nw, pos, glosses[0])
            if sig in seen_sig:
                continue
            seen_sig.add(sig)

            rec = {
                'w': vocalized,
                'p': pos,
                'g': glosses,
                '_prio': POS_PRIORITY.get(pos, 15),
                '_is_form': 1 if is_form_only else 0,
            }
            if root:
                rec['r'] = root
            entries_by_key[nw].append(rec)

    print(f'Scanned Kaikki lines: {scanned:,}, matched unique keys: {len(entries_by_key):,}')

    final = {}
    # Seed essential single/attached high-frequency classical forms
    essentials = {
        'به': [{'w': 'بِهِ', 'p': 'prep', 'g': ['by it / with him / in it']}],
        'بها': [{'w': 'بِهَا', 'p': 'prep', 'g': ['by it / with her / by them']}],
        'له': [{'w': 'لَهُ', 'p': 'prep', 'g': ['for him / to it / it has']}],
        'لها': [{'w': 'لَهَا', 'p': 'prep', 'g': ['for her / to it']}],
        'فيه': [{'w': 'فِيهِ', 'p': 'prep', 'g': ['in it / in him / regarding it']}],
        'فيها': [{'w': 'فِيهَا', 'p': 'prep', 'g': ['in it / in her / in them']}],
        'منه': [{'w': 'مِنْهُ', 'p': 'prep', 'g': ['from it / from him / of it']}],
        'منها': [{'w': 'مِنْهَا', 'p': 'prep', 'g': ['from it / of them']}],
        'عنه': [{'w': 'عَنْهُ', 'p': 'prep', 'g': ['about it / from him']}],
        'عنها': [{'w': 'عَنْهَا', 'p': 'prep', 'g': ['about it / from her']}],
        'عليه': [{'w': 'عَلَيْهِ', 'p': 'prep', 'g': ['upon him / upon it']}],
        'عليها': [{'w': 'عَلَيْهَا', 'p': 'prep', 'g': ['upon it / upon her']}],
        'اليه': [{'w': 'إِلَيْهِ', 'p': 'prep', 'g': ['to it / to him']}],
        'اليها': [{'w': 'إِلَيْهَا', 'p': 'prep', 'g': ['to it / to her']}],
        'زيد': [{'w': 'زَيْدٌ', 'p': 'name', 'g': ['Zayd (standard Arabic grammar example name)']}],
        'عمرو': [{'w': 'عَمْرٌو', 'p': 'name', 'g': ['ʿAmr (standard Arabic grammar example name)']}],
        'عمرا': [{'w': 'عَمْرًا', 'p': 'name', 'g': ['ʿAmr (accusative; standard example name)']}],
        'هند': [{'w': 'هِنْدٌ', 'p': 'name', 'g': ['Hind (standard feminine example name)']}],
    }
    for k, v in essentials.items():
        final[k] = v

    for k, recs in entries_by_key.items():
        if k in final:
            continue
        recs.sort(key=lambda r: (r['_is_form'], r['_prio'], len(r['g'][0])))
        compact = []
        seen_w_p = set()
        for r in recs:
            wp = (r['p'], r['g'][0].lower())
            if wp in seen_w_p:
                continue
            seen_w_p.add(wp)
            out = {'w': r['w'], 'p': r['p'], 'g': r['g']}
            if 'r' in r:
                out['r'] = r['r']
            compact.append(out)
            if len(compact) >= 3:
                break
        if compact:
            final[k] = compact

    direct_hits = sum(1 for w in book_words if w in final)
    stem_hits = sum(
        1 for w in book_words
        if any(c in final for c in stem_candidates(w))
    )
    print(f'Direct token coverage: {direct_hits:,}/{len(book_words):,} ({direct_hits/len(book_words)*100:.1f}%)')
    print(f'With stem stripping:   {stem_hits:,}/{len(book_words):,} ({stem_hits/len(book_words)*100:.1f}%)')

    payload = {
        'meta': {
            'source': 'Wiktionary Arabic-English via Kaikki.org',
            'license': 'CC BY-SA 4.0',
            'url': 'https://kaikki.org/dictionary/Arabic/',
            'entries': len(final),
        },
        'entries': final,
    }
    out_path = 'assets/lexicon_ar_en.json'
    with open(out_path, 'w', encoding='utf-8') as f:
        json.dump(payload, f, ensure_ascii=False, separators=(',', ':'))

    size_kb = os.path.getsize(out_path) / 1024
    print(f'Wrote {out_path} ({size_kb:.1f} KiB, {len(final):,} keys)')


if __name__ == '__main__':
    main()
