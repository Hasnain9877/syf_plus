import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/music_charts.dart';
import '../models/music_track.dart';
import '../repository/music_provider.dart';
import '../services/music_api_service.dart';

class MusicPlaylistPage extends StatefulWidget {
  final MusicChartPlaylist playlist;

  const MusicPlaylistPage({super.key, required this.playlist});

  @override
  State<MusicPlaylistPage> createState() => _MusicPlaylistPageState();
}

class _MusicPlaylistPageState extends State<MusicPlaylistPage> {
  List<MusicTrack> _tracks = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await MusicApiService().playlist(widget.playlist.id);
      final raw = response['tracks'] ??
          (response['data'] is Map ? (response['data'] as Map)['tracks'] : null) ??
          (response['playlist'] is Map ? (response['playlist'] as Map)['tracks'] : null);
      if (!mounted) return;
      setState(() => _tracks = MusicApiService.tracks(raw));
      try {
        await MusicApiService().recordPlaylistEvent(
          playlistId: widget.playlist.id,
          eventType: 'open',
        );
      } catch (_) {}
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Unable to load this playlist.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff090909),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(widget.playlist.title),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: FilledButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh),
                    label: Text(_error!),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Center(
                      child: widget.playlist.coverUrl.isEmpty
                          ? Container(
                              width: 220,
                              height: 220,
                              color: Colors.white10,
                              child: const Icon(Icons.queue_music,
                                  color: Colors.white, size: 90),
                            )
                          : Image.network(
                              widget.playlist.coverUrl,
                              width: 220,
                              height: 220,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 220,
                                height: 220,
                                color: Colors.white10,
                                child: const Icon(Icons.queue_music,
                                    color: Colors.white, size: 90),
                              ),
                            ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      widget.playlist.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_tracks.length} song${_tracks.length == 1 ? '' : 's'}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white60),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _tracks.isEmpty
                          ? null
                          : () => context
                              .read<MusicProvider>()
                              .play(_tracks.first, from: _tracks),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Play playlist'),
                    ),
                    if (_tracks.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 42),
                        child: Center(
                          child: Text('No songs have been added to this playlist yet.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white54)),
                        ),
                      )
                    else
                      ..._tracks.map(
                        (track) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: track.artworkUrl.isEmpty
                              ? const CircleAvatar(child: Icon(Icons.music_note))
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.network(track.artworkUrl,
                                      width: 48,
                                      height: 48,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const SizedBox(
                                          width: 48,
                                          height: 48,
                                          child: Icon(Icons.music_note,
                                              color: Colors.white54))),
                                ),
                          title: Text(track.title,
                              style: const TextStyle(color: Colors.white)),
                          subtitle: Text(track.artistName,
                              style: const TextStyle(color: Colors.white54)),
                          trailing: IconButton(
                            icon: const Icon(Icons.play_circle,
                                color: Colors.pinkAccent),
                            onPressed: () => context
                                .read<MusicProvider>()
                                .play(track, from: _tracks),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
