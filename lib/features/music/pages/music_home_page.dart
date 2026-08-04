import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/music_album.dart';
import '../models/music_banner.dart';
import '../models/music_charts.dart';
import '../models/music_track.dart';
import '../repository/music_provider.dart';
import '../widgets/mini_music_player.dart';
import '../widgets/trend_movement_badge.dart';
import 'music_chart_see_more_page.dart';
import 'music_album_page.dart';
import 'music_charts_page.dart';
import 'music_search_page.dart';
import 'music_playlist_page.dart';

class MusicHomePage extends StatefulWidget {
  const MusicHomePage({super.key});

  @override
  State<MusicHomePage> createState() => _MusicHomePageState();
}

class _MusicHomePageState extends State<MusicHomePage> {
  static const _gold = Color(0xffffb000);
  int _tabIndex = 0;
  final PageController _bannerController = PageController();
  Timer? _bannerTimer;
  int _bannerIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<MusicProvider>().loadHome();
      if (mounted) _startBannerTimer();
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  void _startBannerTimer() {
    _bannerTimer?.cancel();
    final count = context.read<MusicProvider>().banners.length;
    if (count < 2) return;
    _bannerTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_bannerController.hasClients) return;
      final next = (_bannerIndex + 1) % count;
      _bannerController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _header(context),
            _topTabs(),
            const SizedBox(height: 6),
            Expanded(
              child: IndexedStack(
                index: _tabIndex,
                children: [
                  _discoverBody(),
                  const MusicChartsPage(embedded: true),
                  const MusicSearchPage(embedded: true),
                ],
              ),
            ),
            const MiniMusicPlayer(),
          ],
        ),
      ),
    );
  }

  Widget _topTabs() {
    const labels = ['Discover', 'Charts', 'Search'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
      child: Container(
        height: 42,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xff171717),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: List.generate(labels.length, (index) {
            final selected = _tabIndex == index;
            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() => _tabIndex = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xff242424) : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border(
                      bottom: BorderSide(
                        color: selected ? _gold : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Text(
                    labels[index],
                    style: TextStyle(
                      color: selected ? _gold : Colors.white70,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _discoverBody() {
    return Consumer<MusicProvider>(
      builder: (context, music, _) {
        if (music.loading) {
          return const Center(child: CircularProgressIndicator(color: _gold));
        }
        if (music.error != null &&
            music.trending.isEmpty &&
            music.newReleases.isEmpty &&
            music.countryCharts.songs.isEmpty) {
          return Center(
            child: FilledButton(
              onPressed: music.loadHome,
              child: const Text('Retry'),
            ),
          );
        }

        final trending = music.trending.isNotEmpty
            ? music.trending
            : music.countryCharts.songs;
        final albums = music.albums.isNotEmpty
            ? music.albums
            : music.countryCharts.albums;

        return RefreshIndicator(
          color: _gold,
          onRefresh: music.loadHome,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 30),
            children: [
              if (music.banners.isNotEmpty) _bannerCarousel(music.banners),
              _trendingHeader('TRENDING SONGS', 'songs'),
              _trendingSongRail(context, music.countryCharts.songs.isNotEmpty ? music.countryCharts.songs.take(10).toList() : trending.take(10).toList()),
              _trendingHeader('TRENDING ALBUMS', 'albums'),
              _trendingAlbumRail(context, music.countryCharts.albums.isNotEmpty ? music.countryCharts.albums.take(10).toList() : albums.take(10).toList()),
              _trendingHeader('TRENDING PLAYLISTS', 'playlists'),
              _trendingPlaylistRail(music.countryCharts.playlists.take(10).toList()),
              _trendingHeader('TRENDING ARTISTS', 'artists'),
              _trendingArtistRail(music.countryCharts.artists.take(10).toList()),
              if (music.recommended.isNotEmpty) ...[
                _sectionTitle('MIXES FOR YOU'),
                _mixGrid(context, music.recommended.take(4).toList()),
              ],
              _sectionTitle('RECENTLY ADDED'),
              ...music.newReleases.take(6).map(
                    (track) => _trackTile(
                      context,
                      track,
                      music.newReleases,
                      showMenu: true,
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 6),
      child: Row(
        children: [
          const Icon(Icons.graphic_eq_rounded, color: _gold, size: 28),
          const SizedBox(width: 7),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SYF',
                style: TextStyle(
                  color: _gold,
                  fontSize: 19,
                  height: .9,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'MUSIC',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  letterSpacing: 2.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded, color: _gold),
          ),
        ],
      ),
    );
  }

  Widget _bannerCarousel(List<MusicBanner> banners) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: PageView.builder(
              controller: _bannerController,
              itemCount: banners.length,
              onPageChanged: (index) => setState(() => _bannerIndex = index),
              itemBuilder: (context, index) {
                final banner = banners[index];
                return Padding(
                  padding: EdgeInsets.only(right: index == banners.length - 1 ? 0 : 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => _openBanner(banner),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            banner.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: const Color(0xff222222),
                              child: const Icon(Icons.image_not_supported_outlined, color: Colors.white54),
                            ),
                          ),
                          if (banner.title.isNotEmpty || banner.subtitle.isNotEmpty)
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, Colors.black87],
                                ),
                              ),
                            ),
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (banner.title.isNotEmpty)
                                  Text(banner.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                                if (banner.subtitle.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(banner.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white70, fontSize: 13)),
                                ],
                                if (banner.buttonText.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(color: _gold, borderRadius: BorderRadius.circular(20)),
                                    child: Text(banner.buttonText,
                                      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (banners.length > 1) ...[
            const SizedBox(height: 9),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(banners.length, (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: index == _bannerIndex ? 18 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: index == _bannerIndex ? _gold : Colors.white30,
                  borderRadius: BorderRadius.circular(10),
                ),
              )),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openBanner(MusicBanner banner) async {
    final value = banner.destinationUrl.trim();
    if (value.isEmpty) return;
    final uri = Uri.tryParse(value);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _trendingHeader(String title, String type) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Row(children: [
        Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900))),
        TextButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MusicChartSeeMorePage(type: type, title: title))),
          child: const Text('See more', style: TextStyle(color: _gold)),
        ),
      ]),
    );
  }

  Widget _trendingSongRail(BuildContext context, List<MusicTrack> songs) {
    if (songs.isEmpty) return const SizedBox(height: 80, child: Center(child: Text('No trending songs yet', style: TextStyle(color: Colors.white54))));
    return SizedBox(height: 188, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: songs.length, separatorBuilder: (_, __) => const SizedBox(width: 12), itemBuilder: (_, index) {
      final song = songs[index];
      return SizedBox(width: 138, child: InkWell(onTap: () => context.read<MusicProvider>().play(song, from: songs), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(children: [_art(song.artworkUrl, 138), Positioned(top: 6, left: 6, child: TrendMovementBadge(position: song.position > 0 ? song.position : index + 1, movement: song.movement, status: song.movementStatus, compact: true))]),
        const SizedBox(height: 7), Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        Text(song.artistName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ])));
    }));
  }

  Widget _trendingAlbumRail(BuildContext context, List<MusicAlbum> albums) {
    if (albums.isEmpty) return const SizedBox(height: 80, child: Center(child: Text('No trending albums yet', style: TextStyle(color: Colors.white54))));
    return SizedBox(height: 188, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: albums.length, separatorBuilder: (_, __) => const SizedBox(width: 12), itemBuilder: (_, index) {
      final album = albums[index];
      return SizedBox(width: 138, child: InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MusicAlbumPage(album: album))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(children: [_art(album.artworkUrl, 138), Positioned(top: 6, left: 6, child: TrendMovementBadge(position: album.position > 0 ? album.position : index + 1, movement: album.movement, status: album.movementStatus, compact: true))]),
        const SizedBox(height: 7), Text(album.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        Text(album.artistName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ])));
    }));
  }

  Widget _trendingPlaylistRail(List<MusicChartPlaylist> playlists) {
    if (playlists.isEmpty) return const SizedBox(height: 80, child: Center(child: Text('No trending playlists yet', style: TextStyle(color: Colors.white54))));
    return SizedBox(height: 188, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: playlists.length, separatorBuilder: (_, __) => const SizedBox(width: 12), itemBuilder: (_, index) {
      final item = playlists[index];
      return SizedBox(width: 138, child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MusicPlaylistPage(playlist: item))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [_art(item.coverUrl, 138), Positioned(top: 6, left: 6, child: TrendMovementBadge(position: item.position > 0 ? item.position : index + 1, movement: item.movement, status: item.movementStatus, compact: true))]),
          const SizedBox(height: 7), Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          Text('${item.playlistPlays} plays', style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ]),
      ));
    }));
  }

  Widget _trendingArtistRail(List<MusicChartArtist> artists) {
    if (artists.isEmpty) return const SizedBox(height: 80, child: Center(child: Text('No trending artists yet', style: TextStyle(color: Colors.white54))));
    return SizedBox(height: 164, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: artists.length, separatorBuilder: (_, __) => const SizedBox(width: 14), itemBuilder: (_, index) {
      final item = artists[index];
      return SizedBox(width: 118, child: Column(children: [
        Stack(children: [ClipOval(child: _art(item.imageUrl, 112)), Positioned(top: 4, left: 4, child: TrendMovementBadge(position: item.position > 0 ? item.position : index + 1, movement: item.movement, status: item.movementStatus, compact: true))]),
        const SizedBox(height: 7), Text(item.stageName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        Text('${item.followers} followers', style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ]));
    }));
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.white54),
        ],
      ),
    );
  }

  Widget _trackTile(
    BuildContext context,
    MusicTrack track,
    List<MusicTrack> queue, {
    bool showMenu = false,
  }) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: _art(track.artworkUrl, 48),
      title: Text(
        track.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        track.artistName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white54),
      ),
      trailing: showMenu
          ? const Icon(Icons.more_vert, color: Colors.white70)
          : const Icon(Icons.play_circle_fill, color: _gold),
      onTap: () => context.read<MusicProvider>().play(track, from: queue),
    );
  }

  Widget _albumRail(BuildContext context, List<MusicAlbum> albums) {
    if (albums.isEmpty) {
      return const SizedBox(
        height: 90,
        child: Center(
          child: Text('No albums yet', style: TextStyle(color: Colors.white54)),
        ),
      );
    }
    return SizedBox(
      height: 175,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: albums.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final album = albums[index];
          return SizedBox(
            width: 126,
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => MusicAlbumPage(album: album)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _art(album.artworkUrl, 126),
                  const SizedBox(height: 6),
                  Text(
                    album.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    album.artistName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

  Widget _mixGrid(BuildContext context, List<MusicTrack> tracks) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tracks.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.2,
      ),
      itemBuilder: (context, index) {
        final track = tracks[index];
        return InkWell(
          onTap: () => context.read<MusicProvider>().play(track, from: tracks),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _art(track.artworkUrl, 180),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black87],
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Text(
                  '${track.artistName} Mix',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _art(String url, double size) {
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xff222222),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.music_note, color: Colors.white54),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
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
}
