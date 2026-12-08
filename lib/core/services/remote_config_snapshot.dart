import 'package:raff/core/services/app_config.dart';
import 'package:raff/core/utils/version_utils.dart';

/// Immutable view of the Remote Config values Raff cares about.
///
/// Pure Dart (no Firebase types) so parsing and gate decisions are
/// unit-testable without any plugin or network.
class RemoteConfigSnapshot {
  const RemoteConfigSnapshot({
    this.latestVersion = AppConfig.appVersion,
    this.minSupportedVersion = '2.0.0',
    this.forceUpdateEnabled = false,
    this.maintenanceMode = false,
    this.maintenanceMessageAr = '',
    this.maintenanceMessageEn = '',
  });

  /// Safe defaults used before/without a successful fetch. Nothing here
  /// can block the user: no maintenance, no forced update.
  static const RemoteConfigSnapshot defaults = RemoteConfigSnapshot();

  final String latestVersion;
  final String minSupportedVersion;
  final bool forceUpdateEnabled;
  final bool maintenanceMode;
  final String maintenanceMessageAr;
  final String maintenanceMessageEn;

  /// In-app defaults registered with Remote Config, so the same values
  /// apply even if the server has no parameters published yet.
  static Map<String, Object> get remoteConfigDefaults => <String, Object>{
    'latest_version': defaults.latestVersion,
    'min_supported_version': defaults.minSupportedVersion,
    'force_update_enabled': defaults.forceUpdateEnabled,
    'maintenance_mode': defaults.maintenanceMode,
    'maintenance_message_ar': defaults.maintenanceMessageAr,
    'maintenance_message_en': defaults.maintenanceMessageEn,
  };

  /// Tolerant parsing: missing keys fall back to [defaults], booleans may
  /// arrive as `bool` or `'true'`/`'false'` strings, and empty version
  /// strings fall back instead of comparing as 0.0.0.
  factory RemoteConfigSnapshot.fromMap(Map<String, Object?> values) {
    String stringValue(String key, String fallback) {
      final value = values[key]?.toString().trim() ?? '';
      return value.isEmpty ? fallback : value;
    }

    bool boolValue(String key, bool fallback) {
      final value = values[key];
      if (value is bool) {
        return value;
      }
      if (value is String) {
        final normalized = value.trim().toLowerCase();
        if (normalized == 'true' || normalized == '1') {
          return true;
        }
        if (normalized == 'false' || normalized == '0') {
          return false;
        }
      }
      return fallback;
    }

    return RemoteConfigSnapshot(
      latestVersion: stringValue('latest_version', defaults.latestVersion),
      minSupportedVersion: stringValue(
        'min_supported_version',
        defaults.minSupportedVersion,
      ),
      forceUpdateEnabled: boolValue(
        'force_update_enabled',
        defaults.forceUpdateEnabled,
      ),
      maintenanceMode: boolValue('maintenance_mode', defaults.maintenanceMode),
      maintenanceMessageAr:
          values['maintenance_message_ar']?.toString().trim() ?? '',
      maintenanceMessageEn:
          values['maintenance_message_en']?.toString().trim() ?? '',
    );
  }

  String maintenanceMessage({required bool isArabic}) {
    final message = isArabic ? maintenanceMessageAr : maintenanceMessageEn;
    if (message.isNotEmpty) {
      return message;
    }
    // Fall back to the other language rather than showing nothing.
    return isArabic ? maintenanceMessageEn : maintenanceMessageAr;
  }

  @override
  bool operator ==(Object other) =>
      other is RemoteConfigSnapshot &&
      other.latestVersion == latestVersion &&
      other.minSupportedVersion == minSupportedVersion &&
      other.forceUpdateEnabled == forceUpdateEnabled &&
      other.maintenanceMode == maintenanceMode &&
      other.maintenanceMessageAr == maintenanceMessageAr &&
      other.maintenanceMessageEn == maintenanceMessageEn;

  @override
  int get hashCode => Object.hash(
    latestVersion,
    minSupportedVersion,
    forceUpdateEnabled,
    maintenanceMode,
    maintenanceMessageAr,
    maintenanceMessageEn,
  );
}

/// What the app shell should show for a given snapshot.
enum AppGateDecision { none, maintenance, forceUpdate }

/// Gate rules, in priority order:
/// 1. Maintenance mode blocks everyone.
/// 2. Force update blocks only when explicitly enabled *and* the running
///    version is below `min_supported_version`.
/// 3. Otherwise the app runs normally (a newer `latest_version` alone
///    never blocks).
AppGateDecision decideAppGate(
  RemoteConfigSnapshot snapshot, {
  String currentVersion = AppConfig.appVersion,
}) {
  if (snapshot.maintenanceMode) {
    return AppGateDecision.maintenance;
  }
  if (snapshot.forceUpdateEnabled &&
      isVersionLessThan(currentVersion, snapshot.minSupportedVersion)) {
    return AppGateDecision.forceUpdate;
  }
  return AppGateDecision.none;
}
