import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../models/music_album.dart';
import '../models/music_banner.dart';
import '../models/music_charts.dart';
import '../models/music_genre.dart';
import '../models/music_track.dart';
import '../services/music_api_service.dart';

enum RepeatMode { off, all, one }

class MusicProvider extends ChangeNotifier {
  MusicProvider({MusicApiService? api}) : _api = api ?? MusicApiService() {
    player.onPositionChanged.listen((value) {
      position = value;
      notifyListeners();
    });
    player.onDurationChanged.listen((value) {
      duration = value;
      notifyListeners();
    });
    player.onPlayerComplete.listen((_) => _onComplete());
  }

  final MusicApiService _api;
  final AudioPlayer player = AudioPlayer();

  List<MusicBanner> banners = [];
  List<MusicTrack> trending = [];
  List<MusicTrack> newReleases = [];
  List<MusicTrack> featured = [];
  List<MusicTrack> recentlyPlayed = [];
  List<MusicTrack> recommended = [];
  List<MusicTrack> queue = [];
  List<MusicTrack> likedTracks = [];
  List<MusicAlbum> albums = [];
  List<MusicGenre> genres = [];
  List<Map<String, dynamic>> playlists = [];

  MusicChartsBundle countryCharts = MusicChartsBundle.empty();
  MusicChartsBundle worldwideCharts = MusicChartsBundle.empty();
  bool chartsWorldwide = false;
  String chartPeriod = 'weekly';
  int? chartGenreId;

  MusicTrack? currentTrack;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  bool loading = false;
  bool libraryLoading = false;
  bool chartsLoading = false;
  bool playing = false;
  bool shuffle = false;
  RepeatMode repeatMode = RepeatMode.off;
  String? error;
  String? chartsError;

  MusicChartsBundle get activeCharts =>
      chartsWorldwide ? worldwideCharts : countryCharts;

  Future<void> loadHome() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final results = await Future.wait<dynamic>([
        _safeHome(),
        loadCharts(notify: false),
      ]);

      final data = results.first;
      if (data is Map<String, dynamic>) {
        trending = MusicApiService.tracks(data['trending']);
        newReleases = MusicApiService.tracks(data['new_releases']);
        featured = MusicApiService.tracks(data['featured']);
        recentlyPlayed = MusicApiService.tracks(data['recently_played']);
        recommended = MusicApiService.tracks(data['recommended']);
        albums = MusicApiService.albums(data['albums']);
        genres = MusicApiService.genres(data['genres']);
        final rawBanners = data['banners'];
        banners = rawBanners is List
            ? rawBanners
                .whereType<Map>()
                .map((item) => MusicBanner.fromJson(Map<String, dynamic>.from(item)))
                .where((item) => item.imageUrl.isNotEmpty)
                .toList()
            : [];
      }

      final chartSongs = activeCharts.songs;
      if (trending.isEmpty) trending = chartSongs;
      if (featured.isEmpty) featured = chartSongs.take(10).toList();
      if (albums.isEmpty) albums = activeCharts.albums;

