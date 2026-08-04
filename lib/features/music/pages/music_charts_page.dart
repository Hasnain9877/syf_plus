import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../localization/localization_service.dart';
import '../models/music_album.dart';
import '../models/music_charts.dart';
import '../models/music_track.dart';
import '../repository/music_provider.dart';
import '../widgets/mini_music_player.dart';
import '../widgets/trend_movement_badge.dart';
import 'music_album_page.dart';
import 'music_chart_see_more_page.dart';

class MusicChartsPage extends StatefulWidget {
  final bool embedded;

  const MusicChartsPage({super.key, this.embedded = false});

  @override
  State<MusicChartsPage> createState() => _MusicChartsPageState();
}

class _MusicChartsPageState extends State<MusicChartsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<MusicProvider>().loadCharts(),
    );
  }

  Widget image(String url, double size, {bool circle = false}) {
    final fallback = Container(
      width: size,
      height: size,
      color: Colors.white10,
      child: const Icon(Icons.music_note, color: Colors.white54),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(circle ? size : 12),
      child: url.isEmpty
          ? fallback
          : Image.network(
              url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = _chartsContent(context);
    if (widget.embedded) return content;
    return Scaffold(
      backgroundColor: const Color(0xff090909),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: content),
            const MiniMusicPlayer(),
          ],
        ),
      ),
    );
  }

  Widget _chartsContent(BuildContext context) {
    final provider = context.watch<MusicProvider>();
    final charts = provider.activeCharts;
    final localCountry = AppLocalizationService.instance.countryName;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<bool>(
                  style: ButtonStyle(
                    foregroundColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? Colors.black
                          : Colors.white70,
                    ),
                    backgroundColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? const Color(0xffffb000)
                          : const Color(0xff171717),
                    ),
                  ),
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: Text(localCountry),
                      icon: const Icon(Icons.location_on_outlined),
                    ),
                    const ButtonSegment(
                      value: true,
                      label: Text('Worldwide'),
                      icon: Icon(Icons.public),
                    ),
                  ],
                  selected: {provider.chartsWorldwide},
                  onSelectionChanged: (values) =>
                      provider.setChartsWorldwide(values.first),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                color: const Color(0xff1c1c1e),
                iconColor: const Color(0xffffb000),
                initialValue: provider.chartPeriod,
                onSelected: provider.setChartPeriod,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'daily', child: Text('Daily')),
                  PopupMenuItem(value: 'weekly', child: Text('Weekly')),
                  PopupMenuItem(value: 'monthly', child: Text('Monthly')),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: provider.chartsLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xffffb000)),
                )
              : RefreshIndicator(
                  color: const Color(0xffffb000),
                  onRefresh: provider.loadCharts,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
                    children: [
                      Text(
                        '${charts.countryName} · ${provider.chartPeriod[0].toUpperCase()}${provider.chartPeriod.substring(1)}',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      _sectionHeader(context, 'Top Songs', 'songs'),
                      ...charts.songs.take(10).toList().asMap().entries.map(
                            (entry) => _songRow(
                              context,
                              entry.key + 1,
                              entry.value,
                              charts.songs,
                            ),
                          ),
                      _sectionHeader(context, 'Top Albums', 'albums'),
                      _horizontalAlbums(context, charts.albums.take(10).toList()),
                      _sectionHeader(context, 'Top Playlists', 'playlists'),
                      _horizontalPlaylists(charts.playlists.take(10).toList()),
                      _sectionHeader(context, 'Top Artists', 'artists'),
                      _horizontalArtists(charts.artists.take(10).toList()),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _sectionHeader(BuildContext context, String title, String type) {
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MusicChartSeeMorePage(type: type, title: title),
              ),
            ),
            child: const Text('See more'),
          ),
        ],
      ),
    );
  }

  Widget _songRow(
    BuildContext context,
    int position,
    MusicTrack track,
    List<MusicTrack> queue,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: SizedBox(
        width: 96,
        child: Row(
          children: [
            SizedBox(
              width: 36,
              child: TrendMovementBadge(position: track.position > 0 ? track.position : position, movement: track.movement, status: track.movementStatus, compact: true),
            ),
            /* position */ SizedBox(
              width: 0,
              child: Text(
                '',
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            image(track.artworkUrl, 54),
          ],
        ),
      ),
      title: Text(
        track.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        track.artistName,
        style: const TextStyle(color: Colors.white54),
      ),
      trailing: IconButton(
        icon: const Icon(
          Icons.play_circle_fill,
          color: Colors.pinkAccent,
          size: 34,
        ),
        onPressed: () => context.read<MusicProvider>().play(track, from: queue),
      ),
    );
  }

  Widget _horizontalAlbums(BuildContext context, List<MusicAlbum> albums) {
    if (albums.isEmpty) return _empty();
    return SizedBox(
      height: 205,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: albums.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, index) {
          final album = albums[index];
          return SizedBox(
            width: 148,
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => MusicAlbumPage(album: album)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      image(album.artworkUrl, 148),
                      Positioned(top: 7, left: 7, child: TrendMovementBadge(position: album.position > 0 ? album.position : index + 1, movement: album.movement, status: album.movementStatus, compact: true)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    album.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    album.artistName,
                    maxLines: 1,
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _horizontalPlaylists(List<MusicChartPlaylist> playlists) {
    if (playlists.isEmpty) return _empty();
    return SizedBox(
      height: 205,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: playlists.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, index) {
          final playlist = playlists[index];
          return SizedBox(
            width: 148,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    image(playlist.coverUrl, 148),
                    Positioned(top: 7, left: 7, child: TrendMovementBadge(position: playlist.position > 0 ? playlist.position : index + 1, movement: playlist.movement, status: playlist.movementStatus, compact: true)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  playlist.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${playlist.playlistPlays} plays',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _horizontalArtists(List<MusicChartArtist> artists) {
    if (artists.isEmpty) return _empty();
    return SizedBox(
      height: 182,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: artists.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (_, index) {
          final artist = artists[index];
          return SizedBox(
            width: 128,
            child: Column(
              children: [
                Stack(
                  children: [
                    image(artist.imageUrl, 120, circle: true),
                    Positioned(top: 4, left: 4, child: TrendMovementBadge(position: artist.position > 0 ? artist.position : index + 1, movement: artist.movement, status: artist.movementStatus, compact: true)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  artist.stageName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${artist.followers} followers',
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _rank(int value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '#$value',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _empty() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Text(
        'No chart activity yet.',
        style: TextStyle(color: Colors.white54),
      ),
    );
  }
}
