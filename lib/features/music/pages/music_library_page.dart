import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/music_track.dart';
import '../repository/music_provider.dart';

class MusicLibraryPage extends StatefulWidget {
  const MusicLibraryPage({super.key});

  @override
  State<MusicLibraryPage> createState() => _MusicLibraryPageState();
}

class _MusicLibraryPageState extends State<MusicLibraryPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<MusicProvider>().loadLibrary());
  }

  @override
  Widget build(BuildContext context) {
    final music = context.watch<MusicProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF090909),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Your Library'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createPlaylist(context),
        icon: const Icon(Icons.playlist_add),
        label: const Text('Playlist'),
      ),
      body: music.libraryLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: music.loadLibrary,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                children: [
                  _heading('Liked Songs', music.likedTracks.length),
                  if (music.likedTracks.isEmpty)
                    _empty('Like songs to find them here.'),
                  ...music.likedTracks.map(
                    (track) => _track(context, track, music.likedTracks),
                  ),
                  _heading('Recently Played', music.recentlyPlayed.length),
                  if (music.recentlyPlayed.isEmpty)
                    _empty(
                      'Start listening and your history will appear here.',
                    ),
                  ...music.recentlyPlayed
                      .take(30)
                      .map(
                        (track) => _track(context, track, music.recentlyPlayed),
                      ),
                  _heading('Playlists', music.playlists.length),
                  if (music.playlists.isEmpty)
                    _empty('Create your first playlist.'),
                  ...music.playlists.map(
                    (playlist) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        child: Icon(Icons.queue_music),
                      ),
                      title: Text(
                        '${playlist['name'] ?? 'Playlist'}',
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        playlist['is_public'] == false ? 'Private' : 'Public',
                        style: const TextStyle(color: Colors.white54),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _heading(String title, int count) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 8),
    child: Text(
      '$title  $count',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  Widget _empty(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Text(text, style: const TextStyle(color: Colors.white54)),
  );

  Widget _track(
    BuildContext context,
    MusicTrack track,
    List<MusicTrack> source,
  ) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: track.artworkUrl.isEmpty
          ? Container(
              width: 48,
              height: 48,
              color: Colors.white10,
              child: const Icon(Icons.music_note, color: Colors.white54),
            )
          : Image.network(
              track.artworkUrl,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
            ),
    ),
    title: Text(track.title, style: const TextStyle(color: Colors.white)),
    subtitle: Text(
      track.artistName,
      style: const TextStyle(color: Colors.white54),
    ),
    trailing: const Icon(Icons.play_arrow, color: Colors.white70),
    onTap: () => context.read<MusicProvider>().play(track, from: source),
  );

  Future<void> _createPlaylist(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New playlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Playlist name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty && context.mounted) {
      await context.read<MusicProvider>().createPlaylist(name);
    }
  }
}
