import 'package:flutter/material.dart';

import '../core/performance/adaptive_performance.dart';
import '../services/video_playback_preferences.dart';
import '../utils/color.dart';

class VideoDataSettingsPage extends StatefulWidget {
  const VideoDataSettingsPage({super.key});

  @override
  State<VideoDataSettingsPage> createState() => _VideoDataSettingsPageState();
}

class _VideoDataSettingsPageState extends State<VideoDataSettingsPage> {
  SyfDataMode _mode = AdaptivePerformance.instance.mode;

  Future<void> _setMode(SyfDataMode? mode) async {
    if (mode == null) return;
    await AdaptivePerformance.instance.setMode(mode);
    await VideoPlaybackPreferences.saveMode(_videoModeFor(mode));
    if (!mounted) return;
    setState(() => _mode = mode);
  }

  VideoQualityMode _videoModeFor(SyfDataMode mode) {
    switch (mode) {
      case SyfDataMode.ultraSaver:
      case SyfDataMode.saver:
        return VideoQualityMode.dataSaver;
      case SyfDataMode.balanced:
        return VideoQualityMode.auto;
      case SyfDataMode.highQuality:
        return VideoQualityMode.highest;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: AppBar(
        title: const Text('Performance & Data Usage'),
        backgroundColor: appbgcolor,
      ),
      body: ListView(
        children: [
          _option(
            SyfDataMode.ultraSaver,
            'Lite Mode',
            'Best for 2G, weak 3G and low-memory phones. Disables autoplay, reduces animations, background work and media quality.',
            Icons.battery_saver_outlined,
          ),
          _option(
            SyfDataMode.saver,
            'Data Saver',
            'Uses smaller images, 240p/360p video, fewer items per page and limited preloading.',
            Icons.data_saver_on_outlined,
          ),
          _option(
            SyfDataMode.balanced,
            'Balanced (recommended)',
            'Automatically saves data on mobile networks and uses better quality on Wi-Fi.',
            Icons.tune,
          ),
          _option(
            SyfDataMode.highQuality,
            'High Quality',
            'Uses higher-resolution media and larger page sizes. Best on fast Wi-Fi and powerful phones.',
            Icons.high_quality_outlined,
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Text(
              'The selected mode applies across Feed, Reels, Stories, Music, Radio, Live, Marketplace and API loading.',
              style: TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _option(
    SyfDataMode mode,
    String title,
    String subtitle,
    IconData icon,
  ) {
    return RadioListTile<SyfDataMode>(
      value: mode,
      groupValue: _mode,
      onChanged: _setMode,
      secondary: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      activeColor: colorPrimary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    );
  }
}
