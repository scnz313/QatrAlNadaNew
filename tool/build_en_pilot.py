#!/usr/bin/env python3
"""
Builds `assets/translations/en_pilot.json` — the AI-assisted, clearly labeled
pilot English translation + 1:1 word-by-word interlinear gloss pack for
Chapters 1–5 (15 paragraphs, 1,540 Arabic words) of Sharh Qatr al-Nada.

Every `wbw` array is asserted verbatim against `assets/data.json` tokens so
there is zero misalignment with Ibn Hisham's canonical Arabic text.
"""
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from matn_en_data import REMAINING_MATN_ENTRIES
from sharh_en_6_15 import SHARH_6_15_ENTRIES
from sharh_en_16_25 import SHARH_16_25_ENTRIES
from sharh_en_26_35 import SHARH_26_35_ENTRIES
from sharh_en_36_45 import SHARH_36_45_ENTRIES
from sharh_en_46_55 import SHARH_46_55_ENTRIES
from sharh_en_56_67 import SHARH_56_67_ENTRIES
from sharh_en_68_78 import SHARH_68_78_ENTRIES
from sharh_en_79_90 import SHARH_79_90_ENTRIES

with open('assets/data.json', encoding='utf-8') as f:
    DATA = json.load(f)

_PREFIX_FIXES = {47: 'ه', 52: 'و', 72: 'ا'}


def paras_of(ch_idx: int) -> list[str]:
    ch_id = DATA[ch_idx].get('id', ch_idx + 1)
    raw = DATA[ch_idx]['content'].replace('\t', ' ')
    raw = re.sub(r' {2,}', ' ', raw).strip()
    paras = [line.strip() for line in raw.split('\n') if line.strip()]
    if ch_id in _PREFIX_FIXES and paras:
        first = paras[0]
        if ch_id == 47 and first.startswith('\u064Eذَا'):
            paras[0] = _PREFIX_FIXES[ch_id] + first
        elif ch_id == 52 and first.startswith('\u064Eالْمَفْعُول'):
            paras[0] = _PREFIX_FIXES[ch_id] + first
        elif ch_id == 72 and first.startswith('لنَّعْت'):
            paras[0] = _PREFIX_FIXES[ch_id] + first
    return paras


def pair(ch_idx: int, p_idx: int, en: str, gloss_str: str) -> dict:
    tokens = paras_of(ch_idx)[p_idx].split(' ')
    glosses = [g.strip() for g in gloss_str.split('|') if g.strip()]
    if len(tokens) != len(glosses):
        raise ValueError(
            f'CH{ch_idx + 1}_P{p_idx} length mismatch: {len(tokens)} tokens vs {len(glosses)} glosses\n'
            f'Tokens: {tokens}\nGlosses: {glosses}'
        )
    return {
        'en': en,
        'wbw': [[t, g] for t, g in zip(tokens, glosses)],
    }


