import 'package:bookly/core/utils/style_manager.dart';
import 'package:flutter/material.dart';

class CustomErrorWidget extends StatelessWidget {
  const CustomErrorWidget({super.key, required this.errorMessage});
  final String errorMessage;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          errorMessage,
          textAlign: TextAlign.center,
          style: StyleManager.textStyle18(),
        ),
      ),
    );
  }
}
