import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SyfDataMode { ultraSaver, saver, balanced, highQuality }

/// Global performance policy for networking, media and low-end devices.
class AdaptivePerformance {
  AdaptivePerformance._();

  static final AdaptivePerformance instance = AdaptivePerformance._();
  static const _modeKey = 'syf_data_mode_v1';

  final Connectivity _connectivity = Connectivity();
  final ValueNotifier<SyfDataMode> modeNotifier =
      ValueNotifier<SyfDataMode>(SyfDataMode.balanced);
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  List<ConnectivityResult> _connections = const [ConnectivityResult.none];
  SyfDataMode _mode = SyfDataMode.balanced;

  SyfDataMode get mode => _mode;
  bool get isOffline => _connections.every((e) => e == ConnectivityResult.none);
  bool get isMobile => _connections.contains(ConnectivityResult.mobile);
  bool get isWifiOrEthernet => _connections.any(
        (e) => e == ConnectivityResult.wifi || e == ConnectivityResult.ethernet,
      );

  bool get liteModeEnabled => _mode == SyfDataMode.ultraSaver;
  bool get reduceAnimations => liteModeEnabled || _mode == SyfDataMode.saver;
  bool get dataSaverEnabled =>
      liteModeEnabled ||
      _mode == SyfDataMode.saver ||
      (_mode == SyfDataMode.balanced && isMobile);
  bool get allowAutoplay => !dataSaverEnabled;
  bool get allowPrefetch => !dataSaverEnabled && !isOffline;
  bool get allowBackgroundSync =>
      !isOffline && !liteModeEnabled && !dataSaverEnabled;
  bool get allowNonEssentialAnimations => !reduceAnimations;
  bool get allowHighResolutionImages =>
      _mode == SyfDataMode.highQuality || (_mode == SyfDataMode.balanced && isWifiOrEthernet);

  String get networkProfile {
    if (isOffline) return 'offline';
    if (liteModeEnabled) return 'lite';
    if (_mode == SyfDataMode.saver) return '3g';
    if (isMobile) return '3g';
    if (isWifiOrEthernet && _mode == SyfDataMode.highQuality) return 'wifi-hq';
    return isWifiOrEthernet ? 'wifi' : 'balanced';
  }

  Duration get connectTimeout => dataSaverEnabled
      ? const Duration(seconds: 35)
      : const Duration(seconds: 20);
  Duration get receiveTimeout => dataSaverEnabled
      ? const Duration(seconds: 75)
      : const Duration(seconds: 45);
  int get maxRetries => dataSaverEnabled ? 3 : 2;

  int get preferredPageSize {
    switch (_mode) {
      case SyfDataMode.ultraSaver:
        return 5;
      case SyfDataMode.saver:
        return 8;
      case SyfDataMode.balanced:
        return isMobile ? 10 : 15;
      case SyfDataMode.highQuality:
        return 20;
    }
  }

  Duration get responseMemoryTtl => liteModeEnabled
      ? const Duration(seconds: 60)
      : dataSaverEnabled
          ? const Duration(seconds: 35)
          : const Duration(seconds: 15);

  int get maxMemoryCacheEntries {
    switch (_mode) {
      case SyfDataMode.ultraSaver:
        return 40;
      case SyfDataMode.saver:
        return 70;
      case SyfDataMode.balanced:
        return isMobile ? 100 : 160;
      case SyfDataMode.highQuality:
        return 220;
    }
  }

  int get imageCacheMaximumSizeBytes {
    switch (_mode) {
      case SyfDataMode.ultraSaver:
        return 24 << 20;
      case SyfDataMode.saver:
        return 40 << 20;
      case SyfDataMode.balanced:
        return isMobile ? 64 << 20 : 100 << 20;
      case SyfDataMode.highQuality:
        return 160 << 20;
    }
  }

  int get imageCacheMaximumEntries {
    switch (_mode) {
      case SyfDataMode.ultraSaver:
        return 80;
      case SyfDataMode.saver:
        return 140;
      case SyfDataMode.balanced:
        return isMobile ? 220 : 350;
      case SyfDataMode.highQuality:
        return 500;
    }
  }

  int get imageCacheScalePercent {
    switch (_mode) {
      case SyfDataMode.ultraSaver:
        return 40;
      case SyfDataMode.saver:
        return 60;
      case SyfDataMode.balanced:
        return isMobile ? 70 : 100;
      case SyfDataMode.highQuality:
        return 100;
    }
  }

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_modeKey);
    _mode = SyfDataMode.values.firstWhere(
      (value) => value.name == saved,
      orElse: () => SyfDataMode.balanced,
    );
    modeNotifier.value = _mode;
    _connections = await _connectivity.checkConnectivity();
    await _subscription?.cancel();
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      _connections = results.isEmpty ? const [ConnectivityResult.none] : results;
    });
    applyImageCachePolicy();
  }

  Future<void> setMode(SyfDataMode value) async {
    _mode = value;
    modeNotifier.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modeKey, value.name);
    applyImageCachePolicy();
  }

  void applyImageCachePolicy() {
    PaintingBinding.instance.imageCache.maximumSize = imageCacheMaximumEntries;
    PaintingBinding.instance.imageCache.maximumSizeBytes =
        imageCacheMaximumSizeBytes;
    if (liteModeEnabled) {
      PaintingBinding.instance.imageCache.clearLiveImages();
    }
  }

  int scaledCacheDimension(double logicalPixels, double devicePixelRatio) {
    final raw = logicalPixels * devicePixelRatio;
    final scaled = raw * imageCacheScalePercent / 100;
    return scaled.round().clamp(64, 2160);
  }
}
