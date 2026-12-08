import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/localization/locale_cubit.dart';
import 'package:raff/core/utils/color_manager.dart';
import 'package:raff/core/utils/image_assets.dart';
import 'package:raff/core/utils/style_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Logo mark + app name + language toggle (ع/EN).
class CustomAppBar extends StatelessWidget {
  const CustomAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Row(
      children: <Widget>[
        SvgPicture.asset(Assets.imagesLogo, height: 38),
        const SizedBox(width: 10),
        Text(
          strings.appTitle,
          style: StyleManager.textStyle20(fontWeight: FontWeight.w800),
        ),
        const Spacer(),
        OutlinedButton(
          onPressed: () => context.read<LocaleCubit>().toggle(),
          style: OutlinedButton.styleFrom(
            foregroundColor: ColorManager.amber,
            side: const BorderSide(color: ColorManager.wood),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            minimumSize: const Size(52, 38),
          ),
          child: Text(
            strings.languageToggleLabel,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
