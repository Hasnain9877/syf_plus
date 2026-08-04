import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Final release resilience layer. Optional SDK failures are reported without
/// taking down the whole application, while fatal Flutter errors remain visible
/// in debug builds.
class AppResilience with WidgetsBindingObserver {
  AppResilience._();

  static final AppResilience instance = AppResilience._();

  void install() {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      _report('flutter', details.exception, details.stack);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      _report('platform', error, stack);
      return true;
    };

    WidgetsBinding.instance.addObserver(this);
  }

  Future<T?> optional<T>(
    String component,
    Future<T> Function() action,
  ) async {
    try {
      return await action();
    } catch (error, stack) {
      _report(component, error, stack);
      return null;
    }
  }

  @override
  void didHaveMemoryPressure() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }

  void _report(String component, Object error, StackTrace? stack) {
    debugPrint('[SYF resilience][$component] $error');
    if (kDebugMode && stack != null) {
      debugPrintStack(stackTrace: stack);
    }
  }
}
