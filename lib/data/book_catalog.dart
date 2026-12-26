import 'package:material_ui/material_ui.dart';

import 'models/book_models.dart';

/// Authentic structural taxonomy of Sharḥ Qaṭr al-Nadā wa-Ball al-Ṣadā
/// derived directly from Ibn Hishām al-Anṣārī's 90-section edition.
///
/// No chapters are invented or reordered; editorial metadata solely groups
/// the 90 sections into their natural major *abwāb*, corrects five verified
/// Shamela OCR typos in headings, and tags verified *Matn* opening paragraphs.
class BookCatalog {
  BookCatalog._();

  static const String bookTitleAr = 'شرح قطر الندى وبلّ الصدى';
  static const String bookShortTitleAr = 'قطر الندى';
  static const String authorNameAr = 'جمال الدين أبو محمد عبد الله بن يوسف ابن هشام الأنصاري';
  static const String authorShortAr = 'الإمام ابن هشام الأنصاري';
  static const String authorYearsAr = '٧٠٨ – ٧٦١ هـ  ·  ١٣٠٩ – ١٣٦٠ م';

  static const List<BookPart> parts = [
    BookPart(
      number: 1,
      title: 'المقدمة والكلمة وأقسامها',
      subtitle: 'خطبة المصنف، الاسم والفعل والحرف، وتعريف الكلام',
      startChapterId: 1,
      endChapterId: 10,
      icon: Icons.auto_awesome_outlined,
    ),
    BookPart(
      number: 2,
      title: 'الإعراب وعلاماته الفرعية',
      subtitle: 'أنواع الإعراب والأبواب السبعة الخارجة عن الأصل',
      startChapterId: 11,
      endChapterId: 16,
      icon: Icons.balance_outlined,
    ),
    BookPart(
      number: 3,
      title: 'إعراب الفعل المضارع',
      subtitle: 'رفع المضارع ونواصبه وجوازمه',
      startChapterId: 17,
      endChapterId: 21,
      icon: Icons.bolt_outlined,
    ),
    BookPart(
      number: 4,
      title: 'النكرة والمعرفة',
      subtitle: 'النكرة والمعارف الستة من الضمير إلى المضاف',
      startChapterId: 22,
      endChapterId: 30,
      icon: Icons.category_outlined,
    ),
    BookPart(
      number: 5,
      title: 'المبتدأ والخبر ونواسخهما',
      subtitle: 'كان، ما ولا ولات، إنّ، لا للجنس، وظنّ',
      startChapterId: 31,
      endChapterId: 39,
      icon: Icons.account_tree_outlined,
    ),
    BookPart(
      number: 6,
      title: 'المرفوعات وما يتصل بها',
      subtitle: 'الفاعل ونائبه وبابا الاشتغال والتنازع',
      startChapterId: 40,
      endChapterId: 43,
      icon: Icons.arrow_upward_rounded,
    ),
    BookPart(
      number: 7,
      title: 'المنصوبات',
      subtitle: 'المفاعيل والمنادى والحال والتمييز والاستثناء',
      startChapterId: 44,
      endChapterId: 59,
      icon: Icons.horizontal_rule_rounded,
    ),
    BookPart(
      number: 8,
      title: 'مخفوضات الأسماء',
      subtitle: 'الجر بالحرف والمجرور بالإضافة وأحكامها',
      startChapterId: 60,
      endChapterId: 62,
      icon: Icons.arrow_downward_rounded,
    ),
    BookPart(
      number: 9,
      title: 'العوامل الاسمية والتوابع',
      subtitle: 'السبعة العاملة عمل الفعل والتوابع الخمسة',
      startChapterId: 63,
      endChapterId: 76,
      icon: Icons.hub_outlined,
    ),
    BookPart(
      number: 10,
      title: 'أبواب ختامية وفصول',
      subtitle: 'العدد، موانع الصرف، التعجب، الوقف، وهمزة الوصل',
      startChapterId: 77,
      endChapterId: 90,
      icon: Icons.menu_book_outlined,
    ),
  ];

