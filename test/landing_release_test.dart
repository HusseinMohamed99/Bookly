import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Arabic and English landing pages offer the same signed APK', () {
    final pages = File('docs/index.html')
        .readAsStringSync()
        .split('id="content-en"');
    expect(pages, hasLength(2));

    final download = RegExp(
      r'releases/download/v(\d+\.\d+\.\d+)/raff-v\1\.apk',
    );
    final size = RegExp(r'\(([\d,]+) (?:bytes|بايت)');
    final checksum = RegExp(r'>([a-f0-9]{64})</code>');

    for (final pattern in [download, size, checksum]) {
      final values = <String>{};
      for (final page in pages) {
        final matches = pattern.allMatches(page);
        expect(matches, isNotEmpty, reason: pattern.pattern);
        values.addAll(matches.map((match) => match.group(1)!));
      }
      expect(values, hasLength(1), reason: pattern.pattern);
    }
  });
}
