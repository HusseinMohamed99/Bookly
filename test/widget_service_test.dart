import 'package:flutter_test/flutter_test.dart';
import 'package:raff/core/services/widget_service.dart';

void main() {
  group('WidgetService.truncateTitle', () {
    test('keeps short titles unchanged', () {
      expect(WidgetService.truncateTitle('Flatland'), 'Flatland');
    });
    test('truncates long titles with ellipsis within limit', () {
      final result = WidgetService.truncateTitle('A' * 120);
      expect(result.length, lessThanOrEqualTo(60));
      expect(result.endsWith('…'), isTrue);
    });
  });
}
