import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raff/core/widgets/raff_icons.dart';

void main() {
  testWidgets('chip rail is one scrollable row, no overflow at 320 RTL', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    String? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: RaffChipRail<String>(
              caption: 'ترتيب',
              captionIcon: Icons.swap_vert_rounded,
              selected: 'recent',
              onSelected: (v) => picked = v,
              options: const <RaffChipOption<String>>[
                RaffChipOption<String>(
                  value: 'recent',
                  label: 'الأحدث فتحًا',
                  icon: Icons.schedule_rounded,
                ),
                RaffChipOption<String>(
                  value: 'title',
                  label: 'العنوان أ-ي',
                  icon: Icons.sort_by_alpha_rounded,
                ),
                RaffChipOption<String>(
                  value: 'rating',
                  label: 'تقييمي',
                  icon: Icons.star_rounded,
                ),
                RaffChipOption<String>(
                  value: 'progress',
                  label: 'تقدم القراءة',
                  icon: Icons.trending_up_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(ListView), findsOneWidget);
    // All chips share one row (same vertical centre).
    final ys = <double>[
      for (final label in <String>['الأحدث فتحًا', 'العنوان أ-ي'])
        tester.getCenter(find.text(label)).dy,
    ];
    expect(ys.toSet().length, 1);
    await tester.drag(find.byType(ListView), const Offset(300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تقييمي'));
    expect(picked, 'rating');
  });

  testWidgets('icon badge and button render with semantics', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RaffIconButton(
            icon: Icons.shelves,
            tooltip: 'رفّي',
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );
    expect(find.byType(RaffIconBadge), findsOneWidget);
    await tester.tap(find.byType(RaffIconButton));
    expect(tapped, isTrue);
  });
}
