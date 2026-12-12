/// Quote of the day from public-domain classics (Arabic + English).
/// Deterministic by day-of-year so everyone sees the same quote that day.
class RaffQuote {
  const RaffQuote(this.text, this.author);
  final String text;
  final String author;
}

const List<RaffQuote> _arabicQuotes = <RaffQuote>[
  RaffQuote('العلم في الصغر كالنقش على الحجر.', 'مثل عربي'),
  RaffQuote('خير جليس في الزمان كتاب.', 'المتنبي'),
  RaffQuote('القراءة تصنع الإنسان الكامل.', 'فرانسيس بيكون'),
  RaffQuote('من جدّ وجد، ومن زرع حصد.', 'مثل عربي'),
  RaffQuote('الكتاب صديق لا يخون.', 'مثل عربي'),
  RaffQuote('اطلبوا العلم من المهد إلى اللحد.', 'مثل مأثور'),
  RaffQuote('في التأني السلامة، وفي العجلة الندامة.', 'مثل عربي'),
];

const List<RaffQuote> _englishQuotes = <RaffQuote>[
  RaffQuote(
    'A reader lives a thousand lives before he dies.',
    'George R.R. Martin',
  ),
  RaffQuote('Books are a uniquely portable magic.', 'Stephen King'),
  RaffQuote(
    'Reading is essential for those who seek to rise above the ordinary.',
    'Jim Rohn',
  ),
  RaffQuote('A room without books is like a body without a soul.', 'Cicero'),
  RaffQuote(
    'Until I feared I would lose it, I never loved to read.',
    'Harper Lee',
  ),
  RaffQuote('There is no friend as loyal as a book.', 'Ernest Hemingway'),
  RaffQuote('Reading makes a full man.', 'Francis Bacon'),
];

RaffQuote quoteForDay(DateTime date, {required bool arabic}) {
  final quotes = arabic ? _arabicQuotes : _englishQuotes;
  final dayOfYear = date.difference(DateTime(date.year)).inDays;
  return quotes[dayOfYear % quotes.length];
}
