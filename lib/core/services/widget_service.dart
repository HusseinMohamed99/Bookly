import 'package:home_widget/home_widget.dart';

/// Home-screen widget data: current book + yearly goal progress.
/// Android widget ships in-repo; iOS widget target needs Xcode on Mac.
class WidgetService {
  static Future<void> update({
    required String currentBook,
    required int finishedThisYear,
    required int yearlyGoal,
    required bool arabic,
  }) async {
    try {
      await HomeWidget.saveWidgetData<String>('current_book', currentBook);
      await HomeWidget.saveWidgetData<String>(
        'goal_text',
        arabic
            ? 'خلّصت $finishedThisYear من $yearlyGoal السنة دي'
            : 'Finished $finishedThisYear of $yearlyGoal this year',
      );
      await HomeWidget.updateWidget(
        name: 'RaffWidgetProvider',
        androidName: 'RaffWidgetProvider',
      );
    } catch (_) {
      // Widget is optional; never crash the app for it.
    }
  }
}
