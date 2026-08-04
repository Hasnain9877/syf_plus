import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../repository/music_provider.dart';

class MusicQueuePage extends StatelessWidget {
  const MusicQueuePage({super.key});

  @override
  Widget build(BuildContext context) {
    final music = context.watch<MusicProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF090909),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Up next'),
        actions: [
          TextButton(
            onPressed: music.queue.isEmpty ? null : music.clearQueue,
            child: const Text('Clear'),
          ),
        ],
      ),
      body: music.queue.isEmpty
          ? const Center(
              child: Text(
                'Your queue is empty',
                style: TextStyle(color: Colors.white70),
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: music.queue.length,
              onReorder: music.reorderQueue,
              itemBuilder: (context, index) {
                final track = music.queue[index];
                final active = track.id == music.currentTrack?.id;
                return ListTile(
                  key: ValueKey(track.id),
                  selected: active,
                  selectedTileColor: Colors.white10,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: track.artworkUrl.isEmpty
                        ? Container(
                            width: 48,
                            height: 48,
                            color: Colors.white10,
                            child: const Icon(
                              Icons.music_note,
                              color: Colors.white54,
                            ),
                          )
                        : Image.network(
                            track.artworkUrl,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                          ),
                  ),
                  title: Text(
                    track.title,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    track.artistName,
                    style: const TextStyle(color: Colors.white54),
                  ),
                  onTap: () => music.play(track),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white54),
                    onPressed: () => music.removeFromQueue(track.id),
                  ),
                );
              },
            ),
    );
  }
}
