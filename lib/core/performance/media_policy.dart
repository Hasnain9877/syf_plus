import 'adaptive_performance.dart';

class SyfMediaPolicy {
  SyfMediaPolicy._();

  static final SyfMediaPolicy instance = SyfMediaPolicy._();
  AdaptivePerformance get _performance => AdaptivePerformance.instance;

  bool get autoplayVideo => _performance.allowAutoplay;
  bool get preloadNextVideo => _performance.allowPrefetch;
  bool get allowAnimatedImages => _performance.allowNonEssentialAnimations;
  bool get preferAudioOnlyLive =>
      _performance.liteModeEnabled || _performance.networkProfile == '2g';

  int get preferredVideoHeight {
    switch (_performance.mode) {
      case SyfDataMode.ultraSaver:
        return 240;
      case SyfDataMode.saver:
        return 360;
      case SyfDataMode.balanced:
        return _performance.isMobile ? 360 : 720;
      case SyfDataMode.highQuality:
        return _performance.isMobile ? 720 : 1080;
    }
  }

  int get preferredAudioBitrateKbps {
    switch (_performance.mode) {
      case SyfDataMode.ultraSaver:
        return 32;
      case SyfDataMode.saver:
        return 48;
      case SyfDataMode.balanced:
        return _performance.isMobile ? 64 : 96;
      case SyfDataMode.highQuality:
        return 128;
    }
  }

  int get liveVideoFps => _performance.liteModeEnabled
      ? 12
      : _performance.dataSaverEnabled
          ? 15
          : 24;
  int get liveVideoBitrateKbps => _performance.liteModeEnabled
      ? 180
      : _performance.dataSaverEnabled
          ? 250
          : 700;
  int get maxConcurrentMediaLoads => _performance.liteModeEnabled
      ? 1
      : _performance.dataSaverEnabled
          ? 1
          : 3;
  Duration get videoInitializeTimeout => _performance.dataSaverEnabled
      ? const Duration(seconds: 30)
      : const Duration(seconds: 18);
  Duration get mediaCacheMaxAge => _performance.liteModeEnabled
      ? const Duration(days: 2)
      : _performance.dataSaverEnabled
          ? const Duration(days: 3)
          : const Duration(days: 7);
}