      queue = [
        ...trending,
        ...chartSongs.where(
          (track) => !trending.any((item) => item.id == track.id),
        ),
        ...newReleases.where(
          (track) => !chartSongs.any((item) => item.id == track.id),
        ),
      ];
    } catch (_) {
      error = 'Music is temporarily unavailable.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> _safeHome() async {
    try {
      return await _api.home();
    } catch (_) {
      return null;
    }
  }

  Future<void> loadCharts({bool notify = true}) async {
    chartsLoading = true;
    chartsError = null;
    if (notify) notifyListeners();

    try {
      final results = await Future.wait([
        _api.charts(
          worldwide: false,
          period: chartPeriod,
          genreId: chartGenreId,
        ),
        _api.charts(
          worldwide: true,
          period: chartPeriod,
          genreId: chartGenreId,
        ),
      ]);
      countryCharts = results[0];
      worldwideCharts = results[1];
    } catch (_) {
      chartsError = 'Music Charts could not be loaded.';
    } finally {
      chartsLoading = false;
      if (notify) notifyListeners();
    }
  }

  Future<void> setChartsWorldwide(bool value) async {
    if (chartsWorldwide == value) return;
    chartsWorldwide = value;
    notifyListeners();
  }

  Future<void> setChartPeriod(String period) async {
    if (chartPeriod == period) return;
    chartPeriod = period;
    await loadCharts();
  }

  Future<void> setChartGenre(int? genreId) async {
    if (chartGenreId == genreId) return;
    chartGenreId = genreId;
    await loadCharts();
  }

  Future<List<dynamic>> loadChartSection(String type) {
    return _api.chartSection(
      type: type,
      worldwide: chartsWorldwide,
      period: chartPeriod,
      genreId: chartGenreId,
      limit: 100,
    );
  }

  Future<void> play(MusicTrack track, {List<MusicTrack>? from}) async {
    if (track.audioUrl.isEmpty) return;
    if (from != null) queue = [...from];

    if (currentTrack?.id == track.id && playing) {
      await pause();
      return;
    }

    currentTrack = track;
    await player.play(UrlSource(track.audioUrl));
    playing = true;
    notifyListeners();

    try {
      await _api.recordPlayback(trackId: track.id);
    } catch (_) {}
  }

  Future<void> pause() async {
    await player.pause();
    playing = false;
    notifyListeners();
  }

  Future<void> resume() async {
    await player.resume();
    playing = true;
    notifyListeners();
  }

  Future<void> seek(Duration value) => player.seek(value);

  Future<void> next() async {
    if (currentTrack != null) {
      try {
        await _api.recordPlayback(
          trackId: currentTrack!.id,
          positionSeconds: position.inSeconds,
          durationSeconds: duration.inSeconds,
          skipped: position.inSeconds < 30,
        );
      } catch (_) {}
    }
    if (queue.isEmpty || currentTrack == null) return;
    var index = queue.indexWhere((item) => item.id == currentTrack!.id);

    if (shuffle) {
      index = DateTime.now().millisecondsSinceEpoch % queue.length;
    } else {
      index = (index + 1) % queue.length;
    }
    await play(queue[index]);
  }

  Future<void> previous() async {
    if (position.inSeconds > 4) {
      await seek(Duration.zero);
      return;
    }
    if (queue.isEmpty || currentTrack == null) return;

    var index = queue.indexWhere((item) => item.id == currentTrack!.id);
    index = (index - 1 + queue.length) % queue.length;
    await play(queue[index]);
  }

  void toggleShuffle() {
    shuffle = !shuffle;
    notifyListeners();
  }

  void cycleRepeat() {
    repeatMode =
        RepeatMode.values[(repeatMode.index + 1) % RepeatMode.values.length];
    notifyListeners();
  }

  Future<void> _onComplete() async {
    if (currentTrack != null) {
      try {
        await _api.recordPlayback(
          trackId: currentTrack!.id,
          positionSeconds: duration.inSeconds,
          durationSeconds: duration.inSeconds,
          completed: true,
        );
      } catch (_) {}
    }
    if (repeatMode == RepeatMode.one && currentTrack != null) {
      await play(currentTrack!);
    } else if (repeatMode == RepeatMode.all ||
        queue.indexWhere((item) => item.id == currentTrack?.id) <
            queue.length - 1) {
      await next();
    } else {
      playing = false;
      notifyListeners();
    }
  }

  Future<void> toggleLike(MusicTrack track) async {
    final value = await _api.toggleLike(track.id, track.isLiked);
    final replacement = track.copyWith(isLiked: value);

    void replace(List<MusicTrack> list) {
      final index = list.indexWhere((item) => item.id == track.id);
      if (index >= 0) list[index] = replacement;
    }

    replace(trending);
    replace(newReleases);
    replace(featured);
    replace(recentlyPlayed);
    replace(recommended);
    replace(likedTracks);

    if (currentTrack?.id == track.id) currentTrack = replacement;
    notifyListeners();
  }

  Future<void> loadLibrary() async {
    libraryLoading = true;
    notifyListeners();
    try {
      final data = await _api.library();
      likedTracks = MusicApiService.tracks(data['liked_tracks']);
      recentlyPlayed = MusicApiService.tracks(data['recently_played']);
      final raw = data['playlists'];
      playlists = raw is List
          ? raw
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList()
          : [];
    } finally {
      libraryLoading = false;
      notifyListeners();
    }
  }

  Future<void> createPlaylist(String name) async {
    await _api.createPlaylist(name);
    await loadLibrary();
  }

  void reorderQueue(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final item = queue.removeAt(oldIndex);
    queue.insert(newIndex, item);
    notifyListeners();
  }

  void removeFromQueue(int trackId) {
    queue.removeWhere((track) => track.id == trackId);
    notifyListeners();
  }

  void clearQueue() {
    final active = currentTrack;
    queue = active == null ? [] : [active];
    notifyListeners();
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }
}
