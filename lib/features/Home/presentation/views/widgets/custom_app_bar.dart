import 'package:raff/core/utils/app_router.dart';
import 'package:raff/core/utils/app_string.dart';
import 'package:raff/core/utils/image_assets.dart';
import 'package:raff/core/utils/style_manager.dart';
import 'package:raff/core/utils/value_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        right: AppPadding.p30,
        left: AppPadding.p30,
        bottom: AppPadding.p30,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              SvgPicture.asset(Assets.imagesLogo, height: AppSize.s37),
              const SizedBox(width: AppPadding.p10),
              Text(AppString.appName, style: StyleManager.textStyle20()),
            ],
          ),
          IconButton(
            onPressed: () {
              GoRouter.of(context).push(AppRouter.searchView);
            },
            icon: SvgPicture.asset(Assets.imagesSearch),
          ),
        ],
      ),
    );
  }
}
