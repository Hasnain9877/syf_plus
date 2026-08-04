import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/performance/adaptive_performance.dart';
import '../core/performance/media_policy.dart';

enum VideoQualityMode { auto, dataSaver, wifiHd, highest }

class VideoPlaybackPreferences {
  static const _modeKey = 'video_quality_mode';
  static const _mobilePreloadKey = 'video_mobile_preload';
  static const _retryCountKey = 'video_retry_count';

  static Future<VideoQualityMode> loadMode() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_modeKey) ?? VideoQualityMode.auto.name;
    return VideoQualityMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => VideoQualityMode.auto,
    );
  }

  static Future<void> saveMode(VideoQualityMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modeKey, mode.name);
  }

  static Future<bool> allowMobilePreload() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_mobilePreloadKey) ?? false;
  }

  static Future<void> saveMobilePreload(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_mobilePreloadKey, enabled);
  }

  static Future<int> retryCount() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getInt(_retryCountKey) ?? 3).clamp(1, 5);
  }

  static Future<List<String>> candidateUrls({
    required String fallbackUrl,
    String? hlsUrl,
    Map<String, String>? qualities,
  }) async {
    final mode = await loadMode();
    final adaptive = AdaptivePerformance.instance;
    final targetHeight = SyfMediaPolicy.instance.preferredVideoHeight;
    final links = qualities ?? const <String, String>{};
    final connectivity = await Connectivity().checkConnectivity();
    final onWifi = connectivity.contains(ConnectivityResult.wifi) ||
        connectivity.contains(ConnectivityResult.ethernet);

    final ordered = <String>[];

    void addUrl(String? value) {
      final url = value?.trim() ?? '';
      if (url.isNotEmpty && !ordered.contains(url)) ordered.add(url);
    }

    void addQualities(List<String> names) {
      for (final name in names) {
        addUrl(links[name]);
      }
    }

    switch (mode) {
      case VideoQualityMode.dataSaver:
        addQualities(['240p', '360p', '480p']);
        addUrl(hlsUrl);
        break;
      case VideoQualityMode.wifiHd:
        if (onWifi) {
          addUrl(hlsUrl);
          addQualities(['1080p', '720p', '480p', '360p', '240p']);
        } else {
          addQualities(['240p', '360p', '480p']);
          addUrl(hlsUrl);
        }
        break;
      case VideoQualityMode.highest:
        addUrl(hlsUrl);
        addQualities(['1080p', '720p', '480p', '360p', '240p']);
        break;
      case VideoQualityMode.auto:
        if (adaptive.dataSaverEnabled || targetHeight <= 360) {
          addQualities(['240p', '360p', '480p']);
          addUrl(hlsUrl);
        } else {
          addUrl(hlsUrl);
          addQualities(
            onWifi
                ? ['720p', '480p', '360p', '1080p', '240p']
                : ['480p', '360p', '240p', '720p'],
          );
        }
        break;
    }

    addUrl(fallbackUrl);
    return ordered;
  }

  static Future<String> selectUrl({
    required String fallbackUrl,
    String? hlsUrl,
    Map<String, String>? qualities,
  }) async {
    final urls = await candidateUrls(
      fallbackUrl: fallbackUrl,
      hlsUrl: hlsUrl,
      qualities: qualities,
    );
    return urls.isEmpty ? '' : urls.first;
  }
}
