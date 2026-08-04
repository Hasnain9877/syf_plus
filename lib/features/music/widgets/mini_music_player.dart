import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repository/music_provider.dart';
import '../pages/music_player_page.dart';

class MiniMusicPlayer extends StatelessWidget {
  const MiniMusicPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (context, music, _) {
        final track = music.currentTrack;
        if (track == null) return const SizedBox.shrink();
        return Material(
          color: const Color(0xFF171717),
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MusicPlayerPage()),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 66,
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: track.artworkUrl.isEmpty
                          ? Container(
                              width: 50,
                              height: 50,
                              color: Colors.white10,
                              child: const Icon(
                                Icons.music_note,
                                color: Colors.white,
                              ),
                            )
                          : Image.network(
                              track.artworkUrl,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const SizedBox(
                                width: 50,
                                height: 50,
                                child: Icon(
                                  Icons.music_note,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            track.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            track.artistName,
                            maxLines: 1,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: music.playing ? music.pause : music.resume,
                      icon: Icon(
                        music.playing ? Icons.pause_circle : Icons.play_circle,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
