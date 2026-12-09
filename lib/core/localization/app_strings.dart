import 'package:flutter/material.dart';

/// Bilingual (Arabic-first) UI strings. Arabic is the default locale;
/// English is one tap away in the app bar. Directionality follows the
/// MaterialApp locale, so RTL/LTR flips automatically.
class AppStrings {
  const AppStrings(this.isArabic);

  final bool isArabic;

  factory AppStrings.fromLocale(Locale locale) =>
      AppStrings(locale.languageCode != 'en');

  static AppStrings of(BuildContext context) =>
      AppStrings.fromLocale(Localizations.localeOf(context));

  String _pick(String arabic, String english) => isArabic ? arabic : english;

  String get appName => _pick('رفّ', 'Raff');
  String get appTitle => 'Raff — رفّ';
  String get tagline =>
      _pick('رفّك اللي شايل كل كتبك', 'Your shelf, holding all your books');
  String get languageToggleLabel => isArabic ? 'EN' : 'ع';

  // Bottom navigation.
  String get navHome => _pick('الرئيسية', 'Home');
  String get navSearch => _pick('بحث', 'Search');
  String get navShelf => _pick('رفّي', 'My Shelf');

  // Home.
  String get greeting => _pick('مساء الخير', 'Good evening');
  String get greetingSubtitle => _pick(
    'أهلًا بيك على رفّك، إيه اللي هتحطه عليه النهاردة؟',
    'Welcome to your shelf — what will you put on it today?',
  );
  String get searchHint =>
      _pick('دوّر على كتاب أو مؤلف…', 'Search for a book or author…');
  String get featuredShelf =>
      _pick('على الرفّ المميز', 'On the featured shelf');
  String get newestShelf =>
      _pick('لسه واصل الرفّ', 'Just arrived on the shelf');
  String get emptyShelf =>
      _pick('الرفّ ده فاضي دلوقتي.', 'This shelf is empty right now.');
  String get retry => _pick('حاول تاني', 'Try again');
  String get somethingWentWrong => _pick(
    'حصلت مشكلة وإحنا بنجيب الكتب.',
    'Something went wrong loading books.',
  );

  // Search.
  String get searchTitle => _pick('ابحث في الرفوف', 'Search the shelves');
  String get searchSubtitle => _pick(
    'بحث حقيقي في كتب جوجل المجانية',
    'Real search across free Google Books',
  );
  String get recentSearches => _pick('آخر عمليات بحث', 'Recent searches');
  String get clearAll => _pick('امسح الكل', 'Clear all');
  String get searchEmpty => _pick(
    'الرفّ ده فاضي… جرّب كلمة تانية أو تصنيف مختلف.',
    'This shelf is empty… try another word or a different category.',
  );
  String get searchIdle => _pick(
    'اكتب اسم كتاب أو مؤلف وهنّدور عليه في الرفوف.',
    'Type a book or author name and we will search the shelves.',
  );

  // Pagination / offline cache.
  String get loadMore => _pick('حمّل المزيد', 'Load more');
  String get loadingMore => _pick('بنحمّل…', 'Loading…');
  String lastUpdated(DateTime? at) {
    if (at == null) {
      return _pick(
        'نسخة محفوظة — آخر تحديث غير معروف',
        'Saved copy — last update unknown',
      );
    }
    final date =
        '${at.year}-${at.month.toString().padLeft(2, '0')}-'
        '${at.day.toString().padLeft(2, '0')}';
    return _pick(
      'نسخة محفوظة على جهازك — آخر تحديث $date',
      'Saved on your device — last updated $date',
    );
  }

  String get quotaReached => _pick(
    'كوتا الكتب لليوم خلصت. جرّب تاني بكرة، ورفّك المحفوظ شغال عادي.',
    "Today's book quota is used up. Try again tomorrow — your saved "
        'shelf still works.',
  );

  // Advanced search filters.
  String get filterFieldAll => _pick('الكل', 'All');
  String get filterFieldTitle => _pick('العنوان', 'Title');
  String get filterFieldAuthor => _pick('المؤلف', 'Author');
  String get filterFieldIsbn => 'ISBN';
  String get filterLanguageAny => _pick('أي لغة', 'Any language');
  String get filterLanguageArabic => _pick('عربي', 'Arabic');
  String get filterLanguageEnglish => _pick('إنجليزي', 'English');
  String get sortRelevance => _pick('الأكثر صلة', 'Most relevant');
  String get sortNewest => _pick('الأحدث', 'Newest');
  String get yearAny => _pick('أي سنة', 'Any year');
  String get yearFrom2020 => _pick('2020 فأحدث', '2020 or newer');
  String get yearFrom2010 => _pick('2010–2019', '2010–2019');
  String get yearBefore2010 => _pick('قبل 2010', 'Before 2010');

