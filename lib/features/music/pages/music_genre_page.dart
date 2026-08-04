import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/music_genre.dart';
import '../models/music_track.dart';
import '../services/music_api_service.dart';
import '../repository/music_provider.dart';

class MusicGenrePage extends StatefulWidget {
  final MusicGenre genre;
  const MusicGenrePage({super.key, required this.genre});
  @override
  State<MusicGenrePage> createState() => _S();
}

class _S extends State<MusicGenrePage> {
  List<MusicTrack> tracks = [];
  @override
  void initState() {
    super.initState();
    MusicApiService().genre(widget.genre.id).then((v) {
      if (mounted) setState(() => tracks = v);
    });
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    backgroundColor: const Color(0xff090909),
    appBar: AppBar(
      title: Text(widget.genre.name),
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
    ),
    body: ListView(
      children: tracks
          .map(
            (t) => ListTile(
              title: Text(t.title, style: const TextStyle(color: Colors.white)),
              subtitle: Text(
                t.artistName,
                style: const TextStyle(color: Colors.white60),
              ),
              onTap: () => c.read<MusicProvider>().play(t, from: tracks),
              trailing: const Icon(Icons.play_circle, color: Colors.pinkAccent),
            ),
          )
          .toList(),
    ),
  );
}