  /// Clean editorial display titles keyed by 1-based chapter `id`.
  /// Fixes verified OCR typos and standardizes punctuation without altering prose.
  static const Map<int, String> correctedTitles = {
    12: 'الأسماء الستة', // source typo: الأساء الستة
    16: 'الفعل المضارع: أقسامه وعلامات إعرابه',
    20: 'ما يجزم فعلاً واحداً',
    24: 'القسم الأول: الضمير البارز والمستتر',
    25: 'القسم الثاني: العلم (اسم وكنية ولقب)',
    26: 'القسم الثالث: اسم الإشارة', // source missing hamza: الاشارة
    27: 'القسم الرابع: اسم الموصول',
    28: 'صلة الموصول: جملة وشبه جملة',
    29: 'القسم الخامس: ذو الأداة',
    30: 'القسم السادس: المضاف',
    37: 'إنّ وأخواتها',
    39: 'ظنّ وأخواتها',
    53: 'المفعول فيه (الظرف: الزمان والمكان)',
    57: 'نوعا التمييز: مفرد ونسبة',
    58: 'المستثنى بإلا', // source typo: المسثنى بإلا
    62: 'المجرور بالإضافة', // source typo: المجروف بالإضافة
    64: 'الأول: اسم الفعل',
    65: 'الثاني: المصدر',
    66: 'الثالث: اسم الفاعل',
    67: 'الرابع: أمثلة المبالغة',
    68: 'الخامس: اسم المفعول',
    69: 'السادس: الصفة المشبهة',
    70: 'السابع: اسم التفضيل',
    72: 'الأول: النعت',
    73: 'الثاني: التوكيد اللفظي والمعنوي',
    74: 'الثالث: عطف البيان', // clarifies vs following عطف النسق
    75: 'الرابع: عطف النسق بالواو',
    76: 'الخامس: البدل',
    77: 'باب العدد', // text starts with باب العدد (independent of التوابع)
    79: 'العلة الأولى: وزن الفعل',
    80: 'العلة الثانية: التركيب',
    81: 'العلة الثالثة: العجمة',
    82: 'العلة الرابعة: التعريف',
    83: 'العلة الخامسة: العدل',
    84: 'العلة السادسة: الوصف',
    85: 'العلة السابعة: الجمع', // source missing: الجمع
    86: 'العلة الثامنة: الزيادة',
    87: 'العلة التاسعة: التأنيث',
    88: 'باب التعجب', // text starts with باب التعجب
    89: 'باب الوقف',
    90: 'فصل همزة الوصل',
  };

  /// Set of IDs whose raw source title in Shamela had a spelling/missing-word typo.
  static const Set<int> fixedTypoIds = {12, 26, 58, 62, 85};

