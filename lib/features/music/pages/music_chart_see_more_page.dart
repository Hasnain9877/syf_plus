import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/music_album.dart';
import '../models/music_charts.dart';
import '../models/music_track.dart';
import '../repository/music_provider.dart';
import 'music_album_page.dart';

class MusicChartSeeMorePage extends StatefulWidget {
  final String type;
  final String title;

  const MusicChartSeeMorePage({
    super.key,
    required this.type,
    required this.title,
  });

  @override
  State<MusicChartSeeMorePage> createState() => _MusicChartSeeMorePageState();
}

class _MusicChartSeeMorePageState extends State<MusicChartSeeMorePage> {
  late Future<List<dynamic>> future;

  @override
  void initState() {
    super.initState();
    future = context.read<MusicProvider>().loadChartSection(widget.type);
  }

  Widget artwork(String url, {double size = 56, bool circle = false}) {
    final fallback = Container(
      width: size,
      height: size,
      color: Colors.white10,
      child: const Icon(Icons.music_note, color: Colors.white54),
    );

    final image = url.isEmpty
        ? fallback
        : Image.network(
            url,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback,
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(circle ? size : 10),
      child: image,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MusicProvider>();
    final region = provider.chartsWorldwide
        ? 'Worldwide'
        : provider.countryCharts.countryName;

    return Scaffold(
      backgroundColor: const Color(0xff090909),
      appBar: AppBar(
        backgroundColor: const Color(0xff090909),
        foregroundColor: Colors.white,
        title: Text('$region ${widget.title}'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Unable to load ${widget.title}.',
                style: const TextStyle(color: Colors.white70),
              ),
            );
          }

          final raw = snapshot.data ?? const [];
          if (raw.isEmpty) {
            return const Center(
              child: Text(
                'No chart activity yet.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 100),
            itemCount: raw.length,
            separatorBuilder: (_, __) => const Divider(color: Colors.white10),
            itemBuilder: (context, index) {
              final json = Map<String, dynamic>.from(raw[index] as Map);
              final position =
                  int.tryParse('${json['position'] ?? index + 1}') ?? index + 1;

              if (widget.type == 'songs') {
                final item = MusicTrack.fromJson(json);
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: SizedBox(
                    width: 88,
                    child: Row(
                      children: [
                        SizedBox(
                          width: 26,
                          child: Text(
                            '$position',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        artwork(item.artworkUrl),
                      ],
                    ),
                  ),
                  title: Text(
                    item.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${item.artistName} · ${item.streamCount} streams',
                    style: const TextStyle(color: Colors.white54),
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.play_circle_fill,
                      color: Colors.pinkAccent,
                      size: 36,
                    ),
                    onPressed: () {
                      final list = raw
                          .whereType<Map>()
                          .map(
                            (e) => MusicTrack.fromJson(
                              Map<String, dynamic>.from(e),
                            ),
                          )
                          .toList();
                      provider.play(item, from: list);
                    },
                  ),
                );
              }

              if (widget.type == 'albums') {
                final item = MusicAlbum.fromJson(json);
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: SizedBox(
                    width: 88,
                    child: Row(
                      children: [
                        SizedBox(
                          width: 26,
                          child: Text(
                            '$position',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                        artwork(item.artworkUrl),
                      ],
                    ),
                  ),
                  title: Text(
                    item.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${item.artistName} · ${item.streams} streams',
                    style: const TextStyle(color: Colors.white54),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MusicAlbumPage(album: item),
                    ),
                  ),
                );
              }

              if (widget.type == 'playlists') {
                final item = MusicChartPlaylist.fromJson(json);
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: SizedBox(
                    width: 88,
                    child: Row(
                      children: [
                        SizedBox(
                          width: 26,
                          child: Text(
                            '$position',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                        artwork(item.coverUrl),
                      ],
                    ),
                  ),
                  title: Text(
                    item.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${item.playlistPlays} plays · ${item.followers} followers',
                    style: const TextStyle(color: Colors.white54),
                  ),
                );
              }

              final item = MusicChartArtist.fromJson(json);
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: SizedBox(
                  width: 88,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 26,
                        child: Text(
                          '$position',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ),
                      artwork(item.imageUrl, circle: true),
                    ],
                  ),
                ),
                title: Text(
                  item.stageName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${item.streams} streams · ${item.followers} followers',
                  style: const TextStyle(color: Colors.white54),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
