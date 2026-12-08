import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:raff/core/services/app_config.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Guarded Sentry startup.
///
/// With no `SENTRY_DSN` dart-define the app runner is invoked directly and
/// Sentry is never initialized. With a DSN, the runner executes inside
/// `SentryFlutter.init` so uncaught errors are captured. No PII is sent
/// (`sendDefaultPii: false`) and the traces sample rate is kept low.
abstract final class SentryService {
  static Future<void> runGuarded(FutureOr<void> Function() appRunner) async {
    if (!AppConfig.isSentryConfigured) {
      if (kDebugMode) {
        debugPrint(
          'SentryService: SENTRY_DSN dart-define absent; '
          'running without Sentry.',
        );
      }
      await appRunner();
      return;
    }

    await SentryFlutter.init((options) {
      options
        ..dsn = AppConfig.sentryDsn.trim()
        ..environment = AppConfig.appEnv
        ..release = 'raff@${AppConfig.appVersion}+${AppConfig.appBuildNumber}'
        ..tracesSampleRate = 0.2
        ..sendDefaultPii = false
        ..debug = false;
    }, appRunner: () async => appRunner());
  }
}