  /// Number of opening paragraphs in each chapter verified to belong to
  /// Ibn Hishām's original concise *Matn* (قطر الندى), as opposed to his *Sharḥ*.
  /// Chapters absent from this map (or mapped to 0) continue the *Sharḥ* directly.
  static const Map<int, int> verifiedMatnParagraphCounts = {
    3: 1, // فأما الاسم فيعرف بأل...
    5: 1, // وأما الفعل فثلاثة أقسام...
    9: 1, // وأما الحرف فيعرف بأن لا يقبل...
    11: 1, // فصل: أنواع الإعراب أربعة...
    12: 1, // إلا الأسماء الستة...
    13: 1, // والمثنى كالزيدان...
    15: 1, // والأمثلة الخمسة...
    17: 1, // فصل: يرفع المضارع خاليا...
    18: 1, // وينصب بلن...
    22: 1, // فصل: الاسم ضربان نكرة...
    25: 1, // ثم العلم وهو إما شخصي...
    26: 1, // ثم الإشارة...
    27: 2, // ثم الموصول... / ولجمع المؤنث...
    28: 1, // فأما الصلة فهي على ضربين...
    31: 1, // باب المبتدأ والخبر مرفوعان...
    32: 1, // باب النواسخ لحكم المبتدأ والخبر...
    34: 2, // وما النافية عند الحجازيين... / ولم يسبق بإن...
    35: 1, // وكذا لا النافية في الشعر...
    36: 1, // لات لكن في الحين...
    37: 1, // الثاني إن وأن للتأكيد...
    38: 1, // ومثل إن لا النافية للجنس...
    39: 1, // الثالث ظن ورأى...
    40: 1, // باب الفاعل مرفوع...
    41: 1, // باب النائب عن الفاعل...
    42: 1, // باب الاشتغال...
    43: 1, // باب في التنازع...
    44: 1, // باب المفعول منصوب
    45: 1, // المفعول به وهو ما وقع...
    46: 1, // ومنه المنادى
    48: 1, // فصل: ويجوز ترخيم المنادى...
    50: 1, // والنادب وازيدا...
    51: 1, // والمفعول المطلق...
    52: 1, // والمفعول له...
    53: 1, // والمفعول فيه...
    54: 1, // والمفعول معه...
    55: 1, // باب الحال...
    56: 1, // باب التمييز...
    57: 1, // التمييز ضربان...
    58: 1, // والمستثنى بإلا...
    59: 1, // ويستثنى بغير وسوى...
    60: 1, // باب يخفض الاسم...
    62: 1, // أو بإضافة اسم...
    63: 1, // باب يعمل عمل فعله سبعة...
    65: 1, // والمصدر كضرب وإكرام...
    66: 1, // واسم الفاعل كضارب...
    68: 1, // واسم المفعول كمضروب...
    69: 1, // والصفة المشبهة...
    71: 1, // باب التوابع...
    72: 1, // النعت والتأكيد...
    73: 1, // والتوكيد وهو إما لفظي...
    74: 1, // وعطف البيان وهو تابع...
    75: 1, // وعطف النسق بالواو
    77: 1, // باب العدد...
    78: 2, // باب موانع صرف الاسم تسعة... / وموحد إلى الأربعة...
    88: 1, // باب التعجب...
    89: 1, // باب الوقف...
    90: 1, // فصل همزة اسم...
  };

  /// Suggested high-value Arabic grammar terms for one-tap search discovery.
  static const List<String> suggestedSearchTerms = [
    'المبتدأ والخبر',
    'الفاعل',
    'المنادى',
    'كان وأخواتها',
    'إنّ',
    'النعت',
    'التوكيد',
    'الاستثناء',
    'المصدر',
    'الحال',
    'التمييز',
    'العدد',
    'موانع الصرف',
    'همزة الوصل',
    'سيبويه',
  ];

  static BookPart partForChapterId(int chapterId) {
    return parts.firstWhere(
      (part) => part.containsId(chapterId),
      orElse: () => parts.first,
    );
  }

  static BookPart partByNumber(int number) {
    return parts.firstWhere(
      (part) => part.number == number,
      orElse: () => parts.first,
    );
  }

  static ChapterMeta buildMeta({
    required int id,
    required int index,
    required String rawTitle,
    required int totalParagraphs,
  }) {
    final part = partForChapterId(id);
    final trimmedRaw = rawTitle.trim();
    final display = correctedTitles[id] ?? trimmedRaw;
    final declaredMatn = verifiedMatnParagraphCounts[id] ?? 0;
    // Never mark more matn paragraphs than actually exist.
    final safeMatn = declaredMatn.clamp(0, totalParagraphs);
    return ChapterMeta(
      id: id,
      index: index,
      partNumber: part.number,
      displayTitle: display,
      rawTitle: trimmedRaw,
      matnParagraphCount: safeMatn,
      titleCorrected: fixedTypoIds.contains(id),
    );
  }
}
