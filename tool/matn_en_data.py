"""
AI-assisted draft English translations + 1:1 word-by-word glosses for all
58 remaining verified Matn paragraphs across Chapters 6–90 of Sharh Qatr
al-Nada wa-Ball al-Sada (2,013 Arabic words).

Status: ai_draft_unreviewed — must be verified by a qualified teacher/scholar.
Canonical Arabic text in assets/data.json is never modified; suspected OCR
errors are flagged via inline `[Note: ...]` markers rendered as quiet footnotes.

Each entry is a tuple: (chapter_id_1_based, paragraph_index, english, gloss_pipe_str)
"""

REMAINING_MATN_ENTRIES: list[tuple[int, int, str, str]] = [
    # Ch 9 (26 words): وَأما الْحَرْف فَيعرف بِأَن لَا يقبل شَيْئا من عَلَامَات الِاسْم وَالْفِعْل نَحْو هَل وبل وَلَيْسَ مِنْهُ مهما وَإِذ مَا بل مَا المصدرية لما الرابطة فِي الْأَصَح
    (
        9, 0,
        'As for the particle (ḥarf), it is recognized by accepting none of the signs of the noun or the verb — such as hal and bal. Not included among particles are mahmā and idh-mā; rather, the verbal-noun mā (mā al-maṣdariyyah) and the connective lammā (lammā al-rābiṭah) are particles according to the soundest view. [Note: source text reads "لما الرابطة" (lammā) without a contrasting "lā" marker; standard text reads "بل ما المصدرية ولما الرابطة".]',
        'and-as-for|the-particle|then-is-known|by-that|not|it-accepts|anything|of|signs-of|the-noun|and-the-verb|such-as|hal|and-bal|and-is-not|of-it|mahmā|and-idh|mā|rather|mā|the-maṣdariyyah|lammā|the-connective|in|the-soundest',
    ),
    # Ch 11 (36 words): فصل أَنْوَاع الْإِعْرَاب أَرْبَعَة رفع وَنصب فى اسْم وَفعل نَحْو زيد يقوم وَإِن زيدا لن يقوم وجر فى اسْم نَحْو بزيد وَجزم فى فعل نَحْو لم يقم فيرفع بضمة وَينصب بفتحة ويجر بكسرة ويجزم بِحَذْف حَرَكَة
    (
        11, 0,
        'Section: The types of inflection (iʿrāb) are four: nominative/indicative (rafʿ) and accusative/subjunctive (naṣb), shared by nouns and verbs — as in "Zaydun yaqūmu" (Zayd stands) and "inna Zaydan lan yaqūma" (indeed Zayd will not stand); genitive (jarr), specific to nouns — as in "bi-Zaydin" (by Zayd); and jussive (jazm), specific to verbs — as in "lam yaqum" (he did not stand). By default, rafʿ is marked by ḍammah, naṣb by fatḥah, jarr by kasrah, and jazm by dropping the vowel.',
        'section|types-of|the-inflection|are-four|rafʿ|and-naṣb|in|noun|and-verb|such-as|Zayd|stands|and-indeed|Zayd|will-not|stand|and-jarr|in|noun|such-as|by-Zayd|and-jazm|in|verb|such-as|did-not|stand|so-it-takes-rafʿ|with-ḍammah|and-takes-naṣb|with-fatḥah|and-takes-jarr|with-kasrah|and-takes-jazm|with-omission-of|vowel',
    ),
    # Ch 12 (17 words): إِلَّا الْأَسْمَاء السِّتَّة وَهِي أَبوهُ وَأَخُوهُ وحموها وهنوه وفوه وَذُو مَال فَترفع بِالْوَاو وتنصب بِالْألف وتجر بِالْيَاءِ
    (
        12, 0,
        'Except the Six Nouns — namely abūhu (his father), akhūhu (his brother), ḥamūhā (her father-in-law), hanūhu (his thing), fūhu (his mouth), and dhū mālin (possessor of wealth). They take wāw in the nominative, alif in the accusative, and yāʾ in the genitive.',
        'except|the-nouns|the-six|and-they-are|his-father|and-his-brother|and-her-in-law|and-his-han|and-his-mouth|and-possessor-of|wealth|so-they-take-rafʿ|with-wāw|and-take-naṣb|with-alif|and-take-jarr|with-yāʾ',
    ),
    # Ch 13 (39 words): والمثنى ك الزيدان فيرفع بِالْألف وَجمع الْمُذكر السَّالِم ك الزيدون فيرفع بِالْوَاو ويجران وينصبان بِالْيَاءِ وكلا وكلتا مَعَ الضَّمِير كالمثنى وَكَذَا اثْنَان وَاثْنَتَانِ مُطلقًا وَإِن ركبا وأولو وَعِشْرُونَ وأخواته وعالمون وأهلون ووابلون وأرضون وسنون وبابه وبنون وعليان وَشبهه كالجمع
    (
        13, 0,
        'And the dual (like al-Zaydān, the two Zayds) takes alif in the nominative; and the sound masculine plural (like al-Zaydūn, the Zayds) takes wāw in the nominative; both take yāʾ in the genitive and accusative. Kilā and kiltā (both) attached to a pronoun follow the dual, as do ithnān and ithnatān (two) unconditionally, even when compounded (e.g., twelve). Ulū, ʿishrūn (twenty) and its sisters (thirty through ninety), ʿālamūn, ahlūn, wābilūn, araḍūn, sinūn and its class, banūn, and ʿilliyyūn and what resembles it all follow the sound masculine plural. [Note: source text reads "وعليان" for "وعليون".]',
        'and-the-dual|like|the-two-Zayds|so-takes-rafʿ|with-alif|and-plural-of|the-masculine|the-sound|like|the-Zayds|so-takes-rafʿ|with-wāw|and-both-take-jarr|and-both-take-naṣb|with-yāʾ|and-kilā|and-kiltā|with|the-pronoun|like-the-dual|and-likewise|two-m|and-two-f|unconditionally|even-if|compounded|and-ulū|and-twenty|and-its-sisters|and-worlds|and-families|and-heavy-rains|and-lands|and-years|and-its-class|and-sons|and-ʿilliyyūn|and-its-like|like-the-plural',
    ),
    # Ch 15 (21 words): والأمثلة الْخَمْسَة وَهِي تفعلان وتفلون بِالْيَاءِ وَالتَّاء فيهمَا وتفعليين فَترفع بِثُبُوت النُّون وتجزم وتنصب بحذفها نَحْو فَإِن لم تَفعلُوا وَلنْ تَفعلُوا
    (
        15, 0,
        'And the Five Verbs (al-amthilah al-khamsah) — namely tafʿalāni/yafʿalāni and tafʿalūna/yafʿalūna (with either tāʾ or yāʾ), and tafʿalīna — take the retention of nūn in the indicative, and drop it in the jussive and subjunctive, as in: "fa-in lam tafʿalū wa lan tafʿalū" (and if you do not do it — and you will never do it). [Note: source text reads "وتفلون" for "وتفعلون" and "وتفعليين" for "وتفعلين".]',
        'and-the-examples|the-five|and-they-are|you-two-do|and-you-all-do|with-the-yāʾ|and-the-tāʾ|in-both|and-you-f-do|so-take-rafʿ|with-retention-of|the-nūn|and-take-jazm|and-take-naṣb|with-omitting-it|such-as|so-if|not|you-all-do|and-never|you-all-do',
    ),
    # Ch 17 (10 words): فصل يرفع الْمُضَارع خَالِيا من ناصب وجازم نَحْو يقوم زيد
    (
        17, 0,
        'Section: The imperfect verb (muḍāriʿ) is put in the indicative when free of any subjunctive or jussive operator, as in "yaqūmu Zaydun" (Zayd stands).',
        'section|is-made-rafʿ|the-imperfect|free|from|subjunctive-op|and-jussive-op|such-as|stands|Zayd',
    ),
    # Ch 18 (5 words): وَينصب بلن نَحْو لن نَبْرَح
    (
        18, 0,
        'It is put in the subjunctive by "lan" (never/will not), as in "lan nabraḥa" (we will not cease).',
        'and-takes-naṣb|by-lan|such-as|will-not|we-cease',
    ),
    # Ch 22 (74 words)
    (
        22, 0,
        'Section: The noun is of two kinds: indefinite (nakirah), which is common across an existing genus (like rajul, a man) or a conceivable one (like shams, sun); and definite (maʿrifah), which is of six kinds. The first is the pronoun (ḍamīr), denoting a speaker, addressee, or absent party. It is either covert (mustatir) — obligatorily hidden (as in aqūmu and naqūmu) or permissibly hidden (as in Zaydun yaqūmu) — or overt (bāriz), which is either attached (muttaṣil, like the tāʾ of qumtu, the kāf of akramaka, and the hāʾ of ghulāmihi) or detached (munfaṣil, like anā, huwa, and iyyāya). A detached pronoun is not used when attachment is possible — except in cases like the hāʾ of salnīhi (less preferred) and ẓanantukahu and kuntuhu (more preferred). [Note: source text reads "إِمَام" for "إِمَّا".]',
        'section|the-noun|two-kinds|indefinite|and-it-is|what|is-common|in|a-genus|existing|like-a-man|or|conceived|like-a-sun|and-definite|and-it-is|six|the-pronoun|and-it-is|what|denotes|upon|a-speaker|or|addressee|or|absent|and-it-is|either|covert|like-the-implied|obligatorily|in|such-as|I-stand|and-we-stand|or|permissibly|in|such-as|Zayd|stands|or|overt|and-it-is|either|attached|like-tāʾ-of|I-stood|and-kāf-of|honored-you|and-hāʾ-of|his-servant|or|detached|like|I|and-he|and-me|and-no|detaching|with|possibility-of|attaching|except|in|such-as|the-hāʾ|of|ask-me-it|less-preferred|and-I-thought-you-it|and-I-was-it|more-preferred',
    ),
    # Ch 25 (38 words)
    (
        25, 0,
        'Second is the proper name (ʿalam), which is either personal (like Zayd) or generic (like Usāmah, for the lion), and is either a given name (ism, as just exemplified), a title/nickname (laqab, like Zayn al-ʿĀbidīn and Quffah), or an honorific kunyah (like Abū ʿAmr and Umm Kulthūm). The laqab is placed after the ism — either in apposition to it unconditionally, or in the genitive by annexation when both are single words (like Saʿīdu Kurzin). [Note: source text vows "وَقْفَة" for "وَقُفَّة" (Quffah).]',
        'then|the-proper-name|and-it-is|either|personal|like-Zayd|or|generic|like-Usāmah|and-either|given-name|as|we-exemplified|or|title|like-Zayn|al-ʿĀbidīn|and-Quffah|or|kunyah|like-Abū|ʿAmr|and-Umm|Kulthūm|and-is-delayed|the-title|from|the-name|following|it|unconditionally|or|genitive|by-annexing-it|if|both-single|like-Saʿīd|Kurz',
    ),
    # Ch 26 (44 words)
    (
        26, 0,
        'Third is the demonstrative noun (ism al-ishārah): dhā for masculine singular; dhī, dhih, tī, tih, and tā for feminine singular; dhāni and tāni for dual (with alif in the nominative and yāʾ in the genitive and accusative); and ulāʾi for the plural of both. Distance is marked with kāf alone (without lām) unconditionally, or joined with lām — except in the dual unconditionally, in the plural according to those who lengthen it (ulāʾi), and whenever the attention-particle hā precedes it. [Note: source text reads "مُدَّة" for "مَدَّهُ".]',
        'then|the-demonstrative|and-it-is|dhā|for-masculine|and-dhī|and-dhih|and-tī|and-tih|and-tā|for-feminine|and-dhāni|and-tāni|for-dual|with-alif|nominative|and-with-yāʾ|genitive|and-accusative|and-ulāʾi|for-plural-of-both|and-the-distant|with-kāf|bare|from|the-lām|unconditionally|or|paired|with-it|except|in|the-dual|unconditionally|and-in|the-plural|in|dialect-of|who|lengthens-it|and-in-what|preceded-it|hā|of-attention',
    ),
    # Ch 27 p0 (18 words)
    (
        27, 0,
        'Fourth is the relative noun (ism al-mawṣūl): alladhī (masculine singular), allatī (feminine singular), alladhāni and allatāni (dual — alif in the nominative, yāʾ in the genitive and accusative), and for the masculine plural alladhīna (with yāʾ in all cases) and al-ulā.',
        'then|the-relative|and-it-is|who-m|and-who-f|and-who-2m|and-who-2f|with-alif|nominative|and-with-yāʾ|genitive|and-accusative|and-for-plural|the-masculine|who-pl-m|with-yāʾ|unconditionally|and-al-ulā',
    ),
    # Ch 27 p1 (65 words)
    (
        27, 1,
        'And for the feminine plural: al-lāʾī and al-lātī. Shared across all genders and numbers are: man, mā, ayy, "al-" attached to an explicit participle other than a superlative (like al-ḍārib and al-maḍrūb), dhū in the dialect of Ṭayyiʾ, and dhā after interrogative mā or man. The relative clause (ṣilah) of "al-" is the participle itself; the clause of all others is either a declarative sentence containing a pronoun agreeing with the relative (called the ʿāʾid, which may be omitted, as in "ayyuhum ashaddu," "mā ʿamilat aydīhim," "faqḍi mā anta qāḍin," and "yashrabu mimmā tashrabūna"), or a complete adverb or prepositional phrase attached to an implied "istaqarra."',
        'and-for-plural|the-feminine|al-lāʾī|and-al-lātī|and-with-meaning-of|all|man|and-mā|and-ayy|and-al|in|participle|explicit|not|superlative|like-the-striker|and-the-struck|and-dhū|in|dialect-of|Ṭayyiʾ|and-dhā|after|mā|or|man|the-interrogatives|and-clause-of|al|the-participle|and-clause-of|other-than-it|either|sentence|declarative|having|pronoun|matching|to-relative|called|ʿāʾid|and-may|be-omitted|such-as|which-of-them|hardest|and-what|worked|their-hands|so-decree|what|you|decreeing|and-drinks|from-what|you-drink|or|adverb|or|preposition|and-genitive|complete-both|linked|to-istaqarra|omitted',
    ),
    # Ch 28 (13 words)
    (
        28, 0,
        'As for the relative clause (ṣilah), it is of two kinds: a sentence and a quasi-sentence (shibh jumlah); and the sentence is of two kinds: nominal and verbal.',
        'and-as-for|the-clause|then-it-is|upon|two-kinds|a-sentence|and-quasi|a-sentence|and-the-sentence|upon|two-kinds|nominal|and-verbal',
    ),
    # Ch 31 (9 words)
    (
        31, 0,
        'Chapter: The subject (mubtadaʾ) and predicate (khabar) are both nominative, as in "Allāhu rabbunā wa Muḥammadun nabiyyunā" (Allah is our Lord and Muḥammad is our Prophet).',
        'chapter|the-subject|and-the-predicate|both-nominative|like|Allah|our-Lord|and-Muḥammad|our-Prophet',
    ),
    # Ch 32 (38 words)
    (
        32, 0,
        'Chapter: The annulers (nawāsikh) of the ruling of subject and predicate are of three types. The first is kāna, amsā, aṣbaḥa, aḍḥā, ẓalla, bāta, ṣāra, laysa, mā zāla, mā fatiʾa, mā infakka, mā bariḥa, and mā dāma: they keep the subject nominative as their noun (ism) and put the predicate in the accusative as their predicate (khabar), as in "wa kāna rabbuka qadīran" (and your Lord is ever Capable). [Note: source text reads "المبتداء" for "المبتدأ".]',
        'chapter|the-annulers|for-ruling-of|the-subject|and-the-predicate|three|types|first-of-them|kāna|and-amsā|and-aṣbaḥa|and-aḍḥā|and-ẓalla|and-bāta|and-ṣāra|and-laysa|and-mā|zāla|and-mā|fatiʾa|and-mā|infakka|and-mā|bariḥa|and-mā|dāma|so-they-make-rafʿ|the-subject|as-noun|for-them|and-make-naṣb|the-predicate|as-khabar|for-them|such-as|and-was|your-Lord|Capable',
    ),
    # Ch 34 p0 (8 words)
    (
        34, 0,
        'And the negative "mā" among the Hijazis acts like "laysa" if its noun (ism) comes first…',
        'and-mā|the-negative|among|the-Hijazis|like-laysa|if|preceded|the-noun',
    ),
    # Ch 34 p1 (19 words)
    (
        34, 1,
        '…is not preceded by "in" (redundant), nor by an object/complement of its predicate (unless an adverb or prepositional phrase), and the predicate is not joined with "illā" — as in "mā hādhā basharan" (this is not a human being).',
        'and-not|preceded|by-in|and-not|by-complement-of|the-predicate|except|an-adverb|or|preposition|and-genitive|and-not|paired|the-predicate|with-illā|such-as|not|this|a-mortal',
    ),
    # Ch 35 (21 words)
    (
        35, 0,
        'Likewise negative "lā" acts like "laysa" in poetry on condition that both its noun and predicate are indefinite, as in: "Take solace! For nothing on earth is lasting, nor is any refuge protective against what Allah has decreed."',
        'and-likewise|lā|the-negative|in|the-poetry|by-condition|indefiniteness-of|both-operands|such-as|be-consoled|so-no|thing|upon|the-earth|lasting|and-no|refuge|from-what|decreed|Allah|protective',
    ),
    # Ch 36 (15 words)
    (
        36, 0,
        '"Lāta" acts likewise, but only with words of time (ḥīn), its two elements are never stated together, and usually its nominative noun is omitted — as in "wa lāta ḥīna manāṣin" (when it was no longer a time for escape).',
        'lāta|however|in|the-time|and-not|is-combined|between|its-two-parts|and-the-usual|omission-of|the-nominative|such-as|and-not|time-of|escape',
    ),
    # Ch 37 (26 words)
    (
        37, 0,
        'The second group is "inna" and "anna" (for emphasis), "lākinna" (for contrast), "kaʾanna" (for simile or supposition), "layta" (for wishing), and "laʿalla" (for expectation, apprehension, or purpose): they put the subject in the accusative as their noun and the predicate in the nominative as their predicate.',
        'the-second|inna|and-anna|for-emphasis|and-lākinna|for-correction|and-kaʾanna|for-simile|or|supposition|and-layta|for-wishing|and-laʿalla|for-expectation|or|apprehension|or|purpose|so-they-make-naṣb|the-subject|as-noun|for-them|and-make-rafʿ|the-predicate|as-khabar|for-them',
    ),
    # Ch 38 (52 words)
    (
        38, 0,
        'Like "inna" is the negative "lā" of generic negation (lā al-nāfiyah li-l-jins), except that its action is restricted to indefinite nouns directly attached to it — as in "lā ṣāḥiba ʿilmin mamqūtun" (no possessor of knowledge is despised) and "lā ʿishrīna dirhaman ʿindī" (I do not have twenty dirhams). If its noun is neither annexed nor quasi-annexed, it is fixed on fatḥah (lā rajula, lā rijāla), on fatḥah or kasrah in sound feminine plurals (lā muslimāti/a), and on yāʾ in duals and sound masculine plurals (lā rajulayni, lā muslimīna).',
        'and-like|inna|lā|the-negative|for-the-genus|however|its-action|is-specific|to-indefinites|the-attached|to-it|such-as|no|companion-of|knowledge|despised|and-no|twenty|dirham|with-me|and-if|was|its-noun|not|annexed|and-not|like-it|it-is-fixed|upon|the-fatḥah|in|such-as|no|man|and-no|men|and-upon-it|or|upon|the-kasrah|in|such-as|no|Muslim-women|and-upon|the-yāʾ|in|such-as|no|two-men|and-no|Muslim-men',
    ),
    # Ch 39 (64 words)
    (
        39, 0,
        'The third group is the verbs of the heart: ẓanna, raʾā, ḥasiba, darā, khāla, zaʿama, wajada, and ʿalima. They take both subject and predicate as two direct objects — as in "raʾaytu Allāha akbara kulli shayʾin" (I saw Allah to be greater than everything). They are preferentially suspended (ilghāʾ) when placed last ("al-qawmu fī atharī ẓanantu"), and equally suspended or active when placed in the middle ("wa fī al-arājīzi khiltu al-luʾma wa-l-khawara"). If followed by negative mā/lā/in, the emphatic lām al-ibtidāʾ, an oath, or an interrogative, their overt government is obligatorily suspended — called taʿlīq — as in "li-naʿlama ayyu al-ḥizbayni aḥṣā." [Note: source text reads "فتنصبها" for "فتنصبهما" and "وسمى" for "وسُمِّيَ".]',
        'the-third|ẓanna|and-raʾā|and-ḥasiba|and-darā|and-khāla|and-zaʿama|and-wajada|and-ʿalima|the-heart-verbs|so-they-make-both-naṣb|two-objects|such-as|I-saw|Allah|greater-than|every|thing|and-are-cancelled|preferably|if|delayed|such-as|the-folk|in|my-track|I-thought|and-equally|if|inserted-mid|such-as|and-in|the-rajaz-poems|I-imagined|meanness|and-weakness|and-if|follow-them|mā|or|lā|or|in|the-negatives|or|lām-of|inception|or|the-oath|or|the-interrogative|is-void|their-action|in|the-wording|obligatorily|and-is-called|that|taʿlīq|such-as|so-we-know|which-of|the-two-groups|counted',
    ),
    # Ch 40 (121 words)
    (
        40, 0,
        'Chapter: The subject of a verb (fāʿil) is nominative — as in "qāma Zaydun" (Zayd stood) and "māta ʿAmrun" (ʿAmr died). Its governor cannot follow it, nor does it take a dual or plural marker: one says "qāma rajulāni, wa rijālun, wa nisāʾun" just as one says "qāma rajulun"; forms like "yataʿāqabūna fīkum malāʾikatun bi-l-layli" and "a-wa mukhrijīhim" are anomalous. A feminine marker attaches to the verb if the subject is feminine ("qāmat Hindun," "ṭalaʿat al-shamsu"). Either form is allowed with an overt figuratively feminine noun ("qad jāʾatkum mawʿiẓatun… qad jāʾakum bayyinatun"), a separated truly feminine noun ("ḥaḍarat al-qāḍiya imraʾatun"), an attached feminine noun in niʿma/biʾsa ("niʿmat al-marʾatu Hindun"), and broken plurals ("qālat al-aʿrābu") — except sound plurals, which behave like their singulars ("qāma al-Zaydūna," "qāmat al-Hindātu"). "Mā qāmat illā Hindun" is barred in prose because the true subject is an omitted masculine ("nobody"); similarly omitted in "aw iṭʿāmun fī yawmin dhī masghabatin yatīman," "quḍiya al-amru," and "asmiʿ bihim wa abṣir" — and omitted nowhere else. [Note: source text reads "موظعة" for "موعظة", "بنة" for "بينة", and "غرهن" for "غيرهن".]',
        'chapter|the-subject|nominative|like|stood|Zayd|and-died|ʿAmr|and-not|is-delayed|its-governor|from-it|and-not|joins-it|mark-of|dual|and-not|plural|rather|is-said|stood|two-men|and-men|and-women|just-as|is-said|stood|a-man|and-anomalous|take-turns|among-you|angels|at-night|or|expelling-them|and-joins-it|mark-of|feminine|if|was|feminine|like|stood-f|Hind|and-rose-f|the-sun|and-both-allowed|the-two-ways|in|figurative|feminine|overt|such-as|indeed|came-f-you|an-admonition|from|your-Lord|indeed|came-m-you|a-clear-proof|and-in|the-true|the-separated|such-as|attended|the-judge|a-woman|and-the-attached|in|chapter-of|niʿma|and-biʾsa|such-as|good-is|the-woman|Hind|and-in|the-plural|such-as|said-f|the-Bedouins|except|two-plurals-of|the-sound|so-like-their-singulars|such-as|stood-m|the-Zayds|and-stood-f|the-Hinds|and-only|is-barred|in|the-prose|not|stood-f|except|Hind|because|the-subject|masculine|omitted|like-its-omission|in|such-as|or|feeding|in|a-day|of|famine|an-orphan|and-was-decided|the-matter|and-how-keenly-hear|they|and-see|and-is-barred|in|other-than-them',
    ),
    # Ch 41 (56 words)
    (
        41, 0,
        'Chapter: The deputy subject (nāʾib ʿan al-fāʿil): the subject is omitted, and a direct object takes its place in all its rulings; if none exists, then a specific, declinable adverb, prepositional phrase, or verbal noun (maṣdar). The verb’s first letter always takes ḍammah — along with the second letter in forms like tuʿullima and the third in forms like unṭuliqa. The penultimate letter takes fatḥah in the imperfect and kasrah in the past; in hollow verbs like qāla and bāʿa you may use pure kasrah (qīla), kasrah tinted with ḍammah (ishmām), or pure ḍammah (qūla).',
        'chapter|the-deputy|for|the-subject|is-omitted|the-subject|so-replaces|him|in|his-rulings|all-of-them|object|by-it|so-if|not|is-found|then-what|is-specific|and-declinable|of|adverb|or|genitive|or|maṣdar|and-takes-ḍammah|first-of|the-verb|unconditionally|and-shares-it|second|such-as|was-learned|and-third|such-as|was-set-out|and-takes-fatḥah|what|before|the-end|in|the-imperfect|and-takes-kasrah|in|the-past|and-to-you|in|such-as|said|and-sold|the-kasrah|pure|and-tinted|with-ḍammah|and-the-ḍammah|pure',
    ),
    # Ch 42 (99 words)
    (
        42, 0,
        'Chapter: Preoccupation (ishtighāl). In "Zaydan ḍarabtuhu" (or "ḍarabtu akhāhu" or "marartu bihi"), "Zayd" may be nominative as subject (making the following sentence its predicate), or accusative by an obligatorily omitted verb ("ḍarabtu," "ahantu," "jāwaztu"), leaving the following sentence with no syntactic place. Accusative is preferred for requests ("Zaydan iḍribhu"; "wa-l-sāriqu wa-l-sāriqatu faqṭaʿū aydiyahumā" is interpreted otherwise), for harmony ("wa-l-anʿāma khalaqahā lakum"), and where verbs prevail ("a-basharan minnā wāḥidan nattabiʿuhu," "mā Zaydan raʾaytuhu"). It is obligatory after verb-only triggers ("in Zaydan laqītahu fa-akrimhu," "hallā Zaydan akramtahu"). Nominative is obligatory after non-verb triggers ("kharajtu fa-idhā Zaydun yaḍribuhu ʿAmrun"). Both are equal for symmetry ("Zaydun qāma abūhu wa ʿAmrun akramtuhu"). Outside this chapter are "wa kullu shayʾin faʿalūhu fī al-zuburi" and "a-Zaydun dhuhiba bihi."',
        'chapter|the-ishtighāl|is-allowed|in|such-as|Zayd|I-struck-him|or|I-struck|his-brother|or|I-passed|by-him|rafʿ-of|Zayd|by-inception|so-the-sentence|after-him|is-khabar|and-his-naṣb|by-implying|I-struck|and-I-humiliated|and-I-passed|obligatory|the-omission|so-no|place|for-the-sentence|after-him|and-is-preferred|the-naṣb|in|such-as|Zayd|strike-him|for-request|and-such-as|and-the-thief-m|and-the-thief-f|so-cut|their-hands|interpreted|and-in|such-as|and-the-cattle|He-created-it|for-you|for-harmony|and-such-as|a-mortal|from-us|one|we-follow-him|and-not|Zayd|I-saw-him|for-dominance-of|the-verb|and-is-obligatory|in|such-as|if|Zayd|you-met-him|then-honor-him|and-why-not|Zayd|you-honored-him|for-its-necessity|and-is-obligatory|the-rafʿ|in|such-as|I-went-out|when|Zayd|strikes-him|ʿAmr|for-its-impossibility|and-both-equal|in|such-as|Zayd|stood|his-father|and-ʿAmr|I-honored-him|for-balance|and-is-not|of-it|and-every|thing|they-did-it|in|the-scriptures|and-is-Zayd|gone|with-him',
    ),
    # Ch 43 (42 words)
    (
        43, 0,
        'Chapter: Contention (tanāzuʿ). In "ḍarabanī wa ḍarabtu Zaydan," either the first verb governs "Zayd" (preferred by the Kufans) — so the second verb implies every pronoun it needs — or the second verb governs it (preferred by the Basrans) — so the first implies only a nominative pronoun, as in "jafawnī wa lam ajfu al-akhillāʾa." Outside this chapter is "kafānī wa lam aṭlub qalīlun min al-māli," because that corrupts the meaning.',
        'chapter|in|the-contention|is-allowed|in|struck-me|and-I-struck|Zayd|action-of|the-first|and-chose-it|the-Kufans|so-implies|in|the-second|all|what|it-needs|or|the-second|and-chose-it|the-Basrans|so-implies|in|the-first|its-nominative|only|such-as|shunned-me|and-not|I-shunned|the-friends|and-is-not|of-it|sufficed-me|and-not|I-sought|a-little|of|the-wealth|for-corruption-of|the-meaning',
    ),
    # Ch 44 (3 words)
    (
        44, 0,
        'Chapter: The object (mafʿūl) is accusative.',
        'chapter|the-object|accusative',
    ),
    # Ch 45 (11 words)
    (
        45, 0,
        'The direct object (mafʿūl bihi): that upon which the subject’s action falls, as in "ḍarabtu Zaydan" (I struck Zayd).',
        'the-object|by-it|and-it-is|what|fell|upon-it|action-of|the-subject|like|I-struck|Zayd',
    ),
    # Ch 46 (2 words)
    (
        46, 0,
        'Included in it is the vocative (munādā).',
        'and-of-it|the-vocative',
    ),
    # Ch 48 (26 words)
    (
        48, 0,
        'Section: Truncating (tarkhīm) a definite vocative — dropping its end for lightness — is permissible: for words ending in tāʾ marbūṭah unconditionally (like "yā Ṭalḥa" and "yā Thuba"), and for others provided they take ḍammah, are proper names, and exceed three letters (like "yā Jaʿfu" / "yā Jaʿfa").',
        'section|and-is-allowed|truncation-of|the-vocative|the-definite|and-it-is|omission-of|its-end|for-lightness|so-possessor-of|the-tāʾ|unconditionally|like-O|Ṭalḥah|and-O-Thub|and-other-than-it|by-condition|its-ḍammah|and-proper-name-hood|and-exceeding-it|three|letters|like-O|Jaʿf|with-ḍammah|and-with-fatḥah',
    ),
    # Ch 50 (11 words)
    (
        50, 0,
        'And the mourner calls out: "wā Zaydā! wā amīra al-muʾminīnā! wā raʾsā!" — and you may append the hāʾ of pause (e.g., wā Zaydāh).',
        'and-the-mourner|wā-Zaydā|wā|commander-of|the-believers|wā|my-head|and-to-you|appending|the-hāʾ|in-pause',
    ),
    # Ch 51 (43 words)
    (
        51, 0,
        'The absolute object (mafʿūl muṭlaq): an optional verbal noun (maṣdar) governed by an operator of the same root ("ḍarabtu ḍarban") or the same meaning ("qaʿadtu julūsan"). Something else may stand in for it: "ḍarabtuhu sawṭan," "fajlidūhum thamānīna jaldatan," "fa-lā tamīlū kulla al-mayli," and "wa law taqawwala ʿalaynā baʿḍa al-aqāwīli." Excluded is "wa kulā minhā raghadan."',
        'and-the-object|the-absolute|and-it-is|the-maṣdar|the-extra|the-governed|upon-it|an-operator|of|its-wording|like|I-struck|a-striking|or|of|its-meaning|like|I-sat|a-sitting|and-may|stand-in|for-it|other-than-it|like|I-struck-him|a-whip|so-flog-them|eighty|lashes|so-do-not|incline|all|the-inclining|and-if|he-fabricated|against-us|some-of|the-sayings|and-is-not|of-it|and-eat-both|from-it|abundantly',
    ),
    # Ch 52 (32 words) — Note: Ch. 52 leading prefix 'و' is restored by BookContentParser.parseParagraphs
    (
        52, 0,
        'The object of purpose (mafʿūl lahu): a verbal noun giving the motive of an action sharing its time and subject — as in "qumtu ijlālan laka" (I stood out of respect for you). If it lacks a condition, it is put in the genitive with a preposition of purpose — as in "khalaqa lakum," "wa innī la-taʿrūnī li-dhikrāki hizzatun," and "fa-jiʾtu wa qad naḍḍat li-nawmin thiyābahā." [Note: source text reads "ووإني" for "وإني".]',
        'and-the-object|for-it|and-it-is|the-maṣdar|the-causal|for-an-event|sharing-it|time|and-subject|such-as|I-stood|in-honor|for-you|so-if|lacks|the-causal|a-condition|it-is-jarr|with-letter-of|causation|such-as|He-created|for-you|and-indeed-I|surely-seizes-me|for-memory-of-you|a-tremor|and-I-came|and-already|she-stripped|for-sleep|her-clothes',
    ),
    # Ch 53 (45 words)
    (
        53, 0,
        'The adverbial object (mafʿūl fīhi): whatever an operator governs in the sense of "fī" (in) — either a noun of time ("ṣumtu yawma al-khamīsi," "ḥīnan," "usbūʿan"), a vague noun of place (the six directions like front/above/right and their opposites, plus equivalents like ʿinda and ladā, and measures like farsakh), or one derived from the verbal noun of its operator ("qaʿadtu maqʿada Zaydin").',
        'and-the-object|in-it|and-it-is|what|governs|an-operator|upon|meaning-of|in|of|noun-of|time|like|I-fasted|day-of|Thursday|or|a-while|or|a-week|or|noun-of|place|vague|and-it-is|the-directions|the-six|like-front|and-above|and-right|and-their-opposites|and-their-likes|like-at|and-with|and-the-measures|like-the-farsakh|and-what|is-derived|from|maṣdar-of|its-operator|like|I-sat|seat-of|Zayd',
    ),
    # Ch 54 (25 words)
    (
        54, 0,
        'The object of accompaniment (mafʿūl maʿahu): an optional noun following a wāw explicitly signaling accompaniment, preceded by a verb or what contains its letters and meaning — as in "sirtu wa-l-Nīla" (I walked alongside the Nile) and "anā sāʾirun wa-l-Nīla."',
        'and-the-object|with-it|and-it-is|a-noun|extra|after|a-wāw|intended|by-it|specifying|upon|accompaniment|preceded|by-a-verb|or|what|in-it|its-letters|and-its-meaning|like|I-walked|and-the-Nile|and-I|walking|and-the-Nile',
    ),
    # Ch 55 (13 words)
    (
        55, 0,
        'Chapter: The circumstantial adverb (ḥāl) is an optional description answering the question "how?" — as in "ḍarabtu al-liṣṣa maktūfan" (I struck the thief bound).',
        'chapter|the-ḥāl|and-it-is|a-description|extra|falls|in|answer-of|how|like|I-struck|the-thief|bound',
    ),
    # Ch 56 (12 words)
    (
        56, 0,
        'Chapter: The specifier (tamyīz) is an optional, indefinite, underived noun clarifying what was vague among essences.',
        'chapter|and-the-tamyīz|and-it-is|a-noun|extra|indefinite|underived|clarifying|what|was-vague|of|essences',
    ),
    # Ch 57 (31 words)
    (
        57, 0,
        'Tamyīz is of two kinds: clarifying a single noun (mufrad) and clarifying a relation (nisbah). The specifier of a single noun appears after certain triggers — first, measures, covering three things: area ("jarībun nakhlan"), dry measure ("ṣāʿun tamran"), and weight ("manawāni ʿasalan"). [Note: source text reads "ممرا" for "تمرا" (dates).]',
        'the-tamyīz|two-kinds|clarifying|for-a-single|and-clarifying|a-relation|so-clarifier-of|the-single|has|sites|it-falls|after-them|first-of-them|the-measures|and-it-is|expression|of|three|matters|the-areas|like|a-jarīb|of-palms|and-volume|like|a-ṣāʿ|of-dates|and-weight|like|two-manas|of-honey',
    ),
    # Ch 58 (74 words)
    (
        58, 0,
        'The excepted noun after "illā" in a complete affirmative sentence is accusative — as in "fa-sharibū minhu illā qalīlan minhum." If affirmation is absent, apposition (badal) is preferred in a connected exception ("mā faʿalūhu illā qalīlun minhum"), while accusative is preferred in a disconnected exception among Banū Tamīm and obligatory among the Hijazis ("mā lahum bihi min ʿilmin illā ittibāʿa al-ẓanni") — unless the excepted noun precedes, in which case it is accusative ("wa mā lī illā āla Aḥmada shīʿatun…"). If completeness is absent, it is inflected according to the governing operators ("wa mā amrunā illā wāḥidatun") — called mufarragh (emptied).',
        'and-the-excepted|with-illā|from|speech|complete|affirmative|such-as|so-they-drank|from-it|except|a-few|of-them|so-if|lacks|the-affirmation|is-preferred|the-badal|in|the-connected|such-as|not|they-did-it|except|a-few|of-them|and-the-naṣb|in|the-disconnected|among|Banū|Tamīm|obligatory|among|the-Hijazis|such-as|not|for-them|of-it|any|knowledge|except|following|the-conjecture|so-long-as|not|precedes|in-both|then-the-naṣb|such-as|his-saying|and-not|to-me|except|family-of|Aḥmad|partisans|and-not-to-me|except|school-of|the-truth|school|or|lacks|the-completeness|so-upon|according-to|the-governors|such-as|and-not|our-command|except|one|and-is-called|mufarragh',
    ),
    # Ch 59 (24 words)
    (
        59, 0,
        'Exception is also made with "ghayr" and "siwā" (taking the genitive after them, while themselves carrying the inflection of the noun after illā); with "khalā," "ʿadā," and "ḥāshā" (governing accusative or genitive); and with "mā khalā," "mā ʿadā," "laysa," and "lā yakūnu" (governing accusative). [Note: source text reads "ونواصب" with an extra leading wāw for "نواصب".]',
        'and-is-excepted|with-ghayr|and-siwā|both-genitive-ops|inflected|with-inflection-of|the-noun|which|after|illā|and-with-khalā|and-ʿadā|and-ḥāshā|accusative-ops|or|genitive-ops|and-with-mā|khalā|and-with-mā|ʿadā|and-laysa|and-not|is|accusative-ops',
    ),
    # Ch 60 (28 words)
    (
        60, 0,
        'Chapter: A noun is put in the genitive either by a preposition shared by overt and pronominal nouns — min, ilā, ʿan, ʿalā, fī, lām, and bāʾ (for oaths and otherwise) — or one specific to overt nouns: rubba, mudh, mundhu, kāf, ḥattā, and the wāw and tāʾ of oath.',
        'chapter|takes-jarr|the-noun|either|by-letter|shared|and-it-is|from|and-to|and-about|and-upon|and-in|and-the-lām|and-the-bāʾ|for-oath|and-other-than-it|or|specific|to-the-overt|and-it-is|rubba|and-mudh|and-mundhu|and-the-kāf|and-until|and-wāw-of|the-oath|and-its-tāʾ',
    ),
    # Ch 62 (42 words)
    (
        62, 0,
        '…or by annexing a noun (iḍāfah) in the sense of lām ("ghulāmu Zaydin," Zayd’s servant), min ("khātamu ḥadīdin," a ring of iron), or fī ("makru al-layli," the plotting of the night) — called semantic annexation (maʿnawiyyah) because it confers definiteness or specification; or by annexing a participle/adjective to its complement ("bāligha al-Kaʿbati," "maʿmūru al-dāri," "ḥasanu al-wajhi") — called formal annexation (lafẓiyyah) because it serves solely for lightness.',
        'or|by-annexing|a-noun|upon|meaning-of|the-lām|like|servant-of|Zayd|or|min|like|ring-of|iron|or|fī|like|plot-of|the-night|and-is-called|semantic|because-it|for-definiteness|or|specification|or|by-annexing|the-description|to|its-complement|like|reaching|the-Kaʿbah|and-inhabited|the-house|and-handsome-of|the-face|and-is-called|formal|because-it|for-mere|the-lightness',
    ),
    # Ch 63 (40 words)
    (
        63, 0,
        'Chapter: Seven classes perform the government of a verb. First, the verbal noun-equivalent (ism al-fiʿl) — like hayhāta ("far off!"), ṣah ("hush!"), and way ("how wondrous!"). It cannot be omitted or placed after its complement ("kitāba Allāhi ʿalaykum" is interpreted otherwise), its pronoun does not appear overtly, the imperfect is jussive in the response to an imperative one ("makānaki taḥmadī aw tastarīḥī"), and it does not trigger subjunctive fa-. [Note: source text reads "ووى" for "ووَيْ".]',
        'chapter|acts|action-of|its-verb|seven|noun-of|the-verb|like-hayhāta|and-ṣah|and-way|meaning|was-far|and-be-silent|and-I-marvel|and-not|is-omitted|and-not|is-delayed|from|its-complement|and-Book-of|Allah|upon-you|interpreted|and-not|appears|its-pronoun|and-takes-jazm|the-imperfect|in|answer-of|the-commanding|of-it|such-as|your-place|you-are-praised|or|you-rest|and-not|takes-naṣb',
    ),
    # Ch 65 (66 words)
    (
        65, 0,
        'Second is the verbal noun (maṣdar), like ḍarb and ikrām — when a verb with "an" or "mā" can replace it, provided it is not diminutive, pronominalized, counted/bounded, qualified before governing, omitted, separated from its complement, or delayed after it. Governing while annexed is most frequent ("wa law lā dafʿu Allāhi al-nāsa" and "alā inna ẓulma nafsihi al-marʾu bayyinun"); with tanwīn is most analogical ("iṭʿāmun fī yawmin dhī masghabatin yatīman"); and with "al-" is rare ("wa kayfa al-tawaqqī ẓahra mā anta rākibuhu"). [Note: source text reads "أَلا أَن" for "ألا إنَّ".]',
        'and-the-maṣdar|like-striking|and-honoring|if|replaces|its-spot|a-verb|with|an|or|with|mā|and-not|is|diminutive|and-not|pronominalized|and-not|bounded|and-not|qualified|before|the-action|and-not|omitted|and-not|separated|from|the-complement|and-not|delayed|from-it|and-its-action|annexed|more-frequent|such-as|and-if-not|repelling-of|Allah|the-people|and-saying-of|the-poet|lo|indeed|wronging|himself|the-man|clear|and-with-tanwīn|more-analogical|such-as|feeding|in|a-day|of|famine|an-orphan|and-with-al|anomalous|such-as|and-how|guarding|back-of|what|you|riding-it',
    ),
    # Ch 66 (68 words)
    (
        66, 0,
        'Third is the active participle (ism al-fāʿil), like ḍārib and mukrim. If prefixed with "al-" it governs unconditionally; if bare, it requires two conditions: denoting present or future time, and leaning on negation, an interrogative, a subject (mukhbar ʿanhu), or a qualified noun. "Bāsiṭun dhirāʿayhi" narrates the past vividly (contrary to al-Kisāʾī); "khabīrun Banū Lihbin" uses inversion meaning "khabīrun ka-ẓahīrin" (contrary to al-Akhfash). Fourth, the intensive pattern (mithāl): shifted from fāʿil to faʿʿāl, faʿūl, or mifʿāl (frequently), or faʿīl or faʿil (rarely) — as in "ammā al-ʿasala fa-anā sharrābun."',
        'and-noun-of|the-doer|like-striker|and-honorer|so-if|was|with-al|it-acts|unconditionally|or|bare|then-by-two-conditions|being|present|or|future|and-relying|upon|negation|or|interrogative|or|predicated|about-it|or|described|and-stretching|his-two-arms|upon|narrating|the-present|contrary|to-al-Kisāʾī|and-expert|Banū|Lihb|upon|fronting|and-delaying|and-its-estimate|expert|like-helper|contrary|to-al-Akhfash|and-the-intensive|it-is|what|is-shifted|for-intensity|from|fāʿil|to|faʿʿāl|or|faʿūl|or|mifʿāl|frequently|or|faʿīl|or|faʿil|rarely|such-as|as-for|the-honey|then-I|big-drinker',
    ),
    # Ch 68 (10 words)
    (
        68, 0,
        'Fifth is the passive participle (ism al-mafʿūl), like maḍrūb and mukram: it governs like its passive verb, with the same conditions as the active participle.',
        'and-noun-of|the-object|like-struck|and-honored|and-acts|action-of|its-verb|and-it-is|like-noun-of|the-doer',
    ),
    # Ch 69 (42 words)
    (
        69, 0,
        'Sixth is the permanent adjective resembling the active participle (al-ṣifah al-mushabbahah) of a single-object transitive verb: derived for non-superlative constancy (like ḥasan, ẓarīf, ṭāhir, ḍāmir). Its complement may not precede it nor be foreign to it. It governs nominative (as subject or badal), accusative (as tamyīz or resembling a direct object — obligatory when definite), and genitive (by annexation).',
        'and-the-adjective|resembling|noun-of|the-doer|the-transitive|to-one|and-it-is|the-adjective|derived|for-non|superlative|to-convey|constancy|like|handsome|and-graceful|and-pure|and-slender|and-not|precedes-it|its-complement|and-not|is|foreign|and-makes-rafʿ|upon|subject-hood|or|substitution|and-makes-naṣb|upon|tamyīz|or|resembling|with-object|by-it|and-the-second|is-required|in|the-definite|and-makes-jarr|by-annexation',
    ),
    # Ch 71 (8 words)
    (
        71, 0,
        'Chapter: The followers (tawābiʿ) — five things follow what precedes them in inflection. [Note: source text reads "التوابيع" for "التوابع".]',
        'chapter|the-followers|follows|what|before-it|in|its-inflection|five',
    ),
    # Ch 72 (29 words) — Note: Ch. 72 leading prefix 'ا' is restored by BookContentParser.parseParagraphs
    (
        72, 0,
        'The adjective (naʿt), corroboration (taʾkīd), explanatory apposition (ʿaṭf al-bayān), coordinating conjunction (ʿaṭf al-nasaq), and substitute (badal). Al-Zajjājī and others counted four, merging both types of ʿaṭf under "al-ʿaṭf." Naʿt is a derived follower (or equivalent to one) distinct in wording from its head noun.',
        'the-adjective|and-corroboration|and-conjunction-of|clarification|and-conjunction-of|coordination|and-the-substitute|and-counted-them|al-Zajjājī|and-others|four|and-included|conjunction-of|clarification|and-conjunction-of|coordination|under|their-saying|the-ʿaṭf|the-adjective|and-it-is|the-follower|the-derived|or|interpreted|by-it|the-distinct|from-wording-of|its-head',
    ),
    # Ch 73 (31 words)
    (
        73, 0,
        'Corroboration (tawkīd): it is either verbal (lafẓī) — as in "akhāka akhāka, inna man lā akhā lahu," "atāka atāka al-lāḥiqūna iḥbis iḥbis," and "lā lā abūḥu bi-ḥubbi Buthnah innahā." Excluded from it are "dakkan dakkan" and "ṣaffan ṣaffan."',
        'and-the-corroboration|and-it-is|either|verbal|such-as|your-brother|your-brother|indeed|who|no|brother|to-him|and-such-as|came-to-you|came-to-you|the-pursuers|halt|halt|and-such-as|no|no|I-reveal|love-of|Buthnah|indeed-she|and-is-not|of-it|crushing|crushing|and-row|row',
    ),
    # Ch 74 (10 words)
    (
        74, 0,
        'Explanatory apposition (ʿaṭf al-bayān): a clarifying or specifying follower that is underived (jāmid) and not interpreted as derived.',
        'and-conjunction-of|the-clarification|and-it-is|a-follower|clarifying|or|specifying|underived|not|interpreted',
    ),
    # Ch 75 (3 words)
    (
        75, 0,
        'And coordinating conjunction (ʿaṭf al-nasaq) with wāw (and its sisters).',
        'and-conjunction-of|the-sequence|with-the-wāw',
    ),
    # Ch 77 (46 words)
    (
        77, 0,
        'Chapter: Numerals. From three to nine, the numeral is feminine with masculine counted nouns and always masculine with feminine ones ("sabʿa layālin wa thamāniyata ayyāmin"), and likewise ten when uncompounded. Below three (one and two) and ordinal forms on fāʿil (third, fourth) always match gender by analogy. An ordinal may stand alone, be annexed to the numeral it derives from, be annexed to the one below it, or put the one below it in the accusative.',
        'chapter|the-numeral|from|three|to|nine|is-feminized|with|the-masculine|and-is-masculinized|with|the-feminine|always|such-as|seven|nights|and-eight|days|and-likewise|the-ten|if|not|compounded|and-what|below|the-three|and-fāʿil|like-third|and-fourth|upon|the-analogy|always|and-stands-alone|fāʿil|or|is-annexed|to-what|derived|from-it|or|to-what|below-it|or|makes-naṣb|what|below-it',
    ),
    # Ch 78 p0 (22 words)
    (
        78, 0,
        'Chapter: The barriers to full declension (mawāniʿ al-ṣarf) are nine, gathered in the mnemonic: "verb-pattern, compound, foreignness, definiteness, deviation, description, plural, increase (alif/nūn), feminine" — like Aḥmad, aḥmar, Baʿlabakk, Ibrāhīm, ʿUmar, ukhar, uḥād… [Note: source text reads "تأنيا" for "تأنيثا".]',
        'chapter|barriers-of|declension-of|the-noun|are-nine|gathers-them|weight-of|the-compound|foreignness|its-definiteness|deviation|and-description|the-plural|add|feminine|like-Aḥmad|and-red|and-Baʿlabakk|and-Abraham|and-ʿUmar|and-others|and-by-ones',
    ),
    # Ch 78 p1 (98 words)
    (
        78, 1,
        '…and mawḥid up to four, masājid, danānīr, Salmān, sakrān, Fāṭimah, Ṭalḥah, Zaynab, Salmā, and ṣaḥrāʾ. The alif of femininity and the plural lacking a singular counterpart (ṣīghat muntahā al-jumūʿ) each independently prevent full declension. All others must pair with either adjective-hood (ṣifah) or proper-name-hood (ʿalamiyyah): proper-name-hood is required with compounding, femininity, and foreignness (which also requires being a proper name in the foreign tongue and exceeding three letters); adjective-hood requires originality and not accepting tāʾ marbūṭah — hence ʿuryān, armal, ṣafwān, and arnab ("timid/humble") remain triptotes. Two options are permitted for nouns like Hind (unlike Zaynab, Saqar, and Balkh), and similarly among Tamīm for nouns on faʿāli not ending in rāʾ (like Safāri) and for amsi when specific and nominative (some omit the condition); saḥar is diptote for everyone when a specific adverb. [Note: source text reads "يتأثر" for "يستأثر".]',
        'and-by-ones|to|the-four|and-mosques|and-dinars|and-Salmān|and-drunk|and-Fāṭimah|and-Ṭalḥah|and-Zaynab|and-Salmā|and-desert|so-alif-of|the-feminine|and-the-plural|which|no|counterpart|to-it|in|the-singulars|each|of-them-both|acts-alone|with-prevention|and-the-rest|no|escape|from|joining|every|cause|of-them|to-adjective|or|proper-name|and-is-required|proper-name|with|compounding|and-feminine|and-foreignness|and-condition-of|foreignness|proper-name|in|the-foreign|and-exceeding|upon|the-three|and-the-adjective|its-originality|and-non|accepting-it|the-tāʾ|so-naked|and-widower|and-ṣafwān|and-arnab|meaning|hard|and-humble|declinable|and-is-allowed|in|such-as|Hind|two-ways|contrary|to-Zaynab|and-Saqar|and-Balkh|and-like-ʿUmar|among|Tamīm|chapter-of|Ḥadhāmi|if|not|ends|with-rāʾ|like-Safāri|and-yesterday|specific|if|was|nominative|and-some-of-them|not|stipulated|in-both|and-dawn|among|all|if|was|adverb|specific',
    ),
    # Ch 88 (78 words)
    (
        88, 0,
        'Chapter: Wonder/exclamation (taʿajjub) has two patterns. First, "mā afʿala Zaydan": parsed as "mā" subject meaning "something great," "afʿala" past verb with hidden subject referring to "mā," "Zaydan" direct object, and the whole verbal sentence as predicate of "mā." Second, "afʿil bihi," having the same meaning — originally "afʿala" ("became possessed of such"), like "aghadda al-baʿīru" (the camel developed a swelling); the form was altered and bāʾ added to the subject to mend pronunciation, which is why bāʾ is obligatory here unlike after "kafā." Both taʿajjub verbs and superlative nouns (ism al-tafḍīl) are formed only from a triliteral, affirmative, gradable, complete, active verb whose active participle is not on the pattern "afʿal."',
        'chapter|the-exclamation|has-it|two-forms|what|made-x|Zayd|and-its-iʿrāb|mā|subject|meaning|a-thing|great|and-afʿala|verb|past|its-subject|pronoun-of|mā|Zayd|object|by-it|and-the-sentence|predicate-of|mā|and-afʿil|by-him|and-it-is|meaning|mā|afʿalahu|and-its-origin|afʿala|i.e.|became|possessor-of|such|like-grew-swelling|the-camel|i.e.|became|possessor-of|swelling|so-changed|the-wording|and-added|the-bāʾ|in|the-subject|to-fix|the-wording|so-from|then|it-stuck|here|unlike-it|in|subject-of|sufficed|and-only|are-built|two-verbs-of|the-exclamation|and-noun-of|the-preference|from|verb|triliteral|affirmative|gradable|complete|built|for-active|not|noun-of|its-doer|upon|afʿal',
    ),
    # Ch 89 (11 words)
    (
        89, 0,
        'Chapter: Pause (waqf). In the most eloquent usage, pause on words like "raḥmah" is with hāʾ, and on words like "muslimāt" is with tāʾ.',
        'chapter|the-pause|in|the-most-eloquent|upon|such-as|mercy|with-the-hāʾ|and-upon|Muslim-women|with-the-tāʾ',
    ),
    # Ch 90 (53 words)
    (
        90, 0,
        'Section: The hamzah of "ism" (with kasrah or ḍammah), "ist," "ibn," "ibnum," "ibnah," "imriʾ," "imraʾah" (and their duals), "ithnayn," "ithnatayn," "al-ghulām," and "aymunu Allāhi" in oaths (with fatḥah on both, or kasrah in aymun) is a connecting hamzah (hamzat waṣl) — pronounced at the start and dropped in continuous speech. Likewise the hamzah of past verbs exceeding four letters (like istakhraja), their imperatives, and their verbal nouns; and the imperative of triliterals — with ḍammah in uqtul, ughzu, ughzī, and with kasrah in iḍrib, imshū, idhhab, like the rest. [Note: source text repeats "وأمره ومصدره" twice and reads "بضمهن" for "بضمها".]',
        'section|hamzah-of|name|with-kasrah|and-ḍammah|and-ist|and-son|and-ibnum|and-daughter|and-man|and-woman|and-their-duals|and-two-m|and-two-f|and-the-servant|and-oath-of|Allah|in|the-oath|with-fatḥah-both|or|with-kasrah|in|aymun|hamzah-of|connection|i.e.|is-kept|starting|and-is-dropped|connecting|and-likewise|hamzah-of|the-past|exceeding|four|letters|like-extracted|and-its-imperative|and-its-maṣdar|and-its-imperative|and-its-maṣdar|and-command-of|the-triliteral|like-kill|and-raid|and-raid-f|with-their-ḍammah|and-strike|and-walk-pl|and-go|with-kasrah|like-the-rest',
    ),
]
