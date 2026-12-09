import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class CustomSearchTextField extends StatelessWidget {
  const CustomSearchTextField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      style: AppTextStyles.textStyle16(color: AppColors.cream),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.navyCard,
        hintText: strings.searchHint,
        hintStyle: AppTextStyles.textStyle16(color: AppColors.muted),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.amber),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded, color: AppColors.muted),
              ),
        enabledBorder: _border(AppColors.wood),
        focusedBorder: _border(AppColors.coral),
      ),
    );
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color),
    );
  }
}