  // Details.
  String get readPreview => _pick('اقرأ المعاينة', 'Read preview');
  String get addToShelf => _pick('حطه على رفّي', 'Put it on my shelf');
  String get onMyShelf => _pick('على رفّي', 'On my shelf');
  String get similarShelf => _pick('على نفس الرفّ', 'On the same shelf');
  String get aboutBook => _pick('عن الكتاب', 'About this book');
  String get readMore => _pick('اقرأ أكتر', 'Read more');
  String get readLess => _pick('اقرأ أقل', 'Read less');
  String get pages => _pick('صفحة', 'pages');
  String get couldNotLaunch =>
      _pick('معرفناش نفتح الرابط', 'Could not open the link');
  String get unknownAuthor => _pick('مؤلف غير معروف', 'Unknown author');
  String get untitled => _pick('بدون عنوان', 'Untitled');

  // My shelf (library).
  String get shelfTitle => _pick('رفّي', 'My Shelf');
  String get shelfSubtitle =>
      _pick('مكتبتك المحفوظة على جهازك', 'Your library, saved on this device');
  String get statusShelf => _pick('على رفّي', 'On my shelf');
  String get statusReading => _pick('بقراه دلوقتي', 'Reading now');
  String get statusFinished => _pick('خلّصته', 'Finished');
  String get filterAll => _pick('الكل', 'All');
  String get shelfEmpty => _pick(
    'رفّك لسه فاضي. دوس على القلب جنب أي كتاب وهييجي يقف هنا.',
    'Your shelf is still empty. Tap the heart next to any book and it will '
        'come stand here.',
  );
  String get shelfFilterEmpty =>
      _pick('مفيش كتب هنا لسه.', 'No books here yet.');
  String get removeFromShelf => _pick('شيله من رفّي', 'Remove from my shelf');
  String get changeStatus => _pick('غيّر الحالة', 'Change status');

  // Continue reading / progress / goal / stats.
  String get continueReading => _pick('كمّل قراءة', 'Continue reading');
  String progressLabel(int page, int? total) => total == null
      ? _pick('وصلت لصفحة $page', 'Reached page $page')
      : _pick('صفحة $page من $total', 'Page $page of $total');
  String get updateProgress => _pick('حدّث تقدمك', 'Update progress');
  String get currentPage => _pick('الصفحة الحالية', 'Current page');
  String get save => _pick('احفظ', 'Save');
  String get cancel => _pick('إلغاء', 'Cancel');
  String get readingGoal => _pick('هدف القراءة', 'Reading goal');
  String goalProgress(int done, int goal) => _pick(
    'خلّصت $done من $goal كتاب السنة دي',
    'Finished $done of $goal books this year',
  );
  String get setGoal => _pick('حدّد هدفك', 'Set your goal');
  String get goalBooksPerYear => _pick('كتب في السنة', 'Books per year');
  String streakLabel(int days) => _pick(
    days == 1 ? 'يوم قراءة ورا بعض' : '$days أيام قراءة ورا بعض',
    days == 1 ? '1-day reading streak' : '$days-day reading streak',
  );
  String get noStreakYet => _pick(
    'ابدأ القراءة النهاردة واعمل أول سلسلة',
    'Read today to start your first streak',
  );

  // Custom shelves / notes / personal rating.
  String get myShelves => _pick('رفوفي', 'My shelves');
  String get newShelf => _pick('رفّ جديد', 'New shelf');
  String get shelfName => _pick('اسم الرفّ', 'Shelf name');
  String get renameShelf => _pick('غيّر الاسم', 'Rename');
  String get deleteShelf => _pick('احذف الرفّ', 'Delete shelf');
  String get addToShelfNamed => _pick('حطه على رفّ', 'Put on a shelf');
  String get myNote => _pick('ملاحظتي', 'My note');
  String get noteHint =>
      _pick('اكتب ملاحظتك عن الكتاب…', 'Write your note about this book…');
  String get myRating => _pick('تقييمي الشخصي', 'My personal rating');
  String get editNote => _pick('عدّل الملاحظة', 'Edit note');

  // Backup.
  String get backup => _pick('نسخة احتياطية', 'Backup');
  String get exportBackup => _pick('تصدير الرفّ', 'Export shelf');
  String get importBackup => _pick('استيراد رفّ', 'Import shelf');
  String get exportHint => _pick(
    'هننسخ رفّك كله كنص JSON — الصقه في مكان آمن عندك.',
    'Your whole shelf will be copied as JSON text — paste it somewhere safe.',
  );
  String get importHint => _pick(
    'الصق نص النسخة الاحتياطية هنا. الاستيراد هيبدّل رفّك الحالي.',
    'Paste the backup text here. Importing replaces your current shelf.',
  );
  String get copied => _pick('اتنسخ ✅', 'Copied ✅');
  String get importDone => _pick('الرفّ اتستورد ✅', 'Shelf imported ✅');
  String get importFailed => _pick(
    'النص ده مش نسخة احتياطية صالحة من رفّ.',
    'That text is not a valid Raff backup.',
  );
  String get importConfirm => _pick('استورد وبدّل', 'Import & replace');

