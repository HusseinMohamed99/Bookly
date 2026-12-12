import 'package:flutter_test/flutter_test.dart';
import 'package:raff/core/services/quote_service.dart';
import 'package:raff/core/services/tts_service.dart';

void main() {
  test('quote deterministic per day and language', () {
    final a = quoteForDay(DateTime(2026, 12, 12), arabic: true);
    final b = quoteForDay(DateTime(2026, 12, 12), arabic: true);
    expect(a.text, b.text);
    expect(quoteForDay(DateTime(2026, 12, 12), arabic: false).text, isNotEmpty);
  });
  test('tts language picks Arabic script', () {
    expect(TtsService.languageFor('كتاب جميل', arabicUi: false), 'ar');
    expect(TtsService.languageFor('A great book', arabicUi: true), 'en-US');
  });
}
