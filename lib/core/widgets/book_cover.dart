import 'package:raff/core/utils/color_manager.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Every cover in the app goes through here: cached network image with a
/// shimmer placeholder, and a shelf-motif fallback (book icon + title
/// initial on a wooden plank) for missing or failed covers. Never a broken
/// or empty image state.
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.imageUrl,
    required this.title,
    this.width,
    this.height,
    this.radius = 10,
  });

  final String? imageUrl;
  final String title;
  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final child = (url == null || url.isEmpty)
        ? _CoverFallback(title: title, radius: radius)
        : CachedNetworkImage(
            imageUrl: url,
            width: width,
            height: height,
            fit: BoxFit.cover,
            placeholder: (context, url) => Shimmer.fromColors(
              baseColor: ColorManager.navyCard,
              highlightColor: ColorManager.navyLight,
              child: Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  color: ColorManager.navyCard,
                  borderRadius: BorderRadius.circular(radius),
                ),
              ),
            ),
            errorWidget: (context, url, error) =>
                _CoverFallback(title: title, radius: radius),
          );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(width: width, height: height, child: child),
    );
  }
}

class _CoverFallback extends StatelessWidget {
  const _CoverFallback({required this.title, required this.radius});

  final String title;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initial = title.trim().isEmpty ? 'رفّ' : title.trim()[0];
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[ColorManager.navyCard, ColorManager.navyLight],
        ),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Column(
        children: <Widget>[
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.menu_book_rounded,
                    color: ColorManager.amber,
                    size: 28,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    initial,
                    style: const TextStyle(
                      color: ColorManager.cream,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: 8,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[ColorManager.wood, ColorManager.woodDark],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
