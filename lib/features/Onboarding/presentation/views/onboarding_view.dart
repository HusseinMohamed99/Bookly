import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/routing/app_router.dart';
import 'package:raff/core/services/service_locator.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/core/widgets/raff_icons.dart';
import 'package:raff/core/widgets/shelf_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// First-run onboarding: three honest pages (browse, organize, read),
/// shown once; completion is persisted so returning readers go straight
/// to their shelf. Skippable at any point.
class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  /// Preference key marking onboarding as seen.
  static const String seenKey = 'raff_onboarding_seen';

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await getIt.get<SharedPreferences>().setBool(OnboardingView.seenKey, true);
    if (mounted) {
      GoRouter.of(context).go(AppRouter.homeView);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final pages = <(IconData, String, String)>[
      (
        Icons.menu_book_rounded,
        strings.onboarding1Title,
        strings.onboarding1Body,
      ),
      (Icons.shelves, strings.onboarding2Title, strings.onboarding2Body),
      (
        Icons.auto_stories_rounded,
        strings.onboarding3Title,
        strings.onboarding3Body,
      ),
    ];
    final isLast = _page == pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _finish,
                  child: Text(
                    strings.onboardingSkip,
                    style: AppTextStyles.textStyle16(color: AppColors.muted),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: pages.length,
                  onPageChanged: (page) => setState(() => _page = page),
                  itemBuilder: (context, index) {
                    final (icon, title, body) = pages[index];
                    return Semantics(
                      label: '$title. $body',
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: <Color>[
                                  AppColors.coral.withValues(alpha: 0.28),
                                  AppColors.navyCard.withValues(alpha: 0),
                                ],
                              ),
                            ),
                            child: RaffIconBadge(
                              icon: icon,
                              size: 104,
                              iconSize: 52,
                              filled: true,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.textStyle30(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            body,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.textStyle16(
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 36),
                          const ShelfPlank(),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (var i = 0; i < pages.length; i++)
                    Container(
                      width: i == _page ? 26 : 10,
                      height: 10,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: i == _page ? AppColors.coral : AppColors.wood,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: isLast
                      ? _finish
                      : () => _controller.nextPage(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOut,
                        ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.coral,
                    foregroundColor: AppColors.navy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    isLast ? strings.onboardingStart : strings.onboardingNext,
                    style: AppTextStyles.textStyle18(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
