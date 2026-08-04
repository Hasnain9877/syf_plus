import 'dart:async';

import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:provider/provider.dart';

import '../repository/music_provider.dart';
import 'music_queue_page.dart';

class MusicPlayerPage extends StatefulWidget {
  const MusicPlayerPage({super.key});

  @override
  State<MusicPlayerPage> createState() => _MusicPlayerPageState();
}

class _MusicPlayerPageState extends State<MusicPlayerPage> {
  Timer? _sleepTimer;

  @override
  void dispose() {
    _sleepTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final music = context.watch<MusicProvider>();
    final track = music.currentTrack;
    return Scaffold(
      backgroundColor: const Color(0xFF090909),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Now playing'),
        actions: [
          IconButton(
            onPressed: () => _showSleepTimer(context),
            icon: const Icon(Icons.bedtime_outlined),
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MusicQueuePage()),
            ),
            icon: const Icon(Icons.queue_music),
          ),
        ],
      ),
      body: track == null
          ? const Center(
              child: Text(
                'Nothing is playing',
                style: TextStyle(color: Colors.white),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: track.artworkUrl.isEmpty
                        ? Container(
                            color: Colors.white10,
                            child: const Icon(
                              Icons.music_note,
                              color: Colors.white,
                              size: 90,
                            ),
                          )
                        : Image.network(track.artworkUrl, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            track.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            track.artistName,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => music.toggleLike(track),
                      icon: Icon(
                        track.isLiked ? Icons.favorite : Icons.favorite_border,
                        color: Colors.pinkAccent,
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.share_outlined,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                ProgressBar(
                  progress: music.position,
                  total: music.duration,
                  progressBarColor: Colors.pinkAccent,
                  baseBarColor: Colors.white12,
                  thumbColor: Colors.pinkAccent,
                  onSeek: music.seek,
                  timeLabelTextStyle: const TextStyle(color: Colors.white60),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    IconButton(
                      onPressed: music.toggleShuffle,
                      icon: Icon(
                        Icons.shuffle,
                        color: music.shuffle
                            ? Colors.pinkAccent
                            : Colors.white70,
                      ),
                    ),
                    IconButton(
                      onPressed: music.previous,
                      icon: const Icon(
                        Icons.skip_previous,
                        color: Colors.white,
                        size: 42,
                      ),
                    ),
                    IconButton(
                      onPressed: music.playing ? music.pause : music.resume,
                      icon: Icon(
                        music.playing
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_fill,
                        color: Colors.white,
                        size: 76,
                      ),
                    ),
                    IconButton(
                      onPressed: music.next,
                      icon: const Icon(
                        Icons.skip_next,
                        color: Colors.white,
                        size: 42,
                      ),
                    ),
                    IconButton(
                      onPressed: music.cycleRepeat,
                      icon: Icon(
                        music.repeatMode == RepeatMode.one
                            ? Icons.repeat_one
                            : Icons.repeat,
                        color: music.repeatMode == RepeatMode.off
                            ? Colors.white70
                            : Colors.pinkAccent,
                      ),
                    ),
                  ],
                ),
                if (track.lyrics.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  const Text(
                    'Lyrics',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    track.lyrics,
                    style: const TextStyle(color: Colors.white70, height: 1.6),
                  ),
                ],
              ],
            ),
    );
  }

  Future<void> _showSleepTimer(BuildContext context) async {
    final minutes = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Sleep timer')),
            for (final value in [15, 30, 45, 60])
              ListTile(
                title: Text('$value minutes'),
                onTap: () => Navigator.pop(context, value),
              ),
            ListTile(
              title: const Text('Cancel timer'),
              onTap: () => Navigator.pop(context, 0),
            ),
          ],
        ),
      ),
    );
    if (minutes == null) return;
    _sleepTimer?.cancel();
    if (minutes > 0) {
      _sleepTimer = Timer(
        Duration(minutes: minutes),
        () => context.read<MusicProvider>().pause(),
      );
    }
  }
}
