import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/utils/color_manager.dart';
import 'package:raff/core/utils/style_manager.dart';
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
      style: StyleManager.textStyle16(),
      decoration: InputDecoration(
        filled: true,
        fillColor: ColorManager.navyCard,
        hintText: strings.searchHint,
        hintStyle: StyleManager.textStyle16(color: ColorManager.muted),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: ColorManager.amber,
        ),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: onClear,
                icon: const Icon(
                  Icons.close_rounded,
                  color: ColorManager.muted,
                ),
              ),
        enabledBorder: _border(ColorManager.wood),
        focusedBorder: _border(ColorManager.coral),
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
