#!/usr/bin/env python3
"""
Applies verified, unambiguous Shamela OCR typo corrections to `assets/data.json`.
Every unapplied replacement asserts `count == 1` inside the exact target chapter
and paragraph so no unrelated text is ever touched, and paragraph indices remain
100% stable. Already-applied fixes are skipped so the script is idempotent.
"""
import json

# Batch 1 — applied in v3.8.0 (26 fixes)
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

# Batch 2 — applied in v3.9.0 (32 fixes: Ch. 89 flag + Ch. 6–15 & top candidates)
FIXES_V390: list[tuple[int, int, str, str]] = [
    (6, 0, 'ونهبت', 'ونبهت'),
    (6, 1, 'على ذل أَبُو', 'على ذَلِكَ أَبُو'),
    (7, 1, 'طرْقَة', 'طَرِيقَة'),
    (
        7,
        1,
        'قل هَلُمَّ شهداؤكم أَي أحضروا شهداؤكم',
        'قل هَلُمَّ شُهَدَاءَكُمْ أَي أحضروا شُهَدَاءَكُمْ',
    ),
    (8, 1, 'فشروط بِأَن', 'فمشروط بِأَن'),
    (8, 1, 'ووالوالدات', 'والوالدات'),
    (8, 1, 'ووزنه يعفرن', 'ووزنه يفعون'),
    (8, 1, 'يصصدوننك', 'يصدوننك'),
    (9, 1, 'ووالأصل', 'والأصل'),
    (9, 1, 'خلوه الْفِعْل', 'خلو الْفِعْل'),
    (9, 1, 'مَا النافة', 'مَا النافية'),
    (10, 1, 'لِأَنَّهُ لَيْسَ لَيْسَ بِلَفْظ', 'لِأَنَّهُ لَيْسَ بِلَفْظ'),
    (12, 1, 'وبالياء جرا وبالياء جرا ونصبا', 'وبالياء جرا ونصبا'),
    (13, 1, 'كلتيهما حرا ونصبا', 'كلتيهما جرا ونصبا'),
    (13, 2, 'وصحراء وصحراوت', 'وصحراء وصحراوات'),
    (13, 2, 'أَلا ترى أَن الزول', 'أَلا ترى أَن الأول'),
    (13, 2, 'وَالْفَتْح مَا قبلهمَا', 'وانفتح مَا قبلهمَا'),
    (14, 0, 'حملُوا جرة على نَصبه', 'حملُوا جره على نَصبه'),
    (14, 0, 'عُثْمَان ذكرة', 'عُثْمَان نكرة'),
    (14, 0, 'أحد السبين', 'أحد السببين'),
    (18, 10, 'وَجَوَاز الوجهن', 'وَجَوَاز الوجهين'),
    (18, 18, 'السلبيتين', 'الطلبيتين'),
    (18, 18, 'وَمَتى ومها', 'وَمَتى ومهما'),
    (18, 18, 'من يعْمل سواءا', 'من يعْمل سوءا'),
    (24, 1, 'محفوض الْموضع', 'مخفوض الْموضع'),
    (24, 1, 'ذكرت أَن الضمر', 'ذكرت أَن الضمير'),
    (25, 1, 'فالأؤل', 'فالأول'),
    (27, 2, 'السَّمَاء عرسة', 'السَّمَاء عرشه'),
    (33, 15, 'وَكَانَ يجواز زيادتها', 'وَكَانَ بِجَوَاز زيادتها'),
    (37, 5, 'أَي الأمد والشأن', 'أَي الأمر والشأن'),
    (89, 1, 'ووإن شَجَرَة', 'وإن شَجَرَة'),
    (89, 1, 'فَقل بعض من سَمعه', 'فَقَال بعض من سَمعه'),
]


def main() -> None:
    with open('assets/data.json', encoding='utf-8') as f:
        data = json.load(f)

    applied = 0
    already = 0
    for ch_id, p_idx, old, new in [*FIXES, *FIXES_V390]:
        content = data[ch_id - 1]['content']
        lines = content.split('\n')
        non_empty_positions = [i for i, l in enumerate(lines) if l.strip()]
        line_idx = non_empty_positions[p_idx]
        target_line = lines[line_idx]
        count = target_line.count(old)
        if old in new and new in target_line:
            already += 1
            continue
        if count == 0 and new in target_line:
            already += 1
            continue
        if count != 1:
            raise RuntimeError(
                f'Expected count=1 for Ch{ch_id} p{p_idx} {old!r}, got {count}'
            )
        lines[line_idx] = target_line.replace(old, new, 1)
        data[ch_id - 1]['content'] = '\n'.join(lines)
        applied += 1

    with open('assets/data.json', 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

    print(
        f'Applied {applied} new OCR fixes ({already} already applied) to assets/data.json'
    )


if __name__ == '__main__':
    main()
