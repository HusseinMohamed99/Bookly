import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/routing/app_router.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/core/utils/image_assets.dart';
import 'package:raff/core/widgets/shelf_widgets.dart';
import 'package:raff/features/Splash/presentation/views/widgets/animated_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:raff/core/services/service_locator.dart';
import 'package:raff/features/Onboarding/presentation/views/onboarding_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Night Shelf splash: logo mark, Raff — رفّ, bilingual tagline, and a
/// row of book spines standing on the wooden plank (one leaning).
class SplashViewBody extends StatefulWidget {
  const SplashViewBody({super.key});

  @override
  State<SplashViewBody> createState() => _SplashViewBodyState();
}

class _SplashViewBodyState extends State<SplashViewBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<Offset> _slidingAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _slidingAnimation =
        Tween<Offset>(begin: const Offset(0, 2), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );
    _animationController.forward();
    _navigateToHomeView();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _navigateToHomeView() {
    Future<void>.delayed(const Duration(seconds: 3), () {
      if (!mounted) {
        return;
      }
      final seen =
          getIt.get<SharedPreferences>().getBool(OnboardingView.seenKey) ??
          false;
      GoRouter.of(context)
          .go(seen ? AppRouter.homeView : AppRouter.onboardingView);
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: <Color>[
                  AppColors.coral.withValues(alpha: 0.30),
                  AppColors.navy.withValues(alpha: 0),
                ],
              ),
            ),
            child: SvgPicture.asset(Assets.imagesLogo, height: 84),
          ),
          const SizedBox(height: 24),
          Text(
            strings.appTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.textStyle30(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          AnimatedText(
            text: strings.tagline,
            slidingAnimation: _slidingAnimation,
          ),
          const SizedBox(height: 44),
          const _BookSpines(),
          const ShelfPlank(),
        ],
      ),
    );
  }
}

class _BookSpines extends StatelessWidget {
  const _BookSpines();

  static const List<Color> _spineColors = <Color>[
    AppColors.coral,
    AppColors.amber,
    Color(0xff2F6E6A),
    Color(0xff5B4A8A),
    Color(0xff7A3B2E),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        for (int index = 0; index < _spineColors.length; index++) ...<Widget>[
          if (index > 0) const SizedBox(width: 8),
          Transform.rotate(
            angle: index == _spineColors.length - 1 ? -0.08 : 0,
            alignment: Alignment.bottomCenter,
            child: Container(
              width: 26,
              height: 92 + (index.isEven ? 14 : 0),
              decoration: BoxDecoration(
                color: _spineColors[index],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
