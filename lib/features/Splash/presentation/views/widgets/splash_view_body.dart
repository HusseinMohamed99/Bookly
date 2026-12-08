import 'package:raff/core/utils/app_router.dart';
import 'package:raff/core/utils/app_string.dart';
import 'package:raff/core/utils/image_assets.dart';
import 'package:raff/core/utils/style_manager.dart';
import 'package:raff/core/utils/value_manager.dart';
import 'package:raff/features/Splash/presentation/views/widgets/animated_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class SplashViewBody extends StatefulWidget {
  const SplashViewBody({super.key});

  @override
  State<SplashViewBody> createState() => _SplashViewBodyState();
}

class _SplashViewBodyState extends State<SplashViewBody>
    with SingleTickerProviderStateMixin {
  late AnimationController animationController;
  late Animation<Offset> slidingAnimation;

  @override
  void initState() {
    super.initState();
    initSlidingAnimation();

    navigateToHomeView();
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(Assets.imagesLogo, height: AppSize.s50),
            const SizedBox(width: AppPadding.p10),
            Text(AppString.appName, style: StyleManager.textStyle30()),
          ],
        ),
        const SizedBox(height: AppSize.s20),
        AnimatedText(slidingAnimation: slidingAnimation),
      ],
    );
  }

  void initSlidingAnimation() {
    animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    slidingAnimation = Tween<Offset>(
      begin: const Offset(1, 9),
      end: Offset.zero,
    ).animate(animationController);
    animationController.forward();
  }

  void navigateToHomeView() {
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      GoRouter.of(context).go(AppRouter.homeView);
    });
  }
}
