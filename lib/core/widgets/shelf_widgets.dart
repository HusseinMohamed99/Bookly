import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/utils/color_manager.dart';
import 'package:raff/core/utils/style_manager.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// The wooden plank a row of covers stands on.
class ShelfPlank extends StatelessWidget {
  const ShelfPlank({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 12,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[ColorManager.wood, ColorManager.woodDark],
        ),
        borderRadius: BorderRadius.circular(4),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Colors.black54,
            blurRadius: 10,
            offset: Offset(0, 6),
          ),
        ],
      ),
    );
  }
}

/// Section heading with a small amber shelf mark.
class ShelfSectionTitle extends StatelessWidget {
  const ShelfSectionTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 5,
          height: 22,
          decoration: BoxDecoration(
            color: ColorManager.amber,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: StyleManager.textStyle20(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

/// Honest error state: the failure message passes through (including the
/// 429 quota message) with a retry action.
class ShelfErrorView extends StatelessWidget {
  const ShelfErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.cloud_off_rounded,
            color: ColorManager.coral,
            size: 40,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: StyleManager.textStyle16(color: ColorManager.muted),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onRetry,
            style: FilledButton.styleFrom(
              backgroundColor: ColorManager.coral,
              foregroundColor: ColorManager.navy,
            ),
            child: Text(
              strings.retry,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class ShelfEmptyView extends StatelessWidget {
  const ShelfEmptyView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.shelves,
            color: ColorManager.wood,
            size: 44,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: StyleManager.textStyle16(color: ColorManager.muted),
          ),
          const SizedBox(height: 14),
          const ShelfPlank(),
        ],
      ),
    );
  }
}

/// Shimmer placeholder shelf while covers load.
class ShelfShimmer extends StatelessWidget {
  const ShelfShimmer({super.key, this.horizontal = true});

  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: ColorManager.navyCard,
      highlightColor: ColorManager.navyLight,
      child: horizontal
          ? SizedBox(
              height: 234,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 4,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: 16),
                itemBuilder: (context, index) => Container(
                  width: 112,
                  decoration: BoxDecoration(
                    color: ColorManager.navyCard,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            )
          : Column(
              children: List<Widget>.generate(
                3,
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 64,
                        height: 92,
                        decoration: BoxDecoration(
                          color: ColorManager.navyCard,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              height: 16,
                              color: ColorManager.navyCard,
                            ),
                            const SizedBox(height: 10),
                            Container(
                              height: 13,
                              width: 120,
                              color: ColorManager.navyCard,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
