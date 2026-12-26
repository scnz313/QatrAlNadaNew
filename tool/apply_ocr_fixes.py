#!/usr/bin/env python3
"""
Applies 26 verified, unambiguous Shamela OCR typo corrections to `assets/data.json`.
Every replacement asserts `count == 1` inside the exact target chapter and paragraph
so no unrelated text is ever touched, and paragraph indices remain 100% stable.
"""
import json

FIXES: list[tuple[int, int, str, str]] = [
    (1, 0, 'فضاله', 'إفضاله'),
    (4, 5, 'والتنين', 'والتنوين'),
    (9, 0, 'لما الرابطة', 'ولما الرابطة'),
    (13, 0, 'وعليان', 'وعليون'),
    (15, 0, 'وتفلون', 'وتفعلون'),
    (15, 0, 'وتفعليين', 'وتفعلين'),
    (22, 0, 'إِمَام', 'إِمَّا'),
    (25, 0, 'وَقْفَة', 'وَقُفَّة'),
    (26, 0, 'مُدَّة', 'مَدَّهُ'),
    (32, 0, 'المبتداء', 'المبتدأ'),
    (39, 0, 'فتنصبها', 'فتنصبهما'),
    (39, 0, 'وسمى', 'وسُمِّيَ'),
    (40, 0, 'موظعة', 'موعظة'),
    (40, 0, 'بنة', 'بينة'),
    (40, 0, 'غرهن', 'غيرهن'),
    (52, 0, 'ووإني', 'وإني'),
    (57, 0, 'ممرا', 'تمرا'),
    (59, 0, 'ونواصب', 'نواصب'),
    (63, 0, 'ووى', 'ووَيْ'),
    (65, 0, 'أَلا أَن', 'أَلا إِنَّ'),
    (71, 0, 'التوابيع', 'التوابع'),
    (78, 0, 'تأنيا', 'تأنيثا'),
    (78, 1, 'يتأثر', 'يستأثر'),
    (89, 1, 'وبعم', 'وبعضهم'),
    (90, 0, 'وَأمره ومصدره وَأمره ومصدره', 'وَأمره ومصدره'),
    (90, 0, 'بضمهن', 'بضمها'),
]


def main() -> None:
    with open('assets/data.json', encoding='utf-8') as f:
        data = json.load(f)

    applied = 0
    for ch_id, p_idx, old, new in FIXES:
        content = data[ch_id - 1]['content']
        lines = content.split('\n')
        non_empty_positions = [i for i, l in enumerate(lines) if l.strip()]
        line_idx = non_empty_positions[p_idx]
        target_line = lines[line_idx]
        count = target_line.count(old)
        if count != 1:
            raise RuntimeError(
                f'Expected count=1 for Ch{ch_id} p{p_idx} {old!r}, got {count}'
            )
        lines[line_idx] = target_line.replace(old, new, 1)
        data[ch_id - 1]['content'] = '\n'.join(lines)
        applied += 1

    with open('assets/data.json', 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

    print(f'Applied {applied} verified OCR fixes to assets/data.json')


if __name__ == '__main__':
    main()
