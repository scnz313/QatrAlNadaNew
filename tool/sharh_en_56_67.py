"""
AI-assisted draft English translations + 1:1 word-by-word interlinear glosses
for all remaining untranslated Sharḥ commentary paragraphs in Chapters 56–67
(33 paragraphs, 3,550 Arabic tokens). Every entry is checked 1:1 against
`assets/data.json` using the `paras_of()` normalization from
`tool/build_en_pilot.py`.

Status: `ai_draft_unreviewed` — verify against a printed critical edition and
qualified teacher before removing the draft disclaimer.
"""

SHARH_56_67_ENTRIES: list[tuple[int, int, str, str]] = [
    # ------------------------------------------------------------------
    # Chapter 56 (index 55): التمييز
    # ------------------------------------------------------------------
    (
        55,
        1,
        'Among the accusatives (manṣūbāt) is specification (al-tamyīz), which is a word combining five features: (1) it is a noun; (2) it is a structural adjunct (faḍlah); (3) it is indefinite (nakirah); (4) it is underived (jāmid); and (5) it clarifies what is vague among entities (dhawāt). Thus it agrees with the circumstantial qualifier (al-ḥāl) in the first three respects and differs from it in the last two, because the ḥāl is derived (mushtaqq) and clarifies states/manners (hayʾāt), whereas the tamyīz is underived and clarifies entities. It most commonly occurs after measures — such as "jarīb nakhlān" (a jarīb of palm trees), "ṣāʿ tamran" (a ṣāʿ of dates), and "manawayn ʿasalan" (two manās of honey) — and numbers, such as "aḥada ʿashara kawkaban" (eleven stars) and "tisʿun wa-tisʿūna naʿjatan" (ninety-nine ewes). This includes the tamyīz of interrogative "kam," as in "kam ʿabdan malakta?" (how many slaves did you own?). As for the tamyīz of exclamatory/declarative "kam" (kam al-khabariyyah), it is genitive: either singular like the tamyīz of a hundred and above, or plural like the tamyīz of ten and below. When interrogative "kam" is put in the genitive by a preposition, its tamyīz may take either genitive or accusative. Tamyīz may also clarify a relation (nisbah): either converted (muḥawwal) — as in "ishtaʿala al-raʾsu shayban" (the head flared up with gray hair), "wa-fajjarnā al-arḍa ʿuyūnan" (and We caused the earth to burst forth in springs), and "anā aktharu minka mālan" (I am greater than you in wealth) — or non-converted, as in "imtalaʾa al-ināʾu māʾan" (the vessel filled with water). Both ḥāl and tamyīz may serve purely for emphasis (tawkīd), as in "wa-lā taʿthaw fī al-arḍi mufsidīna" (do not spread mischief in the earth as corrupters), "min khayri adyāni al-bariyyati dīnan" (of the best religions of creation as a religion), and "biʾsa al-faḥlu faḥluhum faḥlan" (how bad a stallion is their stallion as a stallion!) — contrary to Sībawayh.',
        (
            'of|the-accusatives|the-tamyīz|and-it-is|what|gather|in-it|five|matters|one-of-them|that|it-be|a-noun|and-the-second|that|'
            'it-be|an-adjunct|and-the-third|that|it-be|indefinite|and-the-fourth|that|it-be|underived|and-the-fifth|that|it-be|explaining|for-what|'
            'was-vague|of|the-entities|so-it-is|agreeing|with-the-ḥāl|in|the-matters|the-three|the-first|and-differing|in|the-two-matters|the-last-dual|because|'
            'the-ḥāl|is-derived|clarifying|for-the-states|and-the-tamyīz|is-underived|clarifying|for-the-entities|and-most-of|its-occurrence|is-after|the-measures|like|a-jarīb|of-palm-trees|'
            'and-a-ṣāʿ|of-dates|and-two-manās|of-honey|and-the-number|like|one|ten|stars|and-nine|and-ninety|ewes|and-from-it|tamyīz-of|kam|'
            'the-interrogative|like|how-many|slave|you-owned|so-as-for|tamyīz-of|the-exclamatory|so-genitive|singular|like-tamyīz-of|the-hundred|and-what|is-above-it|or|'
            'plural|like-tamyīz-of|the-ten|and-what|is-below-it|and-for-you|in|tamyīz-of|the-interrogative|the-genitive|by-the-particle|genitive|and-accusative|and-is|the-tamyīz|'
            'explaining|for-the-relation|converted|like|flared-up|the-head|in-gray-hair|and-We-caused-to-burst|the-earth|into-springs|and-I|am-greater|than-you|in-wealth|or|'
            'non|converted|like|filled|the-vessel|with-water|and-may|they-two-emphasize|like|and-not|spread-mischief|in|the-earth|as-corrupters|and-his-saying|'
            'of|best-of|religions-of|the-creation|as-a-religion|and-from-it|how-bad|the-stallion|their-stallion|as-a-stallion|contrary|to-Sībawayh'
        ),
    ),
    # ------------------------------------------------------------------
    # Chapter 57 (index 56): التمييز نوعان مفسر لمفرد ومفسر لنسبة
    # ------------------------------------------------------------------
    (
        56,
        1,
        'The second category is number (al-ʿadad), as in "aḥada ʿashara dirhaman" (eleven dirhams) and His saying, Most High: "Indeed, I saw eleven stars (aḥada ʿashara kawkaban)." Such is the ruling for numbers from eleven to ninety-nine: Allah Most High says, "Indeed, this my brother has ninety-nine ewes (tisʿun wa-tisʿūna naʿjatan)," and in the hadith, "Indeed, Allah has ninety-nine names (tisʿatan wa-tisʿīna isman)." From my conjoining "number" to "measures" in the primer, it is understood that number is not included among measures — the view of most verifying scholars — because measures designate not the thing’s own essence but its quantity, so that annexing the word "miqdār" (amount) to it is valid, unlike number: notice you say "ʿindī miqdāru raṭlin zaytan" (I have a raṭl’s measure of oil), whereas you do not say "ʿindī miqdāru ʿishrīna rajulan" except in another sense. Included in numerical tamyīz is the tamyīz of interrogative "kam," because "kam" in Arabic is a metonym for a number of unknown kind and amount. It is of two sorts: interrogative, meaning "which number," used by one asking about a thing’s quantity; and exclamatory/declarative (khabariyyah), meaning "many," used by one wishing to boast or express abundance. The tamyīz of interrogative "kam" is accusative and singular: "kam ʿabdan malakta?" and "kam dāran banayta?" The tamyīz of exclamatory "kam" is always genitive: sometimes plural like the tamyīz of ten and below ("kam ʿabīdin malakta," like "ʿasharata aʿbudin malakta" and "thalāthata aʿbudin malakta"), and sometimes singular like the tamyīz of a hundred and above ("kam ʿabdin malakta," like "miʾata ʿabdin malakta" and "alfa ʿabdin malakta"). When a preposition enters before interrogative "kam," its tamyīz may be put in the genitive ("bi-kam dirhamin ishtarayta?"), the genitive governor being an implied "min," not annexation (iḍāfah) — contrary to al-Zajjāj. The third typical site of single-noun tamyīz is whatever indicates likeness (mumāthalah), as in His saying, Most High: "even if We brought the like of it as reinforcement (bi-mithlihi madadan)," and the Arabs’ saying: "inna lanā amthālahā ibilan" (we have the like of them in camels). The fourth is whatever indicates difference (mughāyarah), as in "inna lanā ghayrahā [text: ʿayrahā] ibilan aw shāʾan" (we have other than them in camels or sheep), and similar expressions. By saying "its most common occurrence," I signaled that single-noun tamyīz is not restricted to occurring after measures. As for the tamyīz clarifying a relation (mufassir al-nisbah), it is of two kinds: converted (muḥawwal) and non-converted. The converted is of three types: (1) converted from the subject (fāʿil), as in "wa-shtaʿala al-raʾsu shayban," originally "ishtaʿala shaybu al-raʾsi," where the genitive complement becomes subject and the annexed noun becomes tamyīz; (2) converted from the direct object (mafʿūl), as in "wa-fajjarnā al-arḍa ʿuyūnan," originally "wa-fajjarnā ʿuyūna al-arḍi," treated in the same manner; and (3) converted from an annexed noun other than those two — occurring after the elative (afʿal al-tafḍīl) predicated of something distinct from the tamyīz, as in "Zaydun aktharu minka ʿilman," originally "ʿilmu Zaydin aktharu," and His saying, Most High: "anā aktharu minka mālan wa-aʿazzu nafaran" (I am greater than you in wealth and mightier in men). If the noun following the elative is identical with what is predicated about, it must be put in the genitive by annexation — as in "mālu Zaydin aktharu mālin [text: mālan]" — unless the elative is already annexed to something else, in which case it is accusative: "Zaydun aktharu al-nāsi mālan." Both ḥāl and tamyīz may also occur as emphatic (muʾakkid), clarifying neither state nor entity. Examples for the ḥāl are His sayings, Most High: "wa-lā taʿthaw fī al-arḍi mufsidīna," "thumma wallaytum mudbirīna" (then you turned away in retreat), "wa-yawma ubʿathu ḥayyan" (and the day I am raised alive), "fa-tabassama ḍāḥikan" (so he smiled laughing), and the poet’s line: "She shines in the face of darkness, luminous (munīratan), like the pearl of the sea-diver whose string has been drawn."',
        (
            'the-second|the-number|like-one|ten|dirham|and-from-it|His-saying|Most-High|indeed-I|saw|one|ten|stars|and-thus|ruling-of|'
            'the-numbers|from|the-one|ten|to|the-nine|and-the-ninety|and-said|Allah|Most-High|indeed|this|my-brother|for-him|nine|'
            'and-ninety|ewes|and-in|the-hadith|indeed|to-Allah|nine|and-ninety|names|and-was-understood|from|my-conjoining|in|the-primer|the-number|'
            'upon|the-measures|that-it|is-not|from|their-total|and-it-is|view-of|most-of|the-verifiers|because|the-intended|by-the-measures|what|not|'
            'is-intended|its-reality|rather|its-measure|such-that|that-it|is-valid|annexing-of|the-measure|to-it|and-is-not|the-number|likewise|do-not|you-see|'
            'that-you|say|with-me|measure-of|a-raṭl|of-oil|and-not|you-say|with-me|measure-of|twenty|men|except|upon|a-meaning|'
            'another|and-from|tamyīz-of|the-number|tamyīz-of|kam|the-interrogative|and-that|because|kam|in|the-Arabic|is-a-metonym|about|a-number|'
            'unknown-of|the-kind|and-the-measure|and-it-is|upon|two-types|interrogative|with-meaning-of|which|number|and-uses-it|who|asks|about|quantity-of|'
            'the-thing|and-exclamatory|with-meaning-of|many|and-uses-it|who|intends|the-boasting|and-the-multiplying|and-tamyīz-of|the-interrogative|accusative|singular|you-say|how-many|'
            'slave|you-owned|and-how-many|house|you-built|and-tamyīz-of|the-exclamatory|genitive|always|then|sometimes|is|plural|like-tamyīz-of|the-ten|'
            'so-what|is-below-it|and-you-say|how-many|slaves|you-owned|as|you-say|ten|slaves|you-owned|and-three|slaves|you-owned|and-sometimes|'
            'is|singular|like-tamyīz-of|the-hundred|so-what|is-above-it|you-say|how-many|slave|you-owned|as|you-say|hundred|slave|you-owned|'
            'and-thousand|slave|you-owned|and-is-permitted|genitive-of|tamyīz-of|kam|the-interrogative|when|entered|upon-it|particle-of|genitive|you-say|for-how-many|'
            'dirham|you-bought|and-the-genitive-governor|for-it|is-min|implied|not|the-annexation|contrary|to-al-Zajjāj|the-third|from|likely-sites-of|tamyīz-of|the-singular|'
            'what|indicated|upon|likeness|like|His-saying|Most-High|and-if|We-brought|with-its-like|as-reinforcement|and-their-saying|indeed|for-us|their-likes|'
            'in-camels|the-fourth|what|indicated|upon|difference|like|indeed|for-us|other-than-them|in-camels|or|sheep|and-what|resembles|'
            'that|and-indeed|I-pointed|by-my-saying|and-most-of|its-occurrence|to|that|tamyīz-of|the-singular|not|is-restricted|to-occurring|after|the-measures|'
            'and-explainer-of|the-relation|is-upon|two-divisions|converted|and-non|converted|so-the-converted|is-upon|three|divisions|converted|from|the-doer|like|'
            'and-flared-up|the-head|in-gray-hair|its-origin|flared-up|gray-hair-of|the-head|so-was-made|the-annexed|to-it|a-doer|and-the-annexed|a-tamyīz|or|converted|'
            'from|the-object|like|and-We-burst|the-earth|into-springs|its-origin|and-We-burst|springs-of|the-earth|so-we-do|in-it|like|what|we-mentioned|'
            'and-converted|from|an-annexed|other-than-them-two|and-that|after|elative-of|the-comparison|predicated|by-it|about-what|it-is|different|from-the-tamyīz|and-that|'
            'like-your-saying|Zayd|is-greater|than-you|in-knowledge|its-origin|knowledge-of|Zayd|is-greater|and-like-His-saying|Most-High|I|am-greater|than-you|in-wealth|'
            'and-mightier|in-men|so-if|was|the-occurring|after|elative-of|the-comparison|it-is|identical-to|the-predicated|about-it|was-obligatory|its-genitive|by-the-annexation|'
            'like-your-saying|wealth-of|Zayd|is-greater|wealth|except|if|was|elative-of|the-comparison|annexed|to|other-than-it|so-it-is-accusative|like|'
            'Zayd|is-greater-of|the-people|in-wealth|and-may|occur|each|of|the-ḥāl|and-the-tamyīz|emphatic|non|clarifying|for-a-state|and-not|'
            'an-entity|example-of|that|in|the-ḥāl|His-saying|Most-High|and-not|spread-mischief|in|the-earth|as-corrupters|then|you-turned|retreating|'
            'and-day|I-am-raised|alive|so-he-smiled|laughing|and-said|the-poet|and-she-shines|in|face-of|the-darkness|luminous|like-pearl-of|the-sea-diver|was-drawn|'
            'its-string'
        ),
    ),
    (
        56,
        2,
        'Examples of emphatic tamyīz include His sayings, Most High: "Indeed, the number of months with Allah is twelve months (ithnā ʿashara shahran)," and "We appointed for Moses thirty nights and completed them with ten, so the appointed time of his Lord became forty nights (arbaʿīna laylatan)"; Abū Ṭālib’s verse: "I surely knew that the religion of Muḥammad is of the best religions of creation as a religion (dīnan)"; and the poet’s line: "The Taghlibīs — how bad a stallion is their stallion as a stallion (faḥlan), and their mother is thin-hipped and sharp-tongued!"',
        (
            'and-example-of|that|in|the-tamyīz|His-saying|Most-High|indeed|number-of|the-months|with|Allah|twelve|ten|months|and-We-appointed|'
            'for-Moses|thirty|nights|and-We-completed-them|with-ten|so-was-complete|appointed-time-of|his-Lord|forty|nights|and-saying-of|Abū|Ṭālib|and-surely|I-knew|'
            'that|religion-of|Muḥammad|is-of|best-of|religions-of|the-creation|as-a-religion|and-from-it|saying-of|the-poet|and-the-Taghlibīs|how-bad|the-stallion|their-stallion|'
            'as-a-stallion|and-their-mother|thin-hipped|eloquent'
        ),
    ),
    (
        56,
        3,
        'Sībawayh (may Allah Most High have mercy on him) forbids saying "niʿma al-rajulu rajulan Zaydun," and they interpreted "faḥlan" in the verse as an emphatic ḥāl. Yet the attestations permitting the construction are numerous, so there is no need for reinterpretation; moreover, tamyīz enters the chapter of "niʿma" and "biʾsa" more often than the ḥāl does.',
        (
            'and-Sībawayh|have-mercy-on-him|Allah|Most-High|forbids|that|it-be-said|how-good|the-man|as-a-man|Zayd|and-they-interpreted|faḥlan|in|the-verse|'
            'upon|that-it-is|a-ḥāl|emphatic|and-the-attestations-upon|permissibility-of|the-issue|are-many|so-no|need|to|the-reinterpretation|and-entry-of|the-tamyīz|in|'
            'chapter-of|niʿma|and-biʾsa|is-more-frequent|than|entry-of|the-ḥāl'
        ),
    ),
    # ------------------------------------------------------------------
    # Chapter 58 (index 57): المستثنى بإلا (title OCR: المسثنى بإلا)
    # ------------------------------------------------------------------
    (
        57,
        1,
        'Among the accusatives is the excepted noun (al-mustathnā) in certain of its categories. In summary: when exception is made with "illā," preceded by a complete (tāmm) and affirmative (mūjab) statement, these three combined conditions mandate making the mustathnā accusative — whether the exception is continuous (muttaṣil), as in "qāma al-qawmu illā Zaydan" (the people stood except Zayd) and His saying, Most High: "So they drank from it except a few of them (illā qalīlan minhum)," or discontinuous (munqaṭiʿ), as in "qāma al-qawmu illā ḥimāran" (the people stood except a donkey), which according to one of the two views includes His saying, Most High: "So the angels prostrated, all of them together, except Iblīs (illā Iblīsa)." If the case remains the same except that the preceding statement is non-affirmative (ghayr mūjab), then the exception is either continuous or discontinuous. If it is continuous, two options are permitted for the mustathnā: first, to make it follow the noun excepted from (al-mustathnā minhu) as a partial-for-whole substitute (badal baʿḍ min kull) according to the Basrans, or as a sequential conjunction (ʿaṭf nasaq) according to the Kufans; second, to make it accusative according to the default rule of this chapter — which is good Arabic, though apposition (ittibāʿ) is better. By non-affirmative we mean negation, prohibition, and interrogation. An example of negation is His saying, Most High: "They would not have done it except a few of them (illā qalīlun minhum)" — the Seven Readers other than Ibn ʿĀmir read it nominative as a substitute for the wāw in "mā faʿalūhu," while Ibn ʿĀmir alone read it accusative by exception. An example of prohibition is His saying, Most High: "And let not any one of you turn back except your wife (illā imraʾataka)" — Abū ʿAmr and Ibn Kathīr read it nominative as a substitute for "aḥad," while the rest read it accusative by exception. That accusative reading admits two analyses: either she is excepted from "aḥad" — the majority reading following the less preferred grammatical option because Qurʾanic readings rest on transmission, not personal preference — or she is excepted from "ahlaka" (your family), in which case accusative is obligatory. An example of interrogation is His saying, Most High: "And who despairs of the mercy of his Lord except the misguided (illā al-ḍāllūna)?" — all read it nominative as a substitute for the pronoun in "yaqnaṭu." Had "al-ḍāllīna" been read accusative by exception it would have been permissible, yet the canonical reading is an inherited practice (sunnah) to be followed.',
        (
            'of|the-accusatives|the-excepted|in|some|of-its-divisions|and-the-summary|that-it|when|was|the-exception|with-illā|and-it-was|preceded|by-a-speech|'
            'complete|and-affirmative|was-obligatory|by-sum-of|these|the-conditions|the-three|accusative-of|the-excepted|alike|was|the-exception|continuous|like|stood|'
            'the-people|except|Zayd|and-His-saying|Most-High|so-they-drank|from-it|except|a-few|of-them|or|discontinuous|like-your-saying|stood|the-people|'
            'except|a-donkey|and-from-it|in|one-of|the-two-views|His-saying|Most-High|so-prostrated|the-angels|all-of-them|altogether|except|Iblīs|so-if|'
            'was|the-case|with-its-state|but|the-speech|the-preceding|non|affirmative|so-not|it-is-free|either|that|be|the-exception|continuous|'
            'or|discontinuous|so-if|it-was|continuous|was-permitted|in|the-excepted|two-ways|one-of-them|that|it-be-made|a-follower|to-the-excepted|from-it|'
            'upon|that|substitute|from-it|substitute-of|part|from|whole|with|the-Basrans|or|conjunction-of|sequence|with|the-Kufans|'
            'the-second|that|it-be-accusative|upon|origin-of|the-chapter|and-it-is|Arabic|good|and-the-apposition|is-better|than-it|and-we-mean|by-non|the-affirmation|'
            'the-negation|and-the-prohibition|and-the-interrogation|example-of|the-negation|His-saying|Most-High|not|they-did-it|except|a-few|of-them|and-read|the-Seven|other-than|'
            'Ibn|ʿĀmir|with-the-nominative|upon|the-substitution|from|the-wāw|in|not|they-did-it|and-read|Ibn|ʿĀmir|alone|with-the-accusative|'
            'upon|the-exception|and-example-of|the-prohibition|His-saying|Most-High|and-not|turn-back|from-you|anyone|except|your-wife|read|Abū|ʿAmr|'
            'and-Ibn|Kathīr|with-the-nominative|upon|the-substitution|from|anyone|and-read|the-rest|with-the-accusative|upon|the-exception|and-in-it|two-ways|one-of-them|'
            'that|it-be|excepted|from|anyone|and-came|reading-of|the-majority|upon|the-way|the-outweighed|because|source-of|the-reading|is-the-transmission|'
            'not|the-opinion|and-the-second|that|it-be|excepted|from|your-family|so-upon|this|is|the-accusative|obligatory|and-example-of|the-interrogation|'
            'His-saying|Most-High|and-who|despairs|from|mercy-of|his-Lord|except|the-misguided|read|all|with-the-nominative|upon|the-substitution|from|'
            'the-pronoun|in|despairs|and-if|were-read|the-misguided-acc|with-the-accusative|upon|the-exception|surely-permitted|but|the-reading|is-a-sunnah|followed'
        ),
    ),
    (
        57,
        2,
        'If the exception is discontinuous (munqaṭiʿ), the people of the Ḥijāz make the accusative obligatory, saying "mā fīhā aḥadun illā ḥimāran" (no one is in it except a donkey); and the Revelation came down in their dialect: Allah Most High says, "They have no knowledge of it except the following of conjecture (illā ittibāʿa al-ẓanni)." Banū Tamīm permit both accusative and substitution, reading "illā ittibāʿu al-ẓanni" in the nominative as a substitute for "al-ʿilm" according to its underlying grammatical position (maḥall). It is not permissible to read it in the genitive as a substitute for its overt form, because what puts "al-ʿilm" in the genitive is redundant "min," while "ittibāʿ al-ẓann" is definite and affirmative — and redundant "min" governs only negated or questioned indefinite nouns. Both contexts appear together in His saying, Most High: "You do not see in the creation of the Most Merciful any discrepancy; so return your gaze — do you see any fissures?" Whenever the mustathnā precedes the mustathnā minhu, making it accusative is obligatory without exception — whether discontinuous ("mā fīhā illā ḥimāran aḥadun") or continuous ("mā qāma illā Zaydan al-qawmu"), as al-Kumayt said: "I have no faction except the family of Aḥmad (illā āla Aḥmada), and I have no path except the path of truth (illā madhhaba al-ḥaqqi)."',
        (
            'and-if|was|the-exception|discontinuous|so-people-of|the-Ḥijāz|obligate|the-accusative|so-they-say|not|in-it|anyone|except|a-donkey|and-in-their-dialect|'
            'came|the-Revelation|said|Allah|Most-High|not|to-them|with-it|of|knowledge|except|following-of|the-conjecture|and-Banū|Tamīm|'
            'permit|the-accusative|and-the-substitution|and-they-read|except|following-of|the-conjecture|with-the-nominative|upon|that|substitute|from|the-knowledge|by-consideration-of|the-position|'
            'and-not|is-permitted|that|it-be-read|with-the-genitive|upon|the-substitution|from-it|by-consideration-of|the-wording|because|the-genitive-governor|for-it|is-min|the-redundant|'
            'and-following-of|the-conjecture|is-definite|affirmative|and-min|the-redundant|not|governs|except|in|the-indefinites|the-negated|or|the-questioned|about-them|'
            'and-indeed|they-two-gathered|in|His-saying|Most-High|not|you-see|in|creation-of|the-Most-Merciful|of|discrepancy|so-return|the-gaze|whether|'
            'you-see|of|fissures|and-when|preceded|the-excepted|upon|the-excepted|from-it|was-obligatory|its-accusative|absolutely|i.e.|alike|was|'
            'the-exception|discontinuous|like|not|in-it|except|a-donkey|anyone|or|continuous|like|not|stood|except|Zayd|'
            'the-people|said|al-Kumayt|and-not-for-me|except|family-of|Aḥmad|a-faction|and-not-for-me|except|path-of|the-truth|a-path'
        ),
    ),
    (
        57,
        3,
        'Apposition (ittibāʿ) is disallowed in that case only because a follower (tābiʿ) cannot precede its head (matbūʿ). And if the statement preceding "illā" is incomplete (ghayr tāmm) — meaning the mustathnā minhu is not mentioned — then the noun mentioned after "illā" receives whatever case it would deserve if "illā" were absent. Thus you say "mā qāma illā Zaydun" (nominative, like "mā qāma Zaydun"), "mā raʾaytu illā Zaydan" (accusative, like "mā raʾaytu Zaydan"), and "mā marartu illā bi-Zaydin" (genitive, like "mā marartu bi-Zaydin"). This is called "voided/focused exception" (istithnāʾ mufarragh), because what precedes "illā" has been freed to govern what follows it without being occupied by governing what it normally requires. In all such cases, the exception is implicitly from an elided general noun: "mā qāma illā Zaydun" is estimated as "mā qāma aḥadun illā Zaydun," and likewise the rest.',
        (
            'and-only|was-prevented|the-apposition|in|that|because|the-follower|not|precedes|upon|the-followed|and-if|was|the-speech|the-preceding|'
            'upon|illā|non|complete|and-we-mean|by-it|that-not|be|the-excepted|from-it|mentioned|so-indeed|the-noun|the-mentioned|the-occurring|'
            'after|illā|is-given|what|it-deserves|if|not|was-found|illā|so-it-is-said|not|stood|except|Zayd|with-the-nominative|'
            'as|it-is-said|not|stood|Zayd|and-not|I-saw|except|Zayd|with-the-accusative|as|it-is-said|not|I-saw|Zayd|'
            'and-not|I-passed|except|by-Zayd|with-the-genitive|as|it-is-said|not|I-passed|by-Zayd|and-is-named|that|exception|voided|because|'
            'what|before|illā|indeed|became-free|to-seek|what|is-after-it|and-not|was-occupied|from-it|by-governing|in-what|it-requires|and-the-exception|'
            'in|that|all-of-it|is-from|a-noun|general|elided|so-estimation-of|not|stood|except|Zayd|is-not|stood|anyone|'
            'except|Zayd|and-thus|the-rest'
        ),
    ),
    # ------------------------------------------------------------------
    # Chapter 59 (index 58): المستثنى بغير وسوى وبخلا وعدا وحاشا وما خلا وما عدا وليس ولا يكون
    # ------------------------------------------------------------------
    (
        58,
        1,
        'The tools other than "illā" by which exception is made fall into three classes: what always governs the genitive, what always governs the accusative, and what sometimes governs the genitive and sometimes the accusative. First, what always governs the genitive is "ghayr" and "siwā": you say "qāma al-qawmu ghayra Zaydin" and "qāma al-qawmu siwā Zaydin," putting "Zayd" in the genitive in both. "Ghayr" itself takes whatever inflection the noun after "illā" would deserve in that same sentence: you say "qāma al-qawmu ghayra Zaydin" (accusative "ghayra," just as "illā Zaydan"), "mā qāma al-qawmu ghayra Zaydin / ghayru Zaydin" (accusative and nominative, just as "illā Zaydan / illā Zaydun"), and "mā qāma al-qawmu ghayra ḥimārin" (accusative according to the Ḥijāzīs, and accusative or nominative according to the Tamīmīs) — and measure the rest accordingly. Such too is the ruling of "siwā," contrary to Sībawayh, who claimed it must always be accusative as an adverb (ẓarf). Second, what only governs the accusative comprises four items: "laysa," "lā yakūnu," "mā khalā," and "mā ʿadā." You say "qāmū laysa Zaydan," "lā yakūnu Zaydan," "mā khalā Zaydan," and "mā ʿadā Zaydan." In the hadith: "Whatever causes the blood to flow and has the name of Allah mentioned over it, eat — except tooth and claw (laysa al-sinna wa-l-ẓufra)"; and Labīd said: "Truly, everything besides Allah (mā khalā Allāha) is vain, and every bliss will inevitably vanish." The accusative after "laysa" and "lā yakūnu" is their predicate, with their subject obligatorily latent in them; after "mā khalā" and "mā ʿadā" it is their direct object, with the subject latent in them. Third, what sometimes governs the genitive and sometimes the accusative comprises three items: "khalā," "ʿadā," and "ḥāshā," because they can be either prepositions or past-tense verbs. If you construe them as prepositions, you put the mustathnā in the genitive with them; if you construe them as verbs, you put it in the accusative as their direct object, estimating their subject as a latent pronoun within them.',
        (
            'the-tools|which|is-excepted|by-them|other-than|illā|are-three|divisions|what|puts-genitive|always|and-what|puts-accusative|always|and-what|'
            'puts-genitive|sometimes|and-puts-accusative|another|so-as-for|which|puts-genitive|always|so-ghayr|and-siwā|you-say|stood|the-people|other-than|Zayd|'
            'and-stood|the-people|besides|Zayd|with-genitive-of|Zayd|in-them-two|and-is-inflected|ghayr|itself|by-what|deserves-it|the-noun|the-occurring|after|'
            'illā|in|that|the-speech|so-you-say|stood|the-people|other-than|Zayd|with-accusative-of|ghayr|as|you-say|stood|the-people|'
            'except|Zayd|with-accusative-of|Zayd|and-you-say|not|stood|the-people|other-than|Zayd|and-other-than|Zayd|with-the-accusative|and-the-nominative|as|'
            'you-say|not|stood|the-people|except|Zayd|and-except|Zayd|and-you-say|not|stood|the-people|other-than|a-donkey|with-the-accusative|'
            'with|the-Ḥijāzīs|and-with-the-accusative|or|the-nominative|with|the-Tamīmīs|and-upon|that|measure|and-thus|ruling-of|siwā|contrary|to-Sībawayh|'
            'for-indeed-he|claimed|that-it-is|obligatory-of|the-accusative|upon|the-adverbiality|always|the-second|what|puts-accusative|only|and-it-is|four|laysa|'
            'and-not|yakūnu|and-mā|khalā|and-mā|ʿadā|you-say|they-stood|laysa|Zayd|and-not|yakūnu|Zayd|and-mā|khalā|'
            'Zayd|and-mā|ʿadā|Zayd|and-in|the-hadith|what|made-flow|the-blood|and-was-mentioned|name-of|Allah|upon-it|so-eat|laysa|'
            'the-tooth|and-the-claw|and-said|Labīd|truly|every|thing|mā|khalā|Allah|is-vain|and-every|bliss|no|escape|is-vanishing|'
            'and-its-accusative|after|laysa|and-not|yakūnu|is-upon|that-it-is|their-predicate|and-their-subject|is-latent|in-them-two|i.e.|obligatorily|and-its-accusative|'
            'after-mā|khalā|and-mā|ʿadā|is-upon|that-it-is|their-object|and-the-doer|is-latent|in-them-two|the-third|what|puts-genitive|sometimes|and-puts-accusative|'
            'another|and-it-is|three|khalā|and-ʿadā|and-ḥāshā|and-that|because-they|are|particles-of|genitive|and-verbs|past|so-if|you-estimated-them|'
            'particles|you-put-genitive|by-them|the-excepted|and-if|you-estimated-them|verbs|you-put-it-accusative|by-them|upon|the-objecthood|and-you-estimated|the-doer|implied|in-them'
        ),
    ),
    # ------------------------------------------------------------------
    # Chapter 61 (index 60): حروف الجر
    # ------------------------------------------------------------------
    (
        60,
        0,
        'Once the discussion of the nominatives and accusatives concluded, I turned to the genitives (majrūrāt), dividing them into two classes: genitive by a particle and genitive by annexation (iḍāfah). I began with genitive by a particle because it is the default (aṣl). There are twenty prepositions, of which I omitted seven: "khalā," "ʿadā," "ḥāshā," "laʿalla," "matā," "kay," and "lawlā." I omitted the first three only because I had already mentioned them under exception, dispensing with repeating them; and I omitted the remaining four because of their rarity/irregularity — for "laʿalla" is used to govern the genitive only by ʿUqayl, as their poet said: "May Allah (laʿalla Allāhi) favor you over us with something, since your mother is sharīm!"',
        (
            'when|concluded|the-speech|upon|mention-of|the-nominatives|and-the-accusatives|I-began|in|mention-of|the-genitives|and-I-divided|the-genitives|to|two-divisions|'
            'genitive|by-the-particle|and-genitive|by-the-annexation|and-I-started|with-the-genitive|by-the-particle|because-it-is|the-origin|and-the-particles|the-genitive|are-twenty|particles|I-dropped|from-them|'
            'seven|and-they-are|khalā|and-ʿadā|and-ḥāshā|and-laʿalla|and-matā|and-kay|and-lawlā|and-only|I-dropped|from-them|the-three|the-first|because-I|'
            'mentioned-them|in|the-exception|so-I-dispensed|with-that|from|repeating-them|and-only|I-dropped|the-four|the-remaining|for-their-rarity|and-that|because|laʿalla|'
            'not|governs-gen-by-it|except|ʿUqayl|said|their-poet|perhaps|Allah|favored-you|over-us|with-a-thing|that|your-mother|is-sharīm'
        ),
    ),
    (
        60,
        1,
        'And "matā" is used to govern the genitive only by Hudhayl; their poet said, describing the clouds: "They drank from the water of the sea, then rose up out of (matā) green deeps that have a roaring sound [text: natīj, for naʾīj]."',
        (
            'and-matā|not|governs-gen|by-it|except|Hudhayl|said|their-poet|describing|the-clouds|they-drank|with-water-of|the-sea|then|they-rose|'
            'from|deeps|green|for-them|a-roar'
        ),
    ),
    (
        60,
        2,
        'And "kay" governs in the genitive only interrogative "mā," namely when asking about the cause of something: "kaymah?" meaning "limah?" (why?). And "lawlā" governs in the genitive only a pronoun, in their saying "lawlāya," "lawlāka," and "lawlāhu" — which is rare; the poet said: "She gestured with her eyes from the litter: ‘Were it not for you (lawlāka) this year, I would not have gone on pilgrimage.’"',
        (
            'and-kay|not|governs-gen|by-it|except|mā|the-interrogative|and-that|in|their-saying|in|the-question|about|cause-of|the-thing|'
            'why|with-meaning-of|why|and-lawlā|not|governs-gen|by-it|except|the-pronoun|in|their-saying|if-not-me|and-if-not-you|and-if-not-him|and-it-is|'
            'rare|said|the-poet|she-gestured|with-her-two-eyes|from|the-litter|if-not-you|in|this|the-year|not|I-made-hajj'
        ),
    ),
    (
        60,
        3,
        'Al-Mubarrid denied this usage, yet this verse and its likes are proof for Sībawayh against him. The more common usage in Arabic is "lawlā anā," "lawlā anta," and "lawlā huwa"; Allah Most High says: "Had it not been for you (lawlā antum), we would surely have been believers." The aforementioned prepositions divide by letter count into: five single-letter particles (bāʾ, lām, kāf, wāw, tāʾ); four two-letter particles (min, ʿan, fī, mudh); three three-letter particles (ilā, ʿalā, mundhu); and one four-letter particle (ḥattā exclusively). They also divide into seven that govern only overt nouns (not pronouns) — wāw, tāʾ, mudh, mundhu, ḥattā, kāf, and rubba — and the rest, which govern both overt nouns and pronouns. Furthermore, those governing only overt nouns divide into: those governing only nouns of time (mudh and mundhu: "mā raʾaytuhu mudh yawmayni" or "mundhu yawmi al-jumuʿati"); that governing only indefinite nouns (rubba: "rubba rajulin ṣāliḥin"); that governing only the Name of Majesty — and sometimes "al-rabb" annexed to the Kaʿbah, or "al-Raḥmān" — namely the tāʾ of oath (Allah Most High says: "wa-tāllāhi la-akīdanna aṣnāmakum" and "tāllāhi la-qad [ātharaka] Allāhu ʿalaynā," which is frequent; they also said "ta-rabbi al-Kaʿbati la-afʿalanna kadhā," which is rare, and "ta-l-Raḥmāni la-afʿalanna kadhā," which is even rarer); and the remainder, which govern every overt noun.',
        (
            'and-denied|al-Mubarrid|its-use|and-this|the-verse|and-its-like|is-proof|for-Sībawayh|against-him|and-the-more-frequent|in|the-Arabic|if-not|I|and-if-not|'
            'you|and-if-not|he|said|Allah|Most-High|if-not|you-pl|surely-we-were|believers|and-divide|the-particles|the-mentioned|to|what|'
            'was-coined|upon|letter|one|and-it-is|five|the-bāʾ|and-the-lām|and-the-kāf|and-the-wāw|and-the-tāʾ|and-what|was-coined|upon|two-letters|'
            'and-it-is|four|min|and-ʿan|and-fī|and-mudh|and-what|was-coined|upon|three|letters|and-it-is|three|ilā|and-ʿalā|'
            'and-mundhu|and-what|was-coined|upon|four|and-it-is|ḥattā|exclusively|and-divide|also|to|what|governs-gen|the-overt|without|'
            'the-pronoun|and-it-is|seven|the-wāw|and-the-tāʾ|and-mudh|and-mundhu|and-ḥattā|and-the-kāf|and-rubba|and-what|governs-gen|the-overt|and-the-pronoun|and-it-is|'
            'the-rest|then|which|not|governs-gen|except|the-overt|divides|to|what|not|governs-gen|except|the-time|and-it-is|'
            'mudh|and-mundhu|you-say|not|I-saw-him|since|two-days|or|since|day-of|the-Friday|and-what|not|governs-gen|except|'
            'the-indefinites|and-it-is|rubba|you-say|many-a|man|righteous|and-what|not|governs-gen|except|word-of|the-Majesty|and-may|it-govern-gen|'
            'word-of|the-Lord|annexed|to|the-Kaʿbah|and-may|it-govern-gen|word-of|the-Most-Merciful|and-it-is|the-tāʾ|said|Allah|Most-High|and-by-Allah|'
            'surely-I-will-plot-against|your-idols|by-Allah|surely-indeed|Allah|over-us|and-it-is|frequent|and-they-said|by-Lord-of|the-Kaʿbah|surely-I-will-do|such|and-it-is|rare|'
            'and-they-said|by-the-Most-Merciful|surely-I-will-do|such|and-it-is|rarer|and-what|governs-gen|every|overt|and-it-is|the-remaining'
        ),
    ),
    # ------------------------------------------------------------------
    # Chapter 62 (index 61): المجرور بالإضافة (title OCR: المجروف بالإضافة)
    # ------------------------------------------------------------------
    (
        61,
        1,
        'Having finished discussing the genitive by a particle, I began discussing the genitive by annexation (iḍāfah), dividing it into two types. The first is that the annexed noun (muḍāf) is not an adjective/participle (ṣifah) whose dependent (maʿmūl) is the annexed-to noun (muḍāf ilayhi). This yields three configurations: (1) both are absent, like "ghulāmu Zaydin" (Zayd’s servant); (2) the muḍāf is a ṣifah, yet the muḍāf ilayhi is not its object/dependent, like "kātibu al-qāḍī" (the judge’s scribe) and "kāsibu ʿiyālihi" (the provider for his family); and (3) the muḍāf ilayhi is a dependent of the muḍāf, yet the muḍāf is not a ṣifah, like "ḍarbu al-liṣṣi" (the striking of the thief). In all these types, the annexation is called semantic annexation (iḍāfah maʿnawiyyah), because it imparts a semantic benefit: definiteness (taʿrīf) when the muḍāf ilayhi is definite (like "ghulāmu Zaydin"), and specification (takhṣīṣ) when it is indefinite (like "ghulāmu imraʾatin"). Furthermore, this annexation falls into three meanings: (1) on the sense of "fī" (in), when the muḍāf ilayhi is a container/time-place (ẓarf) for the muḍāf, as in "bal makru al-layli" (rather, the plotting of [in] the night); (2) on the sense of "min" (of/from), when the muḍāf ilayhi is a whole/material encompassing the muḍāf and can rightly be predicated of it, like "khātamu ḥadīdin" (a ring of iron) and "bābu sājin" (a door of teak) — unlike "yadu Zaydin" (Zayd’s hand), since one cannot rightly predicate of the hand that it is Zayd; and (3) on the sense of "lām" (belonging to), in all remaining cases, like "ghulāmu Zaydin" and "yadu Zaydin." The second type is that the muḍāf is a ṣifah and the muḍāf ilayhi is a dependent of that ṣifah. This also has three forms: annexation of the active participle ("hādhā ḍāribu Zaydin al-āna aw ghadan"), of the passive participle ("hādhā maʿmūru al-dāri al-āna aw ghadan"), and of the assimilated adjective ("hādhā rajulun ḥasanu al-wajhi"). It is called verbal/formal annexation (iḍāfah lafẓiyyah), because it imparts a formal benefit — namely lightness (takhfīf), since "ḍāribu Zaydin" is lighter than "ḍāribun Zaydan," and similarly the rest — and imparts neither definiteness nor specification. For this reason "hadyan" (an indefinite sacrificial offering) is validly qualified by "bāligha" despite its annexation to the definite noun in His saying, Most High: "hadyan bāligha al-Kaʿbati" (an offering reaching the Kaʿbah); and "thāniya" validly occurs as a ḥāl despite its annexation to a definite noun in His saying, Most High: "thāniya ʿiṭfihi" (turning his side). Annexation never combines with tanwīn, nor with a nūn following the inflectional vowel, nor with "al-" except in cases like "al-ḍāribā Zaydin," "al-ḍāribū Zaydin," "al-ḍāribu al-rajuli," "al-ḍāribu raʾsi al-jānī," and "al-rajulu al-ḍāribu ghulāmihi."',
        (
            'when|I-finished|from|mention-of|the-genitive|by-the-particle|I-began|in|mention-of|the-genitive|by-the-annexation|and-I-divided-it|to|two-divisions|one-of-them|'
            'that|not|be|the-annexed|an-adjective|and-the-annexed|to-it|a-dependent|for-it|and-emerges|from|that|three|forms|one-of-them|'
            'that|are-negated|the-two-matters|together|like|servant-of|Zayd|and-the-second|that|be|the-annexed|an-adjective|and-not|be|the-annexed|'
            'to-it|an-object|to-that|the-adjective|like|scribe-of|the-judge|and-earner-of|his-family|and-the-third|that|be|the-annexed|to-it|a-dependent|'
            'to-the-annexed|and-is-not|the-annexed|an-adjective|like|striking-of|the-thief|and-these|the-types|all-of-them|is-named|the-annexation|in-them|annexation|semantic|'
            'and-that|because-it|imparts|a-matter|semantic|and-it-is|the-definiteness|if|was|the-annexed|to-it|definite|like|servant-of|Zayd|'
            'and-the-specification|if|was|the-annexed|to-it|indefinite|like|servant-of|a-woman|then|indeed|this|the-annexation|is-upon|three|'
            'divisions|one-of-them|that|it-be|upon|meaning-of|fī|and-that|when|was|the-annexed|to-it|a-container|for-the-annexed|like|'
            'rather|plotting-of|the-night|the-second|that|it-be|upon|meaning-of|min|and-that|when|was|the-annexed|to-it|a-whole|'
            'for-the-annexed|and-is-valid|the-predicating|with-it|about-it|like|ring-of|iron|and-door-of|teak|contrary-to|like|hand-of|Zayd|for-indeed-it|'
            'not|is-valid|that|it-be-predicated|about|the-hand|that-it-is|Zayd|the-third|that|it-be|upon|meaning-of|the-lām|and-that|'
            'in-what|remained|like|servant-of|Zayd|and-hand-of|Zayd|the-division|the-second|that|be|the-annexed|an-adjective|and-the-annexed|to-it|'
            'a-dependent|to-that|the-adjective|and-for-this|also|three|forms|annexation-of|noun-of|the-doer|like|this|striker-of|Zayd|now|'
            'or|tomorrow|and-annexation-of|noun-of|the-object|like|this|inhabited-of|the-house|now|or|tomorrow|and-annexation-of|the-adjective|the-assimilated|'
            'to-noun-of|the-doer|like|this|a-man|handsome-of|the-face|and-is-named|annexation|formal|because-it|imparts|a-matter|formal|and-it-is|'
            'the-lightness|do-not|you-see|that|your-saying|striker-of|Zayd|is-lighter|than|your-saying|striking|Zayd|and-thus|the-rest|and-not|'
            'imparts|definiteness|and-not|specification|and-for-this|was-valid|describing|offering|with|reaching|with|its-annexation|to|the-definite|in|'
            'His-saying|Most-High|offering|reaching-of|the-Kaʿbah|and-was-valid|coming-of|turning|as-a-ḥāl|with|its-annexation|to|the-definite|in|His-saying|'
            'Most-High|turning-of|his-side|and-not|combines|the-annexation|tanwīn|and-not|a-nūn|following|to-the-declension|absolutely|and-not|al|except|'
            'in|like|the-two-strikers-of|Zayd|and-the-strikers-of|Zayd|and-the-striker-of|the-man|and-the-striker-of|head-of|the-culprit|and-the-man|the-striker-of|his-servant'
        ),
    ),
    (
        61,
        2,
        'Know that annexation (iḍāfah) never combines with tanwīn, nor with the nūn following the inflectional vowel, nor with the definite article "al-." You say "jāʾanī ghulāmun yā hādhā" with tanwīn; when you annex it, you say "jāʾanī ghulāmu Zaydin," dropping the tanwīn — because tanwīn indicates completeness of the noun while annexation indicates its incompleteness, and a thing cannot be both complete and incomplete. You say "jāʾanī muslimāni wa-muslimūna"; when you annex them, you say "muslimāka wa-muslimūka," dropping the nūn. Allah Most High says: "wa-l-muqīmī al-ṣalāti" (and the establishers of prayer), "innakum la-dhāʾiqū al-ʿadhābi" (indeed you will taste the punishment), and "innā mursilū al-nāqati" (indeed We are senders of the she-camel) — originally "al-muqīmīna," "la-dhāʾiqūna," and "mursilūna." The reason for dropping the nūn is the same reason as for dropping tanwīn, since the nūn stands in place of tanwīn. I restricted the nūn to "following the inflectional vowel" to exclude the nūn of the singular and the broken plural, such as the nūns of "ḥīn" and "shayāṭīn," for those are followed by the inflectional vowel, not following it: you say "hādhā ḥīnun yā fatā" and "hāʾulāʾi shayāṭīnu yā fatā," finding their inflection to be a ḍammah placed after the nūn; when you annex them, you say "ātīka ḥīna ṭulūʿi al-shamsi" and "hāʾulāʾi shayāṭīnu al-insi," retaining the nūn in both because it is followed by the inflectional vowel, not following it. As for "al-," you say "jāʾa al-ghulāmu," and when you annex it you say "jāʾa ghulāmu Zaydin," because "al-" confers definiteness and annexation confers definiteness; had you said "al-ghulāmu Zaydin," you would have combined two markers of definiteness on a single noun, which is disallowed. Excepted from the "al-" rule is when the muḍāf is a ṣifah, the muḍāf ilayhi is its dependent, and one of five conditions is present — then combining "al-" and annexation is permitted: (1) the muḍāf is dual ("al-ḍāribā Zaydin"); (2) the muḍāf is a sound masculine plural ("al-ḍāribū Zaydin"); (3) the muḍāf ilayhi carries "al-" ("al-ḍāribu al-rajuli"); (4) the muḍāf ilayhi is annexed to a word carrying "al-" ("al-ḍāribu raʾsi al-rajuli"); or (5) the muḍāf ilayhi is annexed to a pronoun referring back to a word carrying "al-" ("marartu bi-l-rajuli al-ḍāribi ghulāmihi").',
        (
            'know|that|the-annexation|not|combines|with|the-tanwīn|and-not|with|the-nūn|the-following|to-the-declension|and-not|with|the-alif|'
            'and-the-lām|you-say|came-to-me|a-servant|O|this|so-you-nunate|and-when|you-annex|you-say|came-to-me|servant-of|Zayd|so-you-drop|the-tanwīn|'
            'and-that|because-it|indicates|upon|completeness-of|the-noun|and-the-annexation|indicates|upon|its-incompleteness|and-not|is|the-thing|complete|incomplete|'
            'and-you-say|came-to-me|two-Muslims|and-Muslims|so-when|you-annexed|you-said|your-two-Muslims|and-your-Muslims|so-you-drop|the-nūn|said|Allah|Most-High|and-establishers-of|'
            'the-prayer|indeed-you|surely-tasters-of|the-punishment|indeed-We|send-(pt1)|ers-of-(pt2)|the-she-camel|and-the-origin|the-establishers|and-the-tasters|and-senders|and-the-cause|in|deletion-of|'
            'the-nūn|is-it|the-cause|in|deletion-of|the-tanwīn|for-its-being|standing|place-of|the-tanwīn|and-only|I-restricted|the-nūn|by-its-being|following|'
            'to-the-declension|guarding|from|two-nūns-of|the-singular|and-plural-of|the-breaking|and-likewise|like-two-nūns-of|time|and-devils|for-indeed-they|are-followed-dual|by-the-declension|following-dual|'
            'to-it|you-say|this|a-time|O|youth|and-these|devils|O|youth|so-you-find|their-two-declensions|with-a-ḍammah|occurring|after|'
            'the-nūn|so-when|you-annexed|you-said|I-come-to-you|time-of|rising-of|the-sun|and-these|devils-of|the-mankind|with-retaining|the-nūn|in-them-two|because-it-is|'
            'followed|by-the-declension|not|following|to-it|and-as-for|the-alif|and-the-lām|for-indeed-you|you-say|came|the-servant|so-when|you-annexed|you-said|'
            'came|servant-of|Zayd|and-that|because|the-alif|and-the-lām|are-for-definiteness|and-the-annexation|is-for-definiteness|so-if|you-said|the-servant|Zayd|you-combined|'
            'upon|the-noun|two-definitenesses|and-that|not|is-permitted|and-is-excepted|from|issue-of|the-alif|and-the-lām|that|be|the-annexed|an-adjective|'
            'and-the-annexed|to-it|a-dependent|to-that|the-adjective|and-in|the-issue|one|from|five|matters|are-mentioned|so-then|is-permitted|that|'
            'it-be-combined|between|the-alif|and-the-lām|and-the-annexation|one-of-them|that|be|the-annexed|dual|like|the-two-strikers-of|Zayd|the-second|that|'
            'be|the-annexed|plural-of|masculine|sound|like|the-strikers-of|Zayd|the-third|that|be|the-annexed|to-it|with-the-alif|and-the-lām|'
            'like|the-striker-of|the-man|the-fourth|that|be|the-annexed|to-it|annexed|to|what|in-it|the-alif|and-the-lām|like|'
            'the-striker-of|head-of|the-man|the-fifth|that|be|the-annexed|to-it|annexed|to|a-pronoun|returning|upon|what|in-it|'
            'the-alif|and-the-lām|like|I-passed|by-the-man|the-striker-of|his-servant'
        ),
    ),
    # ------------------------------------------------------------------
    # Chapter 64 (index 63): الأول اسم الفعل
    # ------------------------------------------------------------------
    (
        63,
        0,
        'This chapter is devoted to the nouns that perform the grammatical work of their corresponding verbs; they are seven. The first is the verbal noun (ism al-fiʿl), which divides into three types: (1) what names a past-tense verb, like "hayhāta" meaning "baʿuda" (it is far off!), as the poet said: "Far off, how far off is al-ʿAqīq and whoever is in it! And far off is a close friend [text: khayl, for khill] in al-ʿAqīq whom we meet!"; (2) what names an imperative verb, like "ṣah" meaning "uskut" (hush!), and in the hadith: "When you say to your companion [text: li-ṣāḥika, for li-ṣāḥibika] while the imam is preaching, ‘Ṣah!’ you have engaged in idle talk" — so it appears in some transmissions; and (3) what names a present-tense verb, like "way" meaning "aʿjabu" (I marvel!), as Allah Most High says: "way-kaʾannahu lā yufliḥu al-kāfirūna" (Ah, how remarkable that the disbelievers do not succeed! [text omits initial wāw]), meaning "I marvel at the disbelievers’ lack of success." One also says "wā," as the poet said: "How wonderful (wā) — may my father be ransomed for you! — and your cool, glistening mouth, as though saffron/zarnab were dusted [text: ḍarra, for dharra] over it"; and "wāhā," as the poet said: "How I long (wāhā) for Salmā, then how I long, how I long! Would that her eyes and her mouth were ours!"',
        (
            'this|the-chapter|is-set-up|for-the-nouns|which|work|work-of|their-verbs|and-they-are|seven|one-of-them|noun-of|the-verb|and-it-is|upon|'
            'three|divisions|what|is-named|by-it|the-past|like|hayhāta|with-meaning-of|was-far|said|the-poet|so-hayhāta|hayhāta|al-ʿAqīq|'
            'and-who|in-it|and-hayhāta|friend|in-al-ʿAqīq|we-meet-them|and-what|is-named|by-it|the-command|like|ṣah|with-meaning-of|be-silent|and-in|'
            'the-hadith|when|you-said|to-your-companion|and-the-imam|is-preaching|ṣah|so-indeed|you-spoke-idly|thus|came|in|some|the-chains|and-what|'
            'is-named|by-it|the-present|like|way|with-meaning-of|I-marvel|said|Allah|Most-High|way-as-though-it|not|succeed|the-disbelievers|i.e.|'
            'I-marvel|at-lack-of|success-of|the-disbelievers|and-it-is-said|in-it|wā|said|the-poet|wā|by-my-father|you|and-your-mouth|the-glistening|as-though|'
            'was-dusted|upon-it|the-zarnab|and-wāhā|said|the-poet|wāhā|for-Salmā|then|wāhā|wāhā|O|would-that|her-two-eyes|for-us|'
            'and-her-mouth'
        ),
    ),
    (
        63,
        1,
        'Among the rulings of the verbal noun (ism al-fiʿl) is that it cannot follow its dependent (maʿmūl). Thus in "ʿalayka Zaydan" (meaning "ilzam Zaydan," stick to Zayd), you may not say "Zaydan ʿalayka" — contrary to al-Kisāʾī, who permitted it, citing His saying, Most High: "kitāba Allāhi ʿalaykum" (the decree of Allah upon you), claiming it means "ʿalaykum kitāba Allāhi," i.e., "adhere to it." According to the Basrans, however, "kitāba Allāhi" is a maṣdar whose governing verb is elided, and "ʿalaykum" is a prepositional phrase attached either to it or to the implied governor, estimated as: "kataba Allāhu dhālika kitāban ʿalaykum" (Allah decreed that as a decree upon you) — indicated by His saying "ḥurrimat ʿalaykum" (forbidden to you), since prohibition entails decreeing. Another ruling is that when it signifies a request (ṭalab), putting a present-tense verb into the jussive in its response is permissible: you say "nazāli nuḥaddithka" (come down, and we will tell you) in the jussive, just as you say "inzil nuḥaddithka." And the poet said:',
        (
            'and-from|rulings-of|noun-of|the-verb|that-it|not|comes-after|from|its-dependent|so-not|is-permitted|in|upon-you|Zayd|with-meaning-of|'
            'adhere-to|Zayd|that|it-be-said|Zayd|upon-you|contrary|to-al-Kisāʾī|for-indeed-he|permitted-it|arguing|upon-it|by-His-saying|Most-High|decree-of|'
            'Allah|upon-you|claiming|that|its-meaning|upon-you|decree-of|Allah|i.e.|adhere-to-it|and-with|the-Basrans|that|decree-of|Allah|'
            'is-a-maṣdar|elided-of|the-governor|and-upon-you|is-prepositional|and-genitive|attached|to-it|or|to-the-governor|the-estimated|and-the-estimation|decreed|Allah|that|'
            'as-a-decree|upon-you|and-indicated|upon|that|the-estimated|His-saying|Most-High|were-forbidden|upon-you|because|the-prohibition|entails|the-decreeing|and-from|'
            'its-rulings|that-it|when|was|indicating|upon|the-request|was-permitted|jussive-of|the-present|in|its-response|you-say|nazāli|we-tell-you|'
            'with-the-jussive|as|you-say|descend|we-tell-you|and-said|the-poet'
        ),
    ),
    (
        63,
        2,
        'And his saying [text: "wa-qawlī," for "wa-qawluhu"]: "Whenever it [the soul] heaves and swells, stand firm (makānaki)! You will be praised or find rest [text: tastarījī, for tastarīḥī]." Originally "makānaki" is an adverb of place; it was then transferred from that meaning and made a verbal noun meaning "uthbutī" (stand firm!). And "taḥmadī" is a present-tense verb put in the jussive in its response, its jussive sign being deletion of the nūn.',
        (
            'and-my-saying|whenever|it-heaved|and-swelled|in-your-place|you-will-be-praised|or|find-rest|so|makānaki|in|the-origin|is-adverb-of|place|then|'
            'it-was-transferred|from|that|the-meaning|and-made|a-noun|for-the-verb|and-its-meaning|stand-firm-f|and-his-saying|taḥmadī|is-present|jussive|in|its-response|'
            'and-sign-of|its-jussive|is-deletion-of|the-nūn'
        ),
    ),
    (
        63,
        3,
        'Another ruling is that it does not put a verb after "fa-" into the subjunctive in its response: you do not say "makānaki fa-taḥmadī" or "ṣah fa-tuḥaddithaka" [often "fa-nuḥaddithaka"] — contrary to al-Kisāʾī. I already presented this ruling at the beginning of the primer, so I did not need to repeat it here.',
        (
            'and-from|its-rulings|that-it|not|puts-subjunctive|the-verb|after|the-fāʾ|in|its-response|not|you-say|makānaki|so-you-are-praised|and-ṣah|'
            'so-it-tells-you|contrary|to-al-Kisāʾī|and-indeed|I-preceded|this|the-ruling|in|front-of|the-primer|so-not|I-needed|to|repeating-it|here'
        ),
    ),
    # ------------------------------------------------------------------
    # Chapter 65 (index 64): الثاني المصدر
    # ------------------------------------------------------------------
    (
        64,
        1,
        'The second type of noun that acts like a verb is the verbal noun (al-maṣdar), which is a noun denoting the event/action running alongside the verb, such as "al-ḍarb" (striking) and "al-ikrām" (honoring). It operates only under eight conditions. First, it must be valid to replace it with a verb accompanied by "an" or by "mā." An example of the first is "aʿjabanī ḍarbuka Zaydan" (your striking Zayd pleased me) and "yuʿjibunī ḍarbuka ʿAmran" (your striking ʿAmr pleases me): you can validly say in place of the first "aʿjabanī an ḍarabta Zaydan," and in place of the second "yuʿjibunī an taḍriba ʿAmran." An example of the second is "yuʿjibunī ḍarbuka Zaydan al-āna" (your striking Zayd right now pleases me): here neither "an ḍarabta" (past) nor "an taḍriba" (future) can replace it, yet you may validly put "mā taḍribu" in its place, intending "mā" al-maṣdariyyah — like it in His sayings, Most High: "bi-mā raḥubat" and "waddū mā ʿanittum" (meaning "bi-raḥbihā" and "ʿanatakum"). In "ḍarban Zaydan" (strike Zayd!), you may not hold that "Zaydan" is governed by "ḍarban" — contrary to a group [text: li-qawlin, for li-qawmin] of grammarians — because the maṣdar here is replaced by the verb alone without "an" or "mā" ("iḍrib Zaydan"), so "Zaydan" is governed instead by the elided verb governing "ḍarban." Likewise, in "marartu bi-Zaydin fa-idhā lahu ṣawtun ṣawta ḥimārin," you may not put the second "ṣawt" in the accusative by the first "ṣawt," because no verb (with or without a maṣdar particle) can replace the first: the meaning rejects that, since what is meant is that you passed him while he was already in a state of braying, not that he initiated braying upon your passing. The second condition is that it not be diminutive: you cannot say "aʿjabanī ḍuraybuka Zaydan," and grammarians do not dispute this. Some analogized the pluralized maṣdar to it and barred its governance — likening both to each other as diverging from the verb — while many permitted its governance, citing verses like: "You promised — and breaking promises was your nature — like the promises of ʿUrqūb to his brother in Yathrib [text: bi-Yatrib]."',
        (
            'the-type|the-second|from|the-nouns|the-working|work-of|the-verb|the-maṣdar|and-it-is|the-noun|the-indicating|upon|the-event|the-running|upon|'
            'the-verb|like-the-striking|and-the-honoring|and-only|it-works|with-eight|conditions|one-of-them|that|it-be-valid|that|takes|its-place|a-verb|with|'
            'an|or|a-verb|with|mā|so-the-first|like-your-saying|pleased-me|your-striking|Zayd|and-pleases-me|your-striking|ʿAmr|for-indeed-it|is-valid|'
            'that|you-say|place-of|the-first|pleased-me|that|you-struck|Zayd|and-place-of|the-second|pleases-me|that|you-strike|ʿAmr|and-the-second|'
            'like|pleases-me|your-striking|Zayd|now|so-this|not|is-possible|that|takes|its-place|that|you-struck|because-it|is-for-the-past|'
            'and-not|that|you-strike|because-it|is-for-the-future|but|is-permitted|that|you-say|in|its-place|what|you-strike|and-you-intend|by-mā|'
            'the-maṣdariyyah|its-like|in|His-saying|Most-High|with-what|was-spacious|and-His-saying|Most-High|they-wished|what|you-suffered|i.e.|by-its-spaciousness|and-your-hardship|'
            'and-not|is-permitted|in|your-saying|striking|Zayd|that|you-believe|that|Zayd|is-dependent|to-striking|contrary|to-a-view|from|'
            'the-grammarians|because|the-maṣdar|here|only|takes|its-place|the-verb|alone|without|an|and-mā|you-say|strike|Zayd|'
            'and-only|Zayd|is-accusative|by-the-verb|the-elided|the-accusative-governor|to-the-maṣdar|and-not|is-permitted|in|like|I-passed|by-Zayd|so-behold|to-him|'
            'a-sound|sound-of|a-donkey|that|you-put-accusative|sound|the-second|by-sound|the-first|because-it|not|takes|place-of|the-first|a-verb|'
            'not|with|a-particle|maṣdariyyah|and-not|without-it|because|the-meaning|refuses|that|because|the-intended|that-you|passed|by-him|'
            'and-he|in|state-of|his-sounding|not|that-he|initiated|the-sounding|at|your-passing|by-him|the-condition|the-second|that|not|'
            'it-be|diminutive|so-not|is-permitted|pleased-me|your-little-striking|Zayd|and-not|differ|the-grammarians|in|that|and-analogized|upon|that|'
            'some-of-them|the-maṣdar|the-pluralized|so-prevented|its-governing|carrying|for-it|upon|the-diminutive|because|each|of-them-two|is-divergent|from-the-verb|and-permitted|'
            'many|of-them|its-governing|and-they-argued|by-like|his-saying|you-promised|and-was|the-reneging|from-you|a-nature|promises-of|ʿUrqūb|his-brother|in-Yathrib'
        ),
    ),
    (
        64,
        2,
        'Third, it must not be a pronoun: you do not say "ḍarbī Zaydan ḥasanun wa-huwa ʿAmran qabīḥun" (my striking Zayd is good, and it [striking] ʿAmr is ugly), because it lacks the wording of the verb. The Kufans permitted it, citing the verse: "War is nothing except what you have known and tasted, and talk concerning it (wa-mā huwa ʿanhā) is not conjecture" — meaning "talk concerning it (al-ḥadīthu ʿanhā)" — claiming "ʿanhā" attaches to the pronoun. Yet this verse is rare and open to reinterpretation, so no rule is built upon it. Fourth, it must not be bounded/limited (maḥdūd, i.e., a nomen vicis): you do not say "aʿjabanī ḍarbatuka Zaydan." Anomalous is his verse: "The tough, resolute man protects [text: yuḥābī, likely for yuḥyī/yuḥāmī] with it — by a single strike of his palms upon the desert sand (bi-ḍarbati kaffayhi al-malā) — the life of a rider."',
        (
            'the-third|that|not|it-be|a-pronoun|so-not|you-say|my-striking|Zayd|is-good|and-it|ʿAmr|is-ugly|because-it|is-not|'
            'in-it|wording-of|the-verb|and-permitted|that|the-Kufans|and-they-argued|by-his-saying|and-not|the-war|except|what|you-knew|and-tasted|and-not|'
            'it|about-it|by-the-talk|the-conjectured|i.e.|and-not|the-talk|about-it|by-the-talk|the-conjectured|they-said|so-about-it|is-attached|to-the-pronoun|and-this|'
            'the-verse|is-rare|receptive|to-reinterpretation|so-not|is-built|upon-it|a-rule|the-fourth|that|not|it-be|bounded|so-not|you-say|'
            'pleased-me|your-single-strike|Zayd|and-was-anomalous|his-saying|protects|with-it|the-tough|who|he|is-resolute|by-strike-of|his-two-palms|the-desert|soul-of|'
            'a-rider'
        ),
    ),
    (
        64,
        3,
        'He thus made "al-ḍarbah" govern "al-malā" (the desert sand); as for "nafsa rākibin," it is the direct object of "yuḥābī" [text]. Its meaning is that he switched from ablution (wuḍūʾ) to dry ablution (tayammum) and gave the rider the water he had with him, thereby saving his life. Fifth, it must not be qualified by an adjective before governing: you do not say "aʿjabanī ḍarbuka al-shadīdu Zaydan." If you postpone "al-shadīd," it is permitted, as the poet said: "Indeed, my intense yearning for you (wajdī bika al-shadīda) has made me excuse toward you the very critic I used to know!"',
        (
            'so-he-made-work|the-strike|in|the-desert|and-as-for|soul-of|a-rider|so-object|for-yuḥābī|and-its-meaning|that-he|turned|from|the-ablution|to|'
            'the-tayammum|and-gave-drink-to|the-rider|the-water|which|was|with-him|so-revived|his-soul|the-fifth|that|not|it-be|qualified|before|'
            'the-governing|so-not|it-is-said|pleased-me|your-striking|the-intense|Zayd|so-if|you-postponed|the-intense|was-permitted|said|the-poet|indeed|my-yearning|'
            'for-you|the-intense|showed-me|excusing|in-you|whom|I-knew|a-critic'
        ),
    ),
    (
        64,
        4,
        'Thus he postponed "al-shadīd" after the prepositional phrase "bika" attached to "wajdī." Sixth, it must not be elided. On this ground they refuted whoever said of "mā laka wa-Zaydan" that its estimation is "wa-mulābasatuka Zaydan," and whoever said of "bismi Allāhi" that its estimation is "ibtidāʾī bismi Allāhi thābitun," deleting both subject and predicate while retaining the subject’s dependent. They counted as poetic necessity the verse: "Do you remember [text: tadhakkarna/tadhkurun] your migration to the two monasteries, and your rubbing your crosses, ‘O Merciful, a sacrifice!’" — estimating "and your saying, O Merciful, a sacrifice." Seventh, it must not be separated from its dependent; hence they refuted whoever said that "yawma tublā al-sarāʾiru" is governed by "rajʿihi" (His returning him), because the predicate intervenes between them. Eighth, it must not come after its dependent: you cannot say "aʿjabanī Zaydan ḍarbuka." Al-Suhaylī permitted preposing a prepositional phrase, citing His saying, Most High: "lā yabghūna ʿanhā ḥiwalan" (they do not seek any transfer from it), and their supplication: "O Allah, make for us out of our affair relief and a way out." The operating maṣdar divides into three kinds: first, the annexed (muḍāf), whose governance is more frequent than that of the other two, and it is of two subtypes:',
        (
            'so-he-postponed|the-intense|from|the-prepositional|and-the-genitive|the-attached|to-my-yearning|the-sixth|that|not|it-be|elided|and-by-this|they-rebutted|upon|'
            'who|said|in|what-to-you|and-Zayd|that|the-estimation|and-your-dealing-with|Zayd|and-upon|who|said|in|in-name-of|Allah|'
            'that|the-estimation|my-beginning|in-name-of|Allah|is-fixed|so-he-deleted|the-subject|and-the-predicate|and-kept|dependent-of|the-subject|and-they-made|from|the-necessity|'
            'his-saying|do|you-remember|to|the-two-monasteries|your-migration|and-your-rubbing|your-crosses|Merciful|a-sacrifice|by-estimation|and-your-saying|O|Merciful|a-sacrifice|'
            'the-seventh|that|not|it-be|separated|from|its-dependent|and-for-this|they-rebutted|upon|who|said|in|day|are-tested|'
            'the-secrets|that-it-is|dependent|to-His-return|because-it|indeed|was-separated|between-them-two|by-the-predicate|the-eighth|that|not|it-be|postposed|from-it|'
            'so-not|is-permitted|pleased-me|Zayd|your-striking|and-permitted|al-Suhaylī|preposing-of|the-prepositional|and-the-genitive|and-he-argued|by-His-saying|Most-High|not|they-seek|'
            'from-it|a-transfer|and-their-saying|O-Allah|make|for-us|from|our-affair|relief|and-exit|and-divides|the-maṣdar|the-working|to|three|'
            'divisions|one-of-them|the-annexed|and-its-governing|is-more-frequent|than|governing-of|the-two-divisions|the-other-dual|and-it-is|two-types'
        ),
    ),
    (
        64,
        5,
        'annexed to the subject (fāʿil), as in His sayings, Most High: "wa-law-lā dafʿu Allāhi al-nāsa" (were it not for Allah’s repelling the people), "wa-akhdhihimu al-ribā wa-qad nuhū ʿanhu" (and their taking usury though forbidden from it), and "wa-aklihim amwāla al-nāsi bi-l-bāṭili" (and their consuming people’s wealth falsely); and annexed to the direct object (mafʿūl), as in his verse: "Truly, a man’s wronging himself is evident when he does not guard it against a passion that overcomes reason,"',
        (
            'annexed|to-the-doer|like-His-saying|Most-High|and-if-not|repelling-of|Allah|the-people|and-their-taking|the-usury|and-indeed|they-were-forbidden|from-it|and-their-eating|wealth-of|'
            'the-people|with-falsehood|and-annexed|to-the-object|like-his-saying|truly|indeed|wronging-of|himself|the-man|is-clear|when|not|he-guards-it|from|'
            'a-passion|overcomes|the-intellect'
        ),
    ),
    (
        64,
        6,
        'and his saying (prayers and peace be upon him): "wa-ḥijju al-bayti man istaṭāʿa ilayhi sabīlan" (and pilgrimage to the House [by] whoever is able to find a way to it), and the verse of the Kitāb — i.e., the Kitāb of Sībawayh — namely the poet’s saying: "Her forelegs scatter pebbles in every midday heat, like the money-changers’ sifting of dirhams."',
        (
            'and-his-saying|upon-him|the-prayer|and-the-peace|and-pilgrimage-of|the-House|whoever|is-able|to-it|a-way|and-verse-of|the-Book|i.e.|Book-of|Sībawayh|'
            'and-it-is|saying-of|the-poet|scatter|her-two-hands|the-pebbles|in|every|midday-heat|scattering-of|the-dirhams|sifting-of|the-money-changers'
        ),
    ),
    (
        64,
        7,
        'Second, the nunated (munawwan) maṣdar, whose governance is more analogical than that of the annexed because it resembles the verb through indefiniteness — as in His saying, Most High: "aw iṭʿāmun fī yawmin dhī masghabatin yatīman" (or feeding on a day of famine an orphan), estimated as "aw an yuṭʿima fī yawmin dhī masghabatin yatīman." Third, the maṣdar made definite by "al-," whose governance is anomalous in both analogy and usage, as in his verse: "I marveled at his God’s granting sustenance to the evildoer (mina al-rizqi al-musīʾa ilāhuhu), and at leaving some of the righteous poor," meaning "I marveled that his God grants sustenance to the evildoer and that some of the righteous are left poor."',
        (
            'the-second|the-nunated|and-its-governing|is-more-analogical|than|governing-of|the-annexed|because-it|resembles|the-verb|by-the-indefiniteness|like-His-saying|Most-High|or|feeding|'
            'in|a-day|possessor-of|famine|an-orphan|its-estimation|or|that|he-feeds|in|a-day|possessor-of|famine|an-orphan|the-third|'
            'the-defined|by-al|and-its-governing|is-anomalous|by-analogy|and-by-usage|like-his-saying|I-marveled|from|the-providing|the-evildoer|his-God|and-from|leaving|some-of|'
            'the-righteous|poor|i.e.|I-marveled|from|that|provided|the-evildoer|his-God|and-from|that|was-left|some-of|the-righteous|poor'
        ),
    ),
    # ------------------------------------------------------------------
    # Chapter 66 (index 65): الثالث اسم الفاعل
    # ------------------------------------------------------------------
    (
        65,
        1,
        'The third type of noun performing the work of the verb is the active participle (ism al-fāʿil), which is the adjective indicating the doer and matching the vowels and quiescences of the imperfect verb, like "ḍārib" and "mukrim." It either carries "al-" or is stripped of it. If it carries "al-," it governs unconditionally — whether past, present, or future: you say "jāʾa al-ḍāribu Zaydan amsi / al-āna / ghadan," because this "al-" is a relative pronoun (mawṣūlah) and "ḍārib" fills the slot of "ḍaraba" (if you intend past) or "yaḍribu" (if you intend otherwise), and the verb operates in all tenses, so whatever fills its slot does likewise. Imruʾ al-Qays said: "those who slew the noble king (al-qātilīna al-malika al-ḥulāḥilā), best of Maʿadd in lineage and generosity."',
        (
            'the-type|the-third|from|the-nouns|the-working|work-of|the-verb|noun-of|the-doer|and-it-is|the-adjective|the-indicating|upon|the-doer|the-running|'
            'upon|vowels-of|the-present|and-its-quiescences|like-striking|and-honoring|and-not|is-free|either|that|be|with-al|or|stripped|from-it|'
            'so-if|it-was|with-al|it-worked|absolutely|past|it-was|or|present|or|future|you-say|came|the-striker|Zayd|'
            'yesterday|or|now|or|tomorrow|and-that|because|al|this|is-relative|and-striker|takes|place-of|struck|if|'
            'you-intended|the-past|or|strikes|if|you-intended|other-than-it|and-the-verb|works|in|all|the-states|so-thus|what|took|'
            'its-place|and-said|Imruʾ|al-Qays|the-killers-of|the-king|the-noble|best-of|Maʿadd|in-lineage|and-in-generosity'
        ),
    ),
    (
        65,
        2,
        'If it is stripped of "al-," it governs only under two conditions. First, it must carry present or future meaning, not past meaning. Al-Kisāʾī, Hishām, and Ibn Maḍāʾ disagreed and permitted its governance in the past tense, citing His saying, Most High: "wa-kalbuhum bāsiṭun dhirāʿayhi bi-l-waṣīdi" (and their dog stretching out its forelegs at the threshold). The reply is that this intends vivid present narration (ḥikāyat al-ḥāl): notice that the imperfect verb fits here ("wa-kalbuhum yabsuṭu dhirāʿayhi"), and what proves the intent of vivid narration is that the clause is circumstantial (ḥāliyyah) introduced by the wāw of ḥāl, as well as His saying, Glory to Him and Most High, "wa-nuqallibuhum" (and We turn them over), not "wa-qallabnāhum." Second, it must lean upon (yaʿtamid ʿalā) negation, interrogation, a subject predicated about (mukhbar ʿanhu), or a qualified noun (mawṣūf). Example of negation: "My two friends, you are not faithful to my pact (mā wāfin bi-ʿahdī antumā)" — "antumā" is the subject of "wāfin," enabled by leaning on negation. Example of interrogation: "Are Salmā’s people staying (a-qāṭinun qawmu Salmā), or have they resolved on departure [text: ṭaʿnan, for ẓaʿanan]?" Example of leaning on a subject predicated about: His saying, Most High: "inna Allāha bālighu amrihi" (indeed Allah accomplishes His purpose). Example of leaning on a qualified noun: "marartu bi-rajulin ḍāribin Zaydan," and the poet’s saying:',
        (
            'and-if|it-was|stripped|from-it|so-only|it-works|with-two-conditions|one-of-them|that|it-be|with-meaning-of|the-present|or|the-future|not|'
            'with-meaning-of|the-past|and-differed|in|that|al-Kisāʾī|and-Hishām|and-Ibn|Maḍāʾ|so-they-permitted|its-governing|if|it-was|with-meaning-of|the-past|'
            'and-they-argued|by-His-saying|Most-High|and-their-dog|stretching|its-two-forelegs|at-the-threshold|and-it-was-answered|that|that|is-upon|intending|narration-of|the-present|do-not|'
            'you-see|that|the-present|is-valid|its-occurring|here|you-say|and-their-dog|stretches|its-two-forelegs|and-indicates|upon|intending|narration-of|the-present|'
            'that|the-sentence|is-circumstantial|and-the-wāw|is-wāw-of|the-ḥāl|and-His-saying|glory-to-Him|and-Most-High|and-We-turn-them|and-not|He-said|and-We-turned-them|the-condition|the-second|'
            'that|it-lean|upon|negation|or|interrogation|or|predicated|about-it|or|qualified|example-of|the-negation|his-saying|my-two-friends|'
            'not|fulfilling|by-my-pact|you-two|so-you-two|is-doer|by-fulfilling|for-its-leaning|upon|the-negation|and-example-of|the-interrogation|his-saying|is-staying|people-of|'
            'Salmā|or|they-intended|departure|and-example-of|its-leaning|upon|the-predicated|about-it|His-saying|Most-High|indeed|Allah|attaining|His-command|'
            'and-example-of|its-leaning|upon|the-qualified|your-saying|I-passed|by-a-man|striking|Zayd|and-saying-of|the-poet'
        ),
    ),
    (
        65,
        3,
        '"Indeed, I swore [text: ḥadhaftu, for ḥalaftu] by those raising their palms between al-Ḥaṭīm and the two basins of Zamzam" — i.e., "bi-qawmin rāfiʿīna" (by people raising). Al-Akhfash held that it governs even without leaning upon any of these, citing the verse: "Expert are Banū Lahab (khabīrun Banū Lahabin) — so do not disregard a Lahabī’s saying when the birds pass!"',
        (
            'indeed-I|swore|by-raisers|their-palms|between|al-Ḥaṭīm|and-between|two-basins-of|Zamzam|i.e.|by-people|raisers|and-went|al-Akhfash|to|'
            'that-it|works|even-if|not|it-leaned|upon|a-thing|from|that|and-he-argued|by-his-saying|expert|sons-of|Lahab|so-not-be|'
            'disregarding|saying-of|a-Lahabī|when|the-birds|passed'
        ),
    ),
    (
        65,
        4,
        'His argument is that "Banū Lahab" is the subject of "khabīr" even though "khabīr" has not leaned upon anything. The answer is that we construe it by fronting and postponing (taqdīm wa-taʾkhīr): "Banū Lahab" is the topic (mubtadaʾ) and "khabīr" is its predicate. When this was objected to on the ground that a singular does not predicate of a plural, it was answered that the pattern "faʿīl" [text: faṣīlan] may be used for a group, as in His saying, Most High: "wa-l-malāʾikatu baʿda dhālika ẓahīrun" (and the angels thereafter are his helper).',
        (
            'and-that|because|sons-of|Lahab|is-doer|by-expert|with|that|expert|not|leaned|and-it-was-answered|that-we|carry-it|upon|'
            'the-fronting|and-the-postponing|so-sons-of|Lahab|is-topic|and-expert|is-its-predicate|and-it-was-rebutted|that-it|not|is-predicated|by-the-singular|about|the-plural|and-it-was-answered|'
            'that|faʿīl|may|be-used|for-the-group|like-His-saying|Most-High|and-the-angels|after|that|a-helper'
        ),
    ),
    # ------------------------------------------------------------------
    # Chapter 67 (index 66): الرابع أمثلة المبالغة
    # ------------------------------------------------------------------
    (
        66,
        0,
        'The fourth type of noun that performs the work of the verb is the intensive patterns (amthilat al-mubālaghah). They are five: "faʿʿāl," ["mifʿāl" omitted in source text,] "faʿūl," "faʿīl," and "faʿil." The poet said: "A brother of war, ever donning for it its armor [text: jabalālahā, for jalālahā], and not a frequent enterer of the women’s tents (wa-laysa bi-wallāji al-khawālifi), timid!" And another said:',
        (
            'the-type|the-fourth|from|the-nouns|which|work|work-of|the-verb|examples-of|the-intensification|and-they-are|five|faʿʿāl|and-faʿūl|and-faʿīl|'
            'and-faʿil|said|the-poet|brother-of|the-war|ever-wearing|to-it|its-armor|and-is-not|with-frequent-enterer-of|the-tents|timid|and-said|the-other'
        ),
    ),
    (
        66,
        1,
        '"Ever striking (ḍarūbin) with the blade of the sword the shanks of its fat she-camels." They also said: "Indeed he is a frequent slaughterer (la-minḥārun) of its plump camels," and "Allah is All-Hearing of the prayer (samīʿun duʿāʾa) of whoever calls upon Him." And the poet said: "News reached me that they are habitual tearers of my honor (maziqūna ʿirḍī) — young donkeys of al-Karmalān having a loud braying!"',
        (
            'ever-striking|with-blade-of|the-sword|shanks-of|its-fat-ones|and-they-said|indeed-he|surely-frequent-slaughterer-of|its-plump-ones|and-Allah|is-All-Hearing-of|prayer-of|who|called-Him|and-said|'
            'the-poet|reached-me|that-they|are-tearers-of|my-honor|young-donkeys-of|the-two-Karmals|for-them|braying'
        ),
    ),
    (
        66,
        2,
        'The most frequently used of the five are the first three, and the least frequently used are the last two. All of them imply repetition of the action, so one does not call someone who struck once "ḍarrāb," and likewise the rest. In their detailed rulings and conditions they are exactly like the active participle. Allowing their governance is the view of Sībawayh and his companions, whose proof lies in attested usage (samāʿ) and analogy/assimilation [text: wa-l-jamal, for wa-l-ḥaml] to their origin, namely the active participle, since they are converted from it to convey intensification. The Kufans disallowed the governance of any of them because they diverge from the patterns and sense of the imperfect verb; they accounted for the accusative noun following them by positing an implied verb and barred preposing it before them. Refuting them is the Arabs’ saying: "ammā al-ʿasala fa-anā sharrābun" (as for honey, I am an avid drinker!). Some Basrans disallowed the governance of "faʿīl" and "faʿil."',
        (
            'and-most-of|the-five|in-usage|are-the-three|the-first|and-least-of-them|in-usage|are-the-last-dual|and-all-of-them|require|repetition-of|the-action|so-not|is-said|striker|'
            'for-who|struck|time|one|and-thus|the-rest|and-they-are|in|the-detailing|and-the-conditioning|like-noun-of|the-doer|equally|and-their-governing|is-view-of|'
            'Sībawayh|and-his-companions|and-their-proof|in|that|is-the-transmission|and-the-analogy|upon|their-origin|and-it-is|noun-of|the-doer|because-they|are-converted|from-it|'
            'for-purpose-of|the-intensification|and-not|permitted|the-Kufans|governing-of|a-thing|of-them|for-their-differing|to-patterns-of|the-present|and-to-its-meaning|and-they-carried|accusative-of|the-noun|'
            'which|is-after-them|upon|estimating|a-verb|and-they-prevented|its-preposing|upon-them|and-is-rebutted|upon-them|saying-of|the-Arabs|as-for|the-honey|so-I|'
            'am-avid-drinker|and-not|permitted|some-of|the-Basrans|governing-of|faʿīl|and-faʿil'
        ),
    ),
    (
        66,
        3,
        'And al-Jarmī permitted the governance of "faʿil" without "faʿīl," because it matches the verb pattern, like "ʿalima" and "fahima."',
        (
            'and-permitted|al-Jarmī|governing-of|faʿil|without|faʿīl|because-it-is|upon|pattern-of|the-verb|like-knew|and-understood'
        ),
    ),
]
