import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/music_album.dart';
import '../models/music_track.dart';
import '../repository/music_provider.dart';
import '../services/music_api_service.dart';

class MusicAlbumPage extends StatefulWidget {
  final MusicAlbum album;

  const MusicAlbumPage({super.key, required this.album});

  @override
  State<MusicAlbumPage> createState() => _MusicAlbumPageState();
}

class _MusicAlbumPageState extends State<MusicAlbumPage> {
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
      final response = await MusicApiService().album(widget.album.id);
      final rawTracks = response['tracks'] ??
          (response['data'] is Map
              ? (response['data'] as Map)['tracks']
              : null) ??
          (response['album'] is Map
              ? (response['album'] as Map)['tracks']
              : null);

      if (!mounted) return;
      setState(() => _tracks = MusicApiService.tracks(rawTracks));

      try {
        await MusicApiService().recordAlbumEvent(
          albumId: widget.album.id,
          eventType: 'open',
        );
      } catch (_) {}
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Unable to load this album.');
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
        title: Text(widget.album.title),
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
                    Center(child: _albumArtwork()),
                    const SizedBox(height: 18),
                    Text(
                      widget.album.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.album.artistName} • ${widget.album.type.toUpperCase()}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white60),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_tracks.length} song${_tracks.length == 1 ? '' : 's'}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white38),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _tracks.isEmpty
                          ? null
                          : () => context
                              .read<MusicProvider>()
                              .play(_tracks.first, from: _tracks),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Play album'),
                    ),
                    if (_tracks.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 42),
                        child: Center(
                          child: Text(
                            'No songs have been added to this album yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white54),
                          ),
                        ),
                      )
                    else
                      ..._tracks.map(_trackTile),
                  ],
                ),
    );
  }

  Widget _albumArtwork() {
    if (widget.album.artworkUrl.isEmpty) {
      return Container(
        width: 220,
        height: 220,
        color: Colors.white10,
        child: const Icon(Icons.album, color: Colors.white, size: 90),
      );
    }

    return Image.network(
      widget.album.artworkUrl,
      width: 220,
      height: 220,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: 220,
        height: 220,
        color: Colors.white10,
        child: const Icon(Icons.album, color: Colors.white, size: 90),
      ),
    );
  }

  Widget _trackTile(MusicTrack track) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: track.artworkUrl.isEmpty
          ? const SizedBox(
              width: 48,
              height: 48,
              child: Icon(Icons.music_note, color: Colors.white54),
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(
                track.artworkUrl,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(Icons.music_note, color: Colors.white54),
                ),
              ),
            ),
      title: Text(track.title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(
        track.artistName,
        style: const TextStyle(color: Colors.white54),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.play_circle, color: Colors.pinkAccent),
        onPressed: () =>
            context.read<MusicProvider>().play(track, from: _tracks),
      ),
    );
  }
}