def main():
    chapters = {
        # Chapter 1 (index 0): مقدمة
        '0': {
            '0': pair(
                0, 0,
                'In the name of Allah, the Most Compassionate, the Most Merciful. Praise be to Allah, Who elevates the ranks of whoever lowers himself before His majesty, and opens blessings for whoever stands upright in gratitude for His bounty. May prayers and peace be upon him over whom eloquence stretched its tent and rhetoric fastened its girdle — sent with dazzling signs and proofs, upon whom was revealed an Arabic Qur’an free of any crookedness — and upon his guiding family and Companions who built up the religion; may he be honored and ennobled. To proceed: these are concise notes I have composed on my primer titled Qatr al-Nada wa-Ball al-Sada (Drops of Dew and Wetting a Parched Throat), lifting its veil, uncovering its face-cover, completing its attestations, perfecting its benefits, sufficient for whoever confines himself to it, and fulfilling the desire of students of Arabic who incline toward it. Allah is asked to bring benefit through it just as He did through its original, and to smooth for us the paths and ways of goodness. Indeed He is Generous, Noble, Compassionate, Merciful. My success is only through Allah; upon Him I rely and to Him I turn in repentance.',
                'in-the-name-of|Allah|the-Most-Merciful|the-Ever-Merciful|praise|to-Allah|raiser-of|the-ranks|for-whoever|lowered-himself|to-His-majesty|and-opener-of|the-blessings|for-whoever|stood-up|to-thank|His-bounty|and-prayers|and-peace|upon|him-whom|stretched|over-him|eloquence|its-tent|and-fastened|by-him|rhetoric|its-girdle|the-one-sent|with-the-signs|the-dazzling|and-the-proofs|revealed|upon-him|a-Qurʾān|Arabic|free-of|possessing|crookedness|and-upon|his-family|the-guides|and-his-Companions|who|built-up|the-religion|and-honored|and-ennobled|and-after|so-these-are|concise-notes|I-composed-them|upon|my-primer|the-named|with|Qatr|al-Nada|and-Ball|al-Sada|lifting|for-its-veil|uncovering|for-its-cover|completing|for-its-proofs|perfecting|for-its-benefits|sufficient|for-whoever|confines-himself|to-it|fulfilling|the-desire-of|whoever|inclined|from|students-of|science-of|Arabic|to-it|and-Allah|the-one-asked|that|He-benefit|by-it|as|He-benefited|by-its-original|and-that|He-smooth|for-us|paths-of|the-good-deeds|and-their-ways|indeed-He|is-generous|noble|compassionate|merciful|and-not|my-success|except|with-Allah|upon-Him|I-rely|and-to-Him|I-turn-repentant',
            ),
        },
        # Chapter 2 (index 1): تعريف الكلمة وأقسامها
        '1': {
            '0': pair(
                1, 0,
                'Linguistically, "kalimah" (word) is applied to complete, meaningful sentences — as in His saying, Most High: "Nay! It is only a word he is speaking," referring to his plea: "My Lord, send me back so that I may do righteousness in what I left behind." Technically, however, it denotes a single meaningful utterance (qawl mufrad). By "qawl" (utterance) is meant an expression (lafẓ) signifying a meaning, such as "rajul" (man) and "faras" (horse). By "lafẓ" (expression) is meant a sound containing some letters, whether it conveys a meaning (like Zayd) or not (like Dayz, the reversal of Zayd). Thus every qawl is a lafẓ, though not vice versa. By "mufrad" (simple/single) is meant an expression whose parts do not signify parts of its meaning — as with "Zayd," whose letters zāy, yāʾ, and dāl individually signify nothing of what the whole denotes; unlike "ghulām Zayd" (Zayd’s servant), where each part denotes a part of the meaning and is therefore compound (murakkab), not simple. If you ask: why did you not stipulate "waḍʿ" (original imposition) as did those who defined a word as "an expression imposed for a simple meaning"? I reply: they only needed that because they chose "lafẓ" as the genus, which includes both meaningful and unused sounds; since I chose "qawl," which is already restricted to meaningful utterances, stipulating imposition became unnecessary. And if you ask: why did you shift from "lafẓ" to "qawl"? Because "lafẓ" is a distant genus covering both used and unused sounds, while "qawl" is specific to used expressions — and using distant genera in definitions is flawed among logicians. [Matn:] And it (the word) is of three kinds: noun, verb, and particle.',
                'is-applied|the-word|in|the-language|upon|the-sentences|the-meaningful|like-His-saying|Most-High|nay|indeed-it-is|a-word|he|is-its-speaker|alluding|to|his-saying|my-Lord|send-me-back|so-that-I|may-do|righteousness|in-what|I-left|and-in|technical-usage|upon|the-utterance|the-simple|and-what-is-meant|by-utterance|the-expression|the-signifying|upon|a-meaning|like-man|and-horse|and-what-is-meant|by-expression|the-sound|the-comprising|upon|some-of|the-letters|whether|it-signifies|upon|a-meaning|like-Zayd|or|not|signifies|like-Dayz|reversal-of|Zayd|and-indeed|it-is-clear|that|every|utterance|is-expression|and-not|vice-versa|and-what-is-meant|by-simple|what|not|signifies|its-part|upon|part-of|its-meaning|and-that|like|Zayd|for-indeed|its-parts|and-they-are|the-zāy|and-the-yāʾ|and-the-dāl|when|separated|not|signify|upon|a-thing|from-what|signifies|it|upon-it|unlike|your-saying|servant-of|Zayd|for-indeed|each|of|its-two-parts|and-they-two|the-servant|and-Zayd|signifies|upon|part-of|its-meaning|so-this|is-called|compound|not|simple|so-if|you-say|why-then|not|stipulated|in|the-word|the-imposition|as|stipulated|who|said|the-word|is-expression|imposed|for-a-meaning|simple|I-say|only|they-needed|to|that|for-their-taking|the-expression|as-genus|for-the-word|and-the-expression|divides|into|imposed|and-unused|so-they-needed|to|guarding|from|the-unused|by-mention|of-imposition|and-when|I-took|the-utterance|as-genus|for-the-word|and-it|is-specific|to-the-imposed|spared-me|that|from|stipulating|the-imposition|so-if|you-say|why-then|turned-away|from|the-expression|to|the-utterance|I-say|because|the-expression|is-genus|distant|for-applying|upon|the-unused|and-the-used|as|we-mentioned|and-the-utterance|is-genus|for-specificity|to-the-used|and-using|genera|the-distant|in|the-definitions|is-flawed|among|people-of|speculation|[Matn]|and-it-is|noun|and-verb|and-particle',
            ),
            '1': pair(
                1, 1,
                'Once I stated the definition of the word, I clarified that it is a genus encompassing three species: the noun (ism), the verb (fiʿl), and the particle (ḥarf). The proof that its kinds are restricted to these three is induction (istiqrāʾ): scholars of this discipline traced the speech of the Arabs and found only three types; had there been a fourth type, they would have come across it.',
                'when|I-mentioned|definition-of|the-word|I-clarified|that-it-is|a-genus|under-it|three|species|the-noun|and-the-verb|and-the-particle|and-the-proof|upon|restriction-of|its-species|in|these|the-three|is-induction|for-indeed|scholars-of|this|the-art|traced|speech-of|the-Arabs|so-not|they-found|except|three|species|and-if|there-were|there|a-kind|fourth|they-would-find|upon|a-thing|from-it',
            ),
        },
        # Chapter 3 (index 2): علامات الاسم
        '2': {
            '0': pair(
                2, 0,
                '[Matn:] As for the noun, it is recognized by al- (the definite article), like al-rajul (the man); by tanwīn (nunation), like rajulun (a man); and by being predicated about (al-ḥadīth ʿanhu), like the tāʾ in ḍarabtu (I struck).',
                'so-as-for|the-noun|then-is-known|by-al|like-the-man|and-the-tanwīn|like-a-man|and-by-predication|about-it|like-the-tāʾ-of|I-struck',
            ),
            '1': pair(
                2, 1,
                'After explaining that the word is restricted to three types, I turned to what distinguishes each type from its two counterparts so that the benefit of what I stated would be complete. For the noun I listed three signs: a prefix sign — alif and lām (al-), like al-faras (the horse) and al-ghulām (the servant); a suffix sign — tanwīn, which is an extra quiescent nūn attaching to the end of a word in pronunciation only, not writing, for purposes other than emphasis, as in Zaydun, rajulun, ṣah, ḥīnaʾidhin, and muslimātun (all of which are nouns by the presence of tanwīn); and a semantic sign — being predicated about, as in "qāma Zaydun" (Zayd stood), so Zayd is a noun because you predicated standing of him. This last sign is the most useful, and by it the noun-status of the tāʾ in "ḍarabtu" is proved — for it does not accept al-, nor tanwīn, nor any other noun sign except predication. [Matn:] And the noun is of two kinds: inflected (muʿrab), whose ending changes due to governing operators entering upon it (like Zayd); and indeclinable (mabnī), which is its opposite — like hāʾulāʾi fixed on kasrah (and likewise Ḥadhāmi and amsi in the Hijazi dialect), aḥada ʿashara and its sisters fixed on fatḥah, qablu/baʿdu and their sisters fixed on ḍammah when the genitive complement is omitted while its meaning is intended, and man and kam fixed on sukūn, which is the default of indeclinability.',
                'when|I-clarified|what|is-restricted|in-it|types-of|the-word|the-three|I-began|in|explaining|what|is-distinguished|by-it|each|one|of-them|from|its-two-co-types|to-complete|benefit-of|what|I-mentioned|so-I-mentioned|for-the-noun|three|signs|a-sign|from|its-beginning|and-it-is|the-alif|and-the-lām|like-the-horse|and-the-servant|and-a-sign|from|its-end|and-it-is|the-tanwīn|and-it-is|a-nūn|extra|quiescent|attaches-to|the-end|in-speech|not-writing|for-non|emphasis|like|Zayd|and-man|and-ṣah|and-then|and-Muslim-women|so-these|and-what|resembles-them|are-nouns|by-proof-of|presence-of|the-tanwīn|in|their-end|and-a-sign|semantic|and-it-is|the-predication|about-it|like|stood|Zayd|so-Zayd|is-a-noun|because-you|predicated|about-him|with-standing|and-this|the-sign|is-most-useful|of-the-signs|the-mentioned|for-the-noun|and-by-it|is-inferred|upon|noun-hood-of|the-tāʾ|in|I-struck|do-not|you-see|that-it|accepts|al|and-not|attaches-to-it|the-tanwīn|and-not|other-than-it|from|the-signs|which|are-mentioned|for-the-noun|except|the-predication|about-it|only|and-it-is|two-kinds|inflected|and-it-is|what|changes|its-end|by-cause-of|the-governors|the-entering|upon-it|like-Zayd|and-indeclinable|and-it-is|its-opposite|like-these|in|fixing|the-kasrah|and-likewise|Ḥadhāmi|and-yesterday|in|dialect-of|the-Hijazis|and-like-one|ten|and-its-sisters|in|fixing|the-fatḥah|and-like-before|and-after|and-their-sisters|in|fixing|the-ḍammah|when|is-omitted|the-annexed|to-it|and-intended|its-meaning|and-like-who|and-how-many|in|fixing|the-sukūn|and-it-is|origin-of|indeclinability',
            ),
        },
        # Chapter 4 (index 3): انقسام الاسم إلى معرب ومبني
        '3': {
            '0': pair(
                3, 0,
                'Once I finished defining the noun through some of its signs, I followed with its division into inflected (muʿrab) and indeclinable (mabnī), putting the inflected first because it is the norm (aṣl) and the indeclinable second because it is the branch (farʿ). I stated that the inflected noun is one whose ending changes because of governing operators entering upon it — like Zayd: you say jāʾanī Zaydun (Zayd came to me), raʾaytu Zaydan (I saw Zayd), and marartu bi-Zaydin (I passed by Zayd). You see how the ending of Zayd changed with ḍammah, fatḥah, and kasrah due to jāʾanī, raʾaytu, and bi-. If the change occurs somewhere other than the end, it is not iʿrāb (as in the diminutive fulays or broken plurals aflus/fulūs from fals). Likewise, if the ending changes without being caused by governors, it is not iʿrāb (as in "jalastu ḥaythu jalasa Zaydun," where ḥaythu may take ḍammah, fatḥah, or kasrah despite having a single governor, jalasa). Next I defined the indeclinable noun as one that adheres to a single pattern and does not change its ending because of governors. As for the class of Ḥadhāmi (feminine proper names on the pattern faʿāli), the Hijazis fix them permanently on kasrah in all three cases, as in the poet’s verse: "If not for the disturbing events of the nights, the sand-grouse would not abandon sweet sleep; when Ḥadhāmi speaks, believe her — for the true word is what Ḥadhāmi says." Notice Ḥadhāmi appears twice with kasrah even though it is the subject (fāʿil).',
                'when|I-finished|from|defining|the-noun|by-mention-of|some|of|its-signs|I-followed|that|by-showing|its-division|into|inflected|and-indeclinable|and-put-first|the-inflected|because-it|is-the-origin|and-delayed|the-indeclinable|because-it|is-the-branch|and-I-mentioned|that|the-inflected|it-is|what|changes|its-end|by-cause-of|what|enters|upon-it|of|the-governors|like-Zayd|you-say|came-to-me|Zayd|and-I-saw|Zayd|and-I-passed|by-Zayd|do-not|you-see|that|end-of|Zayd|changed|with-ḍammah|and-fatḥah|and-kasrah|by-cause-of|what|entered|upon-it|of|came-to-me|and-I-saw|and-the-bāʾ|so-if|was|the-change|in|other-than|the-end|not|it-is|iʿrāb|like-your-saying|in|fals|when|you-diminutize|fulays|and-when|you-pluralize|aflus|and-fulūs|and-likewise|if|was|the-change|in|the-end|but-it|is-not|by-cause-of|the-governors|like-your-saying|I-sat|where|sat|Zayd|for-indeed-it|is-allowed|that|you-say|ḥaythun|with-ḍammah|and-ḥaytha|with-fatḥah|and-ḥaythi|with-kasrah|except|that|these|the-ways|the-three|are-not|by-cause-of|the-governors|do-not|you-see|that|the-governor|is-one|and-it-is|sat|and-indeed|existed|with-it|the-change|the-mentioned|and-when|I-finished|from|mention-of|the-inflected|I-mentioned|the-indeclinable|and-that-it|is-which|keeps|a-way|one|and-not|changes|its-end|by-cause-of|what|enters|upon-it|then|I-divided-it|so-as-for|chapter-of|Ḥadhāmi|and-its-like|then-people-of|the-Hijaz|fix-it|upon|the-kasrah|unconditionally|so-they-say|came-to-me|Ḥadhāmi|and-I-saw|Ḥadhāmi|and-I-passed|by-Ḥadhāmi|and-upon|that|saying-of|the-poet|if-not-for|the-disturbances|of|the-nights|not|left|the-grouse|pleasant|sleep|when|said|Ḥadhāmi|then-believe-her|for-indeed|the-word|is-what|said|Ḥadhāmi|so-he-cited-her|in|the-verse|twice|with-kasrah|even-though|she-is|a-subject',
            ),
            '1': pair(
                3, 1,
                'The tribe of Tamīm split into two groups: some inflect all such names with ḍammah in the nominative and fatḥah in both the accusative and genitive (as diptotes). Most of them, however, distinguish between names ending in rāʾ — like Wabāri (a tribe), Ḥaḍāri (a star), and Safāri (a well/place) — fixing them on kasrah like the Hijazis, and those not ending in rāʾ (like Ḥadhāmi and Qaṭāmi), inflecting them as diptotes. As for "amsi" (yesterday), when referring specifically to the day before today, the Hijazis fix it on kasrah in all three cases: "maḍā amsi" (yesterday passed), "iʿtakaftu amsi," and "mā raʾaytuhu mudh amsi." The poet says: "What prevents permanence is the turning of the sun, and its rising from where it does not set at evening…"',
                'and-split|Banū|Tamīm|two-groups|so-some-of-them|inflect|that|all-of-it|with-ḍammah|nominative|and-with-fatḥah|accusative|and-genitive|so-he-says|came-to-me|Ḥadhāmi|with-ḍammah|and-I-saw|Ḥadhāmi|and-I-passed|by-Ḥadhāmi|with-fatḥah|and-most-of-them|distinguish|between|what|was|its-end|rāʾ|like-Wabāri|a-name|for-a-tribe|and-Ḥaḍāri|a-name|for-a-star|and-Safāri|a-name|for-water|so-fixes-it|upon|the-kasrah|like-the-Hijazis|and-what|is-not|its-end|rāʾ|like-Ḥadhāmi|and-Qaṭāmi|so-inflects-it|inflection-of|what|not|fully-declines|and-as-for|yesterday|when|you-intend|by-it|the-day|which|before|your-day|then-people-of|the-Hijaz|fix-it|upon|the-kasrah|so-they-say|passed|yesterday|and-I-stayed|yesterday|and-not|I-saw-him|since|yesterday|with-kasrah|in|the-states|the-three|said|the-poet|prevented|permanence|turning-of|the-sun|and-its-rising|from|where|not|it-reaches-evening',
            ),
            '2': pair(
                3, 2,
                '"…and its rising bright red and clear, and its setting yellow like saffron-dye; today I know what it brings, and it has passed with its decisive decree…"',
                'and-its-rising|red|clear|and-its-setting|yellow|like-wars-dye|today|I-know|what|comes|with-it|and-passed|with-decisive|its-decree',
            ),
            '3': pair(
                3, 3,
                '"…yesterday." Thus "amsi" in the verse is the subject (fāʿil) of "maḍā," yet carries kasrah as you see. Banū Tamīm split into two camps: some inflect it with ḍammah in the nominative and fatḥah in the other cases ("maḍā amsu," "iʿtakaftu amsa," "mundhu amsa"). The poet said: "I surely saw a wonder since yesterday: five old hags like ghouls, eating whatever is in their packs in a whisper — may Allah leave them no molar, nor let them meet time except with misery!"',
                'yesterday|so-yesterday|in|the-verse|is-subject|to-passed|and-it|is-with-kasrah|as|you-see|and-split|Banū|Tamīm|two-groups|so-of-them|who|inflected-it|with-ḍammah|nominative|and-with-fatḥah|unconditionally|so-he-said|passed|yesterday|with-ḍammah|and-I-stayed|yesterday|and-not|I-saw-him|since|yesterday|with-fatḥah|said|the-poet|surely|I-saw|a-wonder|since|yesterday|old-women|like|the-ghouls|five|eating|what|in|their-packs|in-whisper|not|left|Allah|for-them|a-molar|and-not|they-met|time|except|misery',
            ),
            '4': pair(
                3, 4,
                '…while others inflect it with ḍammah in the nominative and fix it on kasrah in the accusative and genitive. Al-Zajjājī claimed some Arabs fix amsa on fatḥah, citing "mudh amsā," which is mistaken; the sound view is that it is an inflected diptote (and some even parsed "amsā" as a past-tense verb meaning "when evening fell"). Having completed words fixed on kasrah, I turned to those fixed on fatḥah, exemplifying them with "aḥada ʿashara" (eleven) and its sisters: both words carry fatḥah in all three cases — except "ithnā ʿashara" (twelve), whose first part is inflected like the dual (alif in nominative, yāʾ in accusative and genitive), which I will clarify later when treating duals. Next, I covered words fixed on ḍammah, exemplified by "qablu" (before) and "baʿdu" (after), which have four states: (1) explicitly annexed (muḍāf), hence inflected as accusative adverb or genitive after min; (2) the annexed noun is omitted while its wording is still intended, so they remain inflected without tanwīn (as in the verse "wa min qabli nādā kullu mawlā..." and the reading of al-Jaḥdarī and al-ʿUqaylī); (3) severed from annexation both in wording and intent, so they are inflected with tanwīn like ordinary indefinite nouns ("jiʾtuka qablan wa baʿdan," and the poet’s line "fa-sāgha lī al-sharābu wa kuntu qablan…").',
                'who|inflected-it|with-ḍammah|nominative|and-fixed-it|upon|the-kasrah|accusative|and-genitive|and-claimed|al-Zajjājī|that|of|the-Arabs|who|fixes|yesterday|upon|the-fatḥah|and-recited|for-it|his-saying|since-yesterday|and-it|is-error|and-correct|what|we-presented|from|that-it|is-inflected|non|declinable|and-claimed|some-of-them|that|amsā|in|the-verse|is-verb|past|and-its-subject|hidden|and-estimate|since|fell-evening|the-evening|and-when|I-finished|from|mention-of|fixed|upon|the-kasrah|I-mentioned|the-fixed|upon|the-fatḥah|and-exemplified-it|by-one|ten|and-its-sisters|you-say|came-to-me|one|ten|men|and-I-saw|one|ten|men|and-I-passed|by-one|ten|men|with-fatḥah|the-two-words|in|the-states|the-three|and-thus|you-say|in|its-sisters|except|two|ten|for-indeed|the-word|the-first|of-it|is-inflected|by-the-alif|nominative|and-by-the-yāʾ|accusative|and-genitive|you-say|came-to-me|two|ten|men|and-I-saw|two|ten|men|and-I-passed|by-two|ten|men|and-only|not|I-excluded|this|from|generality-of|my-saying|and-its-sisters|because-I|will-mention|in-what|after|that|two-m|and-two-f|are-inflected|inflection-of|the-dual|unconditionally|even-if|compounded|and-when|I-finished|from|mention-of|the-fixed|upon|the-fatḥah|I-mentioned|the-fixed|upon|the-ḍammah|and-exemplified-it|by-before|and-after|and-I-pointed|to|that|for-them-both|four|states|first-of-them|that|they-be|annexed|so-inflected|accusative|upon|adverbiality|or|genitive|by-min|you-say|I-came-to-you|before|Zayd|and-after-him|so-put-accusative|upon|adverbiality|and-from|before-him|and-from|after-him|so-put-genitive|by-min|said|Allah|Most-High|denied|before-them|people-of|Noah|then-in-which|statement|after|Allah|and-His-signs|they-believe|and-said|Allah|Most-High|has-not|come-to-them|news-of|those|from|before-them|from|after|what|We-destroyed|the-generations|the-earlier|the-state|the-second|that|is-omitted|the-annexed|to-it|and-intended|presence-of|its-wording|so-inflected|the-inflection|the-mentioned|and-not|given-tanwīn|for-intention-of|annexation|and-that|like-his-saying|and-from|before|called|every|ally|kinship|so-not|inclined|ally|upon-him|the-affections|the-reading|with-genitive|before|without|tanwīn|i.e.|and-from|before|that|so-omitted|that|from|the-wording|and-assumed|present|and-recited|al-Jaḥdarī|and-al-ʿUqaylī|to-Allah|the-command|from|before|and-from|after|so-omitted|the-annexed|to-it|and-assumed-genitive|without|tanwīn|i.e.|from|before|the-victory|and-from|after-it|its-existence|fixed|the-state|the-third|that|is-severed|from|annexation|explicitly|and-not|intends|the-annexed|to-it|so-inflected|also|the-inflection|the-mentioned|but-they-two|take-tanwīn|because-they|then|two-nouns|complete|like-all|the-nouns|the-indefinite|so-you-say|I-came-to-you|before|and-after|and-from|before|and-from|after|said|the-poet|so-went-down|for-me|the-drink|and-I-was|before|almost|choking|with-water|the-sweet',
            ),
            '5': pair(
                3, 5,
                'And some recited "li-llāhi al-amru min qablin wa min baʿdin" with genitive and tanwīn. (4) The fourth state is that the annexed noun is omitted while its meaning — not its exact wording — is intended; in this case both are fixed on ḍammah, as in the canonical Seven Readings: "li-llāhi al-amru min qablu wa min baʿdu" (To Allah belongs the command before and after). By "and their sisters" I meant the nouns of the six directions, awwalu (first), dūna (below/besides), and similar words. The poet said: "By your life, I do not know — though I fear — which of us death will strike first (awwalu)."',
                'and-recited|some-of-them|to-Allah|the-command|from|before|and-from|after|with-genitive|and-tanwīn|the-state|the-fourth|that|is-omitted|the-annexed|to-it|and-intended|its-meaning|without|its-wording|so-both-fixed|then|upon|the-ḍammah|like-reading-of|the-Seven|to-Allah|the-command|from|before|and-from|after|and-my-saying|and-its-sisters|I-meant|by-it|nouns-of|the-directions|the-six|and-first|and-below|and-their-likes|said|the-poet|by-your-life|not|I-know|and-I|surely-fear|upon|which-of-us|strikes|fate|first',
            ),
            '6': pair(
                3, 6,
                'And another poet said: "When I am not kept safe from you, and meeting you is only from far behind (min warāʾu warāʾu)."',
                'and-said|another|when|I|not|safe|from-you|and-not|was|your-meeting|except|from|behind|behind',
            ),
            '7': pair(
                3, 7,
                'Having finished nouns fixed on ḍammah, I turned to those fixed on sukūn, exemplifying them with "man" (who) and "kam" (how many): you say "jāʾanī man qāma," "raʾaytu man qāma," and "marartu bi-man qāma," finding "man" fixed on sukūn in all three cases. Likewise with "kam māluka," "kam ʿabdan malakta," and "bi-kam dirhamin ishtarayta": in the first, "kam" is in the position of nominative as subject (according to Sībawayh) or predicate (according to al-Akhfash); in the second, accusative as direct object; and in the third, genitive after bi- — yet it remains quiescent in all three. Because I placed sukūn last, I feared someone might think it departs from the norm, so I dispelled that notion by saying: "and it is the default (aṣl) of indeclinability."',
                'and-when|I-finished|from|mention-of|the-fixed|upon|the-ḍammah|I-mentioned|the-fixed|upon|the-sukūn|and-exemplified|for-it|by-who|and-how-many|you-say|came-to-me|who|stood|and-I-saw|who|stood|and-I-passed|by-who|stood|so-you-find|who|clinging|to-sukūn|in|the-states|the-three|and-thus|you-say|how-much|your-wealth|and-how-many|slave|you-owned|and-for-how-many|dirham|you-bought|so|kam|in|the-example|the-first|in|place-of|nominative|as-subject|according-to|Sībawayh|and-as|predicate|according-to|al-Akhfash|and-in|the-second|in|place-of|accusative|upon|as-object|by-the-verb|which|after-it|and-in|the-third|in|place-of|genitive|by-the-bāʾ|and-it|is-quiescent|in|the-states|the-three|as|you-see|and-when|I-mentioned|the-fixed|upon|the-sukūn|placed-last|I-feared|from|mistake-of|who|assumes|that-it|is-contrary|to-origin|so-I-repelled|this|the-illusion|by-my-saying|and-it|is-origin-of|indeclinability',
            ),
        },
        # Chapter 5 (index 4): أقسام الفعل وعلاماته
        '4': {
            '0': pair(
                4, 0,
                '[Matn:] As for the verb, it is of three kinds: (1) Past tense (māḍī), recognized by the quiescent feminine tāʾ (تْ). It is fixed on fatḥah (like ḍaraba), except with wāw of the plural where it takes ḍammah (ḍarabū), or with a vowelled nominative pronoun where it takes sukūn (ḍarabtu). Included in it are niʿma, biʾsa, ʿasā, and laysa according to the soundest view. (2) Imperative (amr), recognized by indicating a request together with accepting the feminine addressee yāʾ (ي). It is fixed on sukūn (iḍrib), except weak-final verbs which are fixed on dropping the final letter (ughzu, ikhsha, irmi), and forms like qūmā/qūmū/qūmī which drop the nūn. Included in it are halumma (in the Tamīm dialect), hāti, and taʿāla according to the soundest view. (3) Imperfect (muḍāriʿ), recognized by accepting lam and opening with one of the letters of naʾaytu (nūn, hamzah, yāʾ, tāʾ): naqūmu, aqūmu, yaqūmu, taqūmu. Its first letter takes ḍammah if its past is four-letter (yudaḥriju, yukrimu), and fatḥah otherwise (yaḍribu, yajtamiʿu, yastakhriju). Its ending is fixed on sukūn with nūn of women (yatarabbaṣna, illā an yaʿfūna) and on fatḥah with a directly attached emphatic nūn (la-yunbadhanna); otherwise it is inflected (yaqūmu Zaydun, wa lā tattabiʿāni, la-tublawunna, fa-immā tarayinna, wa lā yaṣuddannaka).',
                'and-as-for|the-verb|then-three|divisions|past|and-is-known|by-tāʾ|feminine|quiescent|and-its-fixing|upon|the-fatḥah|like-struck|except|with|wāw|of-plural|so-ḍammah|like-they-struck|or|the-pronoun|nominative|vowelled|so-sukūn|like-I-struck|and-of-it|how-good|and-how-bad|and-perhaps|and-is-not|in|the-soundest|and-command|and-is-known|by-denoting|upon|request|with|accepting-it|yāʾ|of-addressee-f|and-its-fixing|upon|the-sukūn|like-strike|except|the-weak|so-upon|deleting|its-end|like-raid|and-fear|and-throw|and-like|stand-2d|and-stand-pl|and-stand-f|so-upon|deleting|the-nūn|and-of-it|come|in|dialect-of|Tamīm|and-bring|and-come-up|in|the-soundest|and-imperfect|and-is-known|by-lam|and-opening-it|with-letter|from|letters-of|naʾaytu|like|we-stand|and-I-stand|and-he-stands|and-she-stands|and-is-ḍammah|its-first|if|was|its-past|quadriliteral|like|rolls|and-honors|and-is-fatḥah|in|other-than-it|like|strikes|and-gathers|and-extracts|and-is-sukūn|its-end|with|nūn|of-women|like|they-wait|and-unless|that|they-pardon|and-is-fatḥah|with|nūn|of-emphasis|the-direct|literally|and-implicitly|like|surely-cast|and-is-inflected|in-what|besides|that|like|stands|Zayd|and-not|follow-dual|surely-tested|so-if|you-see-f|and-not|avert-you',
            ),
            '1': pair(
                4, 1,
                'After finishing the signs of the noun, its division into inflected and indeclinable, and the four states of indeclinability (kasrah, fatḥah, ḍammah, and sukūn), I began the verb, stating that it divides into three kinds — past, imperfect, and imperative — and providing for each its distinctive sign and its fixed ruling of indeclinability or inflection.',
                'when|I-finished|from|mention-of|signs-of|the-noun|and-showing|its-division|into|inflected|and-indeclinable|and-showing|division-of|the-indeclinable|of-it|into|kasrah-fixed|and-fatḥah-fixed|and-ḍammah-fixed|and-quiescent|I-began|in|mention-of|the-verb|so-I-mentioned|that-it|divides|into|three|divisions|past|and-imperfect|and-command|and-I-mentioned|for-each|one|of-them|its-sign|the-pointing|to-it|and-its-ruling|the-fixed|for-it|of|bināʾ|and-iʿrāb',
            ),
        },
    }

    # Merge all 58 remaining verified Matn paragraphs (Ch. 6–90; 1-indexed ch_id).
    for ch_id, p_idx, en_text, gloss_str in REMAINING_MATN_ENTRIES:
        ch_idx = ch_id - 1
        ch_key = str(ch_idx)
        chapters.setdefault(ch_key, {})[str(p_idx)] = pair(
            ch_idx, p_idx, en_text, gloss_str
        )

    # Merge all remaining Sharḥ commentary paragraphs for Ch. 6–90 (0-indexed ch_idx).
    all_sharh = [
        *SHARH_6_15_ENTRIES,
        *SHARH_16_25_ENTRIES,
        *SHARH_26_35_ENTRIES,
        *SHARH_36_45_ENTRIES,
        *SHARH_46_55_ENTRIES,
        *SHARH_56_67_ENTRIES,
        *SHARH_68_78_ENTRIES,
        *SHARH_79_90_ENTRIES,
    ]
    for ch_idx, p_idx, en_text, gloss_str in all_sharh:
        ch_key = str(ch_idx)
        p_key = str(p_idx)
        if p_key in chapters.get(ch_key, {}):
            raise ValueError(f'Duplicate entry for ch{ch_idx + 1} p{p_idx}')
        chapters.setdefault(ch_key, {})[p_key] = pair(
            ch_idx, p_idx, en_text, gloss_str
        )

    chapters = dict(sorted(chapters.items(), key=lambda kv: int(kv[0])))
    for ch_idx in range(len(DATA)):
        p_count = len(paras_of(ch_idx))
        ch_map = chapters.get(str(ch_idx), {})
        for p_idx in range(p_count):
            if str(p_idx) not in ch_map:
                raise ValueError(f'Missing translation for ch{ch_idx + 1} p{p_idx}')
    matn_chapters_included = sorted({int(k) + 1 for k in chapters.keys()})

    os.makedirs('assets/translations', exist_ok=True)
    total_paras = sum(len(ch) for ch in chapters.values())
    total_wbw = sum(
        len(p['wbw'])
        for ch in chapters.values()
        for p in ch.values()
    )
    payload = {
        'meta': {
            'status': 'ai_draft_unreviewed',
            'scope': 'All 90 chapters complete (Matn + Sharh — 391 paragraphs, parallel English + 1:1 word-by-word glosses)',
            'disclaimer': 'AI-assisted study translation — not scholar-reviewed. Verify key rulings against a printed edition and teacher.',
            'matnComplete': True,
            'fullCommentaryChapters': list(range(1, 91)),
            'chaptersIncluded': matn_chapters_included,
            'paragraphCount': total_paras,
            'wordCount': total_wbw,
        },
        'chapters': chapters,
    }
    out_path = 'assets/translations/en_pilot.json'
    with open(out_path, 'w', encoding='utf-8') as f:
        json.dump(payload, f, ensure_ascii=False, separators=(',', ':'))

    size_kb = os.path.getsize(out_path) / 1024
    print(
        f'Wrote {out_path} ({size_kb:.1f} KiB, {total_paras} paragraphs, '
        f'{total_wbw} verified 1:1 word glosses across {len(chapters)} chapters)'
    )


if __name__ == '__main__':
    main()