  // Settings / reader / discovery / share / reminder.
  String get settings => _pick('الإعدادات', 'Settings');
  String get themeMode => _pick('المظهر', 'Appearance');
  String get themeDark => _pick('ليلي', 'Dark');
  String get themeLight => _pick('نهاري', 'Light');
  String get themeSystem => _pick('حسب الجهاز', 'System');
  String get readerFontSize => _pick('حجم خط القارئ', 'Reader font size');
  String get resultsLanguage => _pick('لغة النتائج', 'Results language');
  String get clearCache => _pick('مسح الكاش', 'Clear cache');
  String get cacheCleared => _pick('الكاش اتمسح ✅', 'Cache cleared ✅');
  String get dailyReminder =>
      _pick('تذكير قراءة يومي', 'Daily reading reminder');
  String get reminderTime => _pick('وقت التذكير', 'Reminder time');
  String get reminderBody => _pick(
    'رفّك مستنيك — كمّل قراءة النهاردة 📚',
    'Your shelf is waiting — keep reading today 📚',
  );
  String get reminderPermissionDenied => _pick(
    'الإشعارات مقفولة من إعدادات الجهاز، فعّلها عشان التذكير يوصلك.',
    'Notifications are off in device settings — enable them for reminders.',
  );
  String get readerTitle => _pick('القارئ', 'Reader');
  String get openPreviewExternal =>
      _pick('افتح المعاينة في المتصفح', 'Open preview in browser');
  String get readerHonestNote => _pick(
    'المعاينة اللي فوق جاية من Google Books وبتتعرض جوه رفّ. توفرها وعدد صفحاتها بيحدده الناشر، فممكن كتاب يبقى من غير معاينة أصلًا.',
    'The preview above comes from Google Books, shown inside Raff. '
        'Availability and page count are set by the publisher, so some '
        'books have no preview at all.',
  );
  String get previewLoading => _pick('بنحمّل المعاينة…', 'Loading preview…');
  String get previewFailed => _pick(
    'المعاينة ما حمّلتش جوه التطبيق. جرّب تاني أو افتحها في المتصفح.',
    'The preview did not load in-app. Retry, or open it in the browser.',
  );
  String get previewUnavailable => _pick(
    'مفيش معاينة متاحة للكتاب ده من Google Books.',
    'No preview is available for this book from Google Books.',
  );
  String get retryPreview => _pick('حاول تاني', 'Retry');
  String get noDescription => _pick(
    'مفيش وصف متاح للكتاب ده من Google Books.',
    'No description is available for this book from Google Books.',
  );
  String get bookOfTheDay => _pick('كتاب اليوم', 'Book of the day');
  String get suggestionsForYou =>
      _pick('مقترحات على ذوق رفّك', 'Suggested for your shelf');
  String get authorBooks => _pick('كتب المؤلف', "Author's books");
  String get shareBook => _pick('شارك الكتاب', 'Share book');
  String get copyShareText => _pick('انسخ نص المشاركة', 'Copy share text');
  String get shareViaWhatsApp => _pick('واتساب', 'WhatsApp');
  String get shareViaEmail => _pick('إيميل', 'Email');
  String get shareAsImage => _pick('شارك كصورة', 'Share as image');
  String get shareImageFailed => _pick(
    'مشاركة الصورة ما اشتغلتش، جرّب نسخ النص.',
    'Image sharing did not work — try copying the text.',
  );
  String shareText(String title, String author, String? link) {
    final by = author.isEmpty ? '' : _pick(' — $author', ' — $author');
    final url = (link == null || link.isEmpty) ? '' : '\n$link';
    return _pick(
      '📚 $title$by\nمن رفّ — رفّك اللي شايل كل كتبك$url',
      '📚 $title$by\nFrom Raff — your shelf, holding all your books$url',
    );
  }

  // Remote Config gates (maintenance / force update).
  String get maintenanceTitle =>
      _pick('الرفّ بيترتّب دلوقتي', 'The shelf is being tidied up');
  String get maintenanceBody => _pick(
    'بنعمل صيانة سريعة على رفّ، ارجع كمان شوية وهتلاقي كل كتبك مكانها.',
    'We are doing quick maintenance on Raff. '
        'Come back in a little while — your books will be right here.',
  );
  String get forceUpdateTitle =>
      _pick('في نسخة أحدث من رفّ', 'A newer Raff is waiting');
  String get forceUpdateBody => _pick(
    'النسخة اللي معاك بقت قديمة ومش مدعومة. حدّث التطبيق عشان تكمّل قراءة.',
    'This version is no longer supported. '
        'Please update the app to keep reading.',
  );
}
