import 'package:raff/core/utils/style_manager.dart';
import 'package:flutter/material.dart';

class AnimatedText extends StatelessWidget {
  const AnimatedText({
    super.key,
    required this.text,
    required this.slidingAnimation,
  });

  final String text;
  final Animation<Offset> slidingAnimation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: slidingAnimation,
      builder: (context, _) {
        return SlideTransition(
          position: slidingAnimation,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: StyleManager.textStyle18(fontWeight: FontWeight.w600),
          ),
        );
      },
    );
  }
}
