import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:raff/core/services/app_config.dart';
import 'package:raff/core/services/remote_config_snapshot.dart';

/// Guarded Firebase + Remote Config initialization.
///
/// Offline-first contract: initialization/fetching failing for any reason
/// (offline, bad config, timeout) keeps the app running on
/// [RemoteConfigSnapshot.defaults] and nothing here throws. Android uses
/// the committed `google-services.json` (native config, via the
/// google-services Gradle plugin); explicit `--dart-define` options from
/// [AppConfig] take precedence when supplied (e.g. iOS, which has no
/// committed plist yet).
class FirebaseService {
  FirebaseService({bool? configuredOverride})
    : _isConfigured = configuredOverride ?? AppConfig.isFirebaseConfigured;

  final bool _isConfigured;

  final StreamController<RemoteConfigSnapshot> _snapshots =
      StreamController<RemoteConfigSnapshot>.broadcast();

  RemoteConfigSnapshot _current = RemoteConfigSnapshot.defaults;
  bool _initialized = false;

  /// Latest known snapshot (defaults until a fetch succeeds).
  RemoteConfigSnapshot get currentSnapshot => _current;

  /// Emits whenever a fetch/activation produces a new snapshot.
  Stream<RemoteConfigSnapshot> get snapshots => _snapshots.stream;

  bool get isInitialized => _initialized;

  /// Returns true only when Firebase was configured and initialized.
  Future<bool> init() async {
    try {
      if (_isConfigured) {
        await Firebase.initializeApp(
          options: FirebaseOptions(
            apiKey: AppConfig.firebaseApiKey.trim(),
            appId: AppConfig.firebaseAppId.trim(),
            messagingSenderId: AppConfig.firebaseMessagingSenderId.trim(),
            projectId: AppConfig.firebaseProjectId.trim(),
            storageBucket: AppConfig.firebaseStorageBucket.trim().isEmpty
                ? null
                : AppConfig.firebaseStorageBucket.trim(),
          ),
        );
      } else {
        // Native config (Android google-services.json). Throws when no
        // native config exists (e.g. iOS without plist) — caught below,
        // app continues without Firebase.
        await Firebase.initializeApp();
      }

      final remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          // Short timeout: startup must never hang on the network.
          fetchTimeout: const Duration(seconds: 5),
          minimumFetchInterval: const Duration(minutes: 15),
        ),
      );
      await remoteConfig.setDefaults(RemoteConfigSnapshot.remoteConfigDefaults);
      _publish(_readSnapshot(remoteConfig));

      try {
        await remoteConfig.fetchAndActivate().timeout(
          const Duration(seconds: 5),
        );
        _publish(_readSnapshot(remoteConfig));
      } catch (error) {
        // Offline or throttled: defaults/cached values stay in effect.
        if (kDebugMode) {
          debugPrint('FirebaseService: Remote Config fetch skipped: $error');
        }
      }

      _initialized = true;
      return true;
    } catch (error) {
      if (kDebugMode) {
        debugPrint(
          'FirebaseService: initialization failed, continuing: $error',
        );
      }
      return false;
    }
  }

  RemoteConfigSnapshot _readSnapshot(FirebaseRemoteConfig remoteConfig) {
    return RemoteConfigSnapshot.fromMap(<String, Object?>{
      'latest_version': remoteConfig.getString('latest_version'),
      'min_supported_version': remoteConfig.getString('min_supported_version'),
      'force_update_enabled': remoteConfig.getBool('force_update_enabled'),
      'maintenance_mode': remoteConfig.getBool('maintenance_mode'),
      'maintenance_message_ar': remoteConfig.getString(
        'maintenance_message_ar',
      ),
      'maintenance_message_en': remoteConfig.getString(
        'maintenance_message_en',
      ),
    });
  }

  void _publish(RemoteConfigSnapshot snapshot) {
    if (snapshot == _current) {
      return;
    }
    _current = snapshot;
    if (!_snapshots.isClosed) {
      _snapshots.add(snapshot);
    }
  }

  Future<void> dispose() => _snapshots.close();
}
