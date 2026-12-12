import 'package:flutter_tts/flutter_tts.dart';

/// Text-to-speech for text Raff legitimately has: book descriptions,
/// owner notes and highlights. Never reads copyrighted full text that
/// Google Books only previews.
class TtsService {
  TtsService([FlutterTts? tts]) : _tts = tts ?? FlutterTts();
  final FlutterTts _tts;
  bool _speaking = false;
  bool get isSpeaking => _speaking;

  static String languageFor(String text, {required bool arabicUi}) {
    final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    if (hasArabic) return 'ar';
    return arabicUi && text.trim().isEmpty ? 'ar' : 'en-US';
  }

  Future<void> speak(String text, {required bool arabicUi}) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    await _tts.setLanguage(languageFor(clean, arabicUi: arabicUi));
    await _tts.setSpeechRate(0.48);
    _speaking = true;
    await _tts.speak(clean);
    _speaking = false;
  }

  Future<void> stop() async {
    _speaking = false;
    await _tts.stop();
  }
}
