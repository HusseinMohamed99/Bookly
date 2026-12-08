import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/widgets/custom_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const transitionDuration = Duration(milliseconds: 250);

Future<void> urlLauncher(BuildContext context, String? url) async {
  if (url == null || url.isEmpty) {
    return;
  }
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  } else if (context.mounted) {
    customSnackBar(context, '${AppStrings.of(context).couldNotLaunch}: $url');
  }
}
