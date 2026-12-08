import 'package:flutter/material.dart';
import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/services/app_config.dart';
import 'package:raff/core/services/remote_config_snapshot.dart';
import 'package:raff/core/theme/app_colors.dart';

/// Blocking gate driven by the Remote Config snapshot.
///
/// Maintenance mode and a forced update replace the whole app shell with a
/// bilingual explanation screen (following the current locale); in every
/// other case [child] renders untouched. With no Firebase configured the
/// snapshot stays at its defaults, so the gate never blocks.
class AppGate extends StatelessWidget {
  const AppGate({
    super.key,
    required this.snapshot,
    required this.child,
    this.currentVersion = AppConfig.appVersion,
  });

  final RemoteConfigSnapshot snapshot;
  final Widget child;
  final String currentVersion;

  @override
  Widget build(BuildContext context) {
    final decision = decideAppGate(snapshot, currentVersion: currentVersion);
    switch (decision) {
      case AppGateDecision.none:
        return child;
      case AppGateDecision.maintenance:
        return _GateScreen(
          icon: Icons.construction_rounded,
          title: AppStrings.of(context).maintenanceTitle,
          body: _maintenanceBody(context),
        );
      case AppGateDecision.forceUpdate:
        return _GateScreen(
          icon: Icons.system_update_rounded,
          title: AppStrings.of(context).forceUpdateTitle,
          body: AppStrings.of(context).forceUpdateBody,
        );
    }
  }

  String _maintenanceBody(BuildContext context) {
    final strings = AppStrings.of(context);
    final remoteMessage = snapshot.maintenanceMessage(
      isArabic: strings.isArabic,
    );
    return remoteMessage.isNotEmpty ? remoteMessage : strings.maintenanceBody;
  }
}

class _GateScreen extends StatelessWidget {
  const _GateScreen({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 72, color: AppColors.coral),
                const SizedBox(height: 24),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.cream,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted, fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
