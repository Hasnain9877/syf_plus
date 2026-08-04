import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import '/model/musicmodel.dart';
import '/utils/utils.dart';
import '/webservice/apiservice.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class MusicBottomsheetOpenProvider extends ChangeNotifier {
  // ─── Music list & pagination ──────────────────────────────
  MusicModel musicModel = MusicModel();
  List<Result>? musicList = []; // full cache
  List<Result>? filteredMusicList = []; // filtered for UI
  String _searchQuery = '';

  bool loading = false;
  bool loadMore = false;
  int? totalRows, totalPage, currentPage;
  bool? isMorePage;

  // ─── Audio & trimming ──────────────────────────────────────
  Duration? audioDuration;
  String? trimMusicPath;

  double clipLength = 30;
  double audioStartSec = 0;

  bool isAudioPlaying = false;

  List<double> waves = [];
  final AudioPlayer audioPlayer = AudioPlayer();
  final ScrollController waveScrollCtrl = ScrollController();
  double currentProgress = 0.0;
  StreamSubscription? positionSubscription;

  // ─── Selected music metadata ──────────────────────────────
  bool hasSelectedMusic = false;
  String? selectMusicId,
      selectMusicUrl,
      selectMusicTitle,
      selectMusicImage,
      selectMusicTotalUse;
  double? selectMusicDuration;

  // ─── Trimming state ────────────────────────────────────────
  double trimProgress = 0.0;
  bool isTrimming = false;

  // ─── Getters ──────────────────────────────────────────────
  String get searchQuery => _searchQuery;

  // ─── Public methods ────────────────────────────────────────

  /// Fetch music list from API (supports search & pagination)
  Future<void> getMusic(
    dynamic pageNo, {
    String searchQuery = '',
    bool refresh = false,
  }) async {
    // If search query changed and refresh is true, reset everything
    if (refresh && searchQuery != _searchQuery) {
      _searchQuery = searchQuery;
      musicList?.clear();
      filteredMusicList?.clear();
      currentPage = null;
      totalPage = null;
      isMorePage = false;
      loadMore = false;
    } else {
      _searchQuery = searchQuery;
    }

    if (loading) return;
    loading = true;
    notifyListeners();

    try {
      // 🔹 Pass search query to API if your backend supports it
      // For now we fetch all and filter client‑side.
      musicModel = await ApiService().musicResponse(pageNo);

      if (musicModel.status == 200) {
        setPaginationData(
          musicModel.totalRows,
          musicModel.totalPage,
          musicModel.currentPage,
          musicModel.morePage,
        );

        if (musicModel.result != null && musicModel.result!.isNotEmpty) {
          // Append to full list
          musicList ??= [];
          musicList!.addAll(musicModel.result!);

          // Remove duplicates (if any) by id
          final Map<int, Result> postMap = {};
          musicList!.forEach((item) {
            postMap[item.id ?? 0] = item;
          });
          musicList = postMap.values.toList();

          // Apply client‑side filter
          _applyFilter();
        }
        setLoadMore(false);
      }
    } catch (e) {
      printLog("Music fetch error: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Client‑side filtering based on search query
  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      filteredMusicList = List.from(musicList ?? []);
    } else {
      filteredMusicList = musicList
          ?.where(
            (music) =>
                music.title?.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ??
                false,
          )
          .toList();
    }
    notifyListeners();
  }

  /// Call this when search text changes (without refetching)
  void onSearchChanged(String query) {
    _searchQuery = query;
    _applyFilter();
  }

  void setLoadMore(bool loadMore) {
    this.loadMore = loadMore;
    notifyListeners();
  }

  void setPaginationData(
    int? totalRows,
    int? totalPage,
    int? currentPage,
    bool? morePage,
  ) {
    this.currentPage = currentPage;
    this.totalRows = totalRows;
    this.totalPage = totalPage;
    isMorePage = morePage;
    notifyListeners();
  }

  // ─── Audio playback ────────────────────────────────────────

  Future<void> initAudio(String audioUrl) async {
    try {
      await audioPlayer.stop();

      audioDuration = null;
      isAudioPlaying = false;
      currentProgress = 0;
      waves.clear();
      notifyListeners();

      audioPlayer.onDurationChanged.listen((duration) {
        if (audioDuration == null && duration.inMilliseconds > 0) {
          audioDuration = duration;
          _generateWaves(duration);
          notifyListeners();
        }
      });

      await audioPlayer.setSourceUrl(audioUrl);
      await audioPlayer.seek(Duration(seconds: audioStartSec.toInt()));
      await audioPlayer.resume();

      isAudioPlaying = true;
      listenPreviewProgress();
      notifyListeners();
    } catch (e) {
      printLog("Audio init failed => $e");
    }
  }

  void _generateWaves(Duration duration) {
    waves.clear();
    const barsPerSecond = 10;
    final totalBars = duration.inSeconds * barsPerSecond;
    for (int i = 0; i < totalBars; i++) {
      waves.add(10 + (i % 7) * 6);
    }
  }

  bool get isScrollReady =>
      waveScrollCtrl.hasClients && waveScrollCtrl.position.hasContentDimensions;

  void onWaveScroll(double offset) {
    if (!isScrollReady || audioDuration == null) return;

    final maxScroll = waveScrollCtrl.position.maxScrollExtent;
    if (maxScroll <= 0) return;

    final percent = offset / maxScroll;
    audioStartSec = percent * (audioDuration!.inSeconds - clipLength);
    audioPlayer.seek(Duration(seconds: audioStartSec.toInt()));
    listenPreviewProgress();

    if (!isAudioPlaying) {
      audioPlayer.resume();
      isAudioPlaying = true;
    }
    notifyListeners();
  }

  void listenPreviewProgress() {
    positionSubscription?.cancel();
    positionSubscription = audioPlayer.onPositionChanged.listen((pos) {
      final relativeMs = pos.inMilliseconds - (audioStartSec * 1000).toInt();
      if (relativeMs < 0) return;

      if (relativeMs >= clipLength * 1000) {
        audioPlayer.pause();
        isAudioPlaying = false;
        currentProgress = 1.0;
        notifyListeners();
        return;
      }

      currentProgress = (relativeMs / (clipLength * 1000)).clamp(0.0, 1.0);
      notifyListeners();
    });
  }

  Future<void> toggleAudio() async {
    if (isAudioPlaying) {
      await audioPlayer.pause();
      isAudioPlaying = false;
    } else {
      await audioPlayer.resume();
      isAudioPlaying = true;
    }
    notifyListeners();
  }

  // ─── Trim audio ────────────────────────────────────────────

  Future<String?> trimSelectedAudio() async {
    if (audioDuration == null || selectMusicUrl == null) return null;

    final dir = await getTemporaryDirectory();
    final outputPath =
        "${dir.path}/trim_${DateTime.now().millisecondsSinceEpoch}.aac";

    final completer = Completer<String?>();

    trimProgress = 0.0;
    isTrimming = true;
    hasSelectedMusic = false;
    notifyListeners();

    final cmd =
        '-ss ${audioStartSec.toInt()} '
        '-i "$selectMusicUrl" '
        '-t ${clipLength.toInt()} '
        '-c:a aac -b:a 128k '
        '"$outputPath"';

    FFmpegKit.executeAsync(
      cmd,
      (session) async {
        final rc = await session.getReturnCode();
        isTrimming = false;

        if (ReturnCode.isSuccess(rc)) {
          trimProgress = 1.0;
          trimMusicPath = outputPath;
          hasSelectedMusic = true;
          printLog("Trimmed Music Path => $trimMusicPath");
          notifyListeners();
          completer.complete(outputPath);
        } else {
          trimProgress = 0.0;
          hasSelectedMusic = false;
          printLog("Audio trim failed => $rc");
          notifyListeners();
          completer.complete(null);
        }
      },
      null,
      (statistics) {
        final timeMs = statistics.getTime();
        final totalMs = clipLength * 1000;
        if (totalMs > 0) {
          trimProgress = (timeMs / totalMs).clamp(0.0, 1.0);
          notifyListeners();
        }
      },
    );

    return completer.future;
  }

  void setTrimDuration(int durationInSeconds) {
    clipLength = durationInSeconds.toDouble();
    audioStartSec = 0;
    if (audioDuration != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (waveScrollCtrl.hasClients) {
          waveScrollCtrl.jumpTo(0);
        }
      });
    }
    notifyListeners();
  }

  // ─── Selected music metadata ──────────────────────────────

  void setId(
    String id,
    String url,
    String duration,
    String title,
    String image,
    String use,
  ) {
    selectMusicId = id;
    selectMusicUrl = url;
    selectMusicDuration = double.tryParse(duration) ?? 0.0;
    selectMusicTitle = title;
    selectMusicImage = image;
    selectMusicTotalUse = use;
    notifyListeners();
  }

  void clearSelectedMusic() {
    clearMusic();
    clearProvider();
    trimMusicPath = null;

    selectMusicId = null;
    selectMusicUrl = null;
    selectMusicTitle = null;
    selectMusicImage = null;
    selectMusicTotalUse = null;
    selectMusicDuration = null;
    hasSelectedMusic = false;
    notifyListeners();
  }

  // ─── Reset providers ──────────────────────────────────────

  void clearProvider() {
    musicModel = MusicModel();
    musicList?.clear();
    filteredMusicList?.clear();
    loading = false;
    loadMore = false;
    totalRows = null;
    totalPage = null;
    currentPage = null;
    isMorePage = false;
    _searchQuery = '';
    notifyListeners();
  }

  void clearMusic() {
    positionSubscription?.cancel();
    positionSubscription = null;
    audioPlayer.pause();

    audioDuration = null;
    isAudioPlaying = false;
    currentProgress = 0.0;
    audioStartSec = 0;
    waves.clear();
    isTrimming = false;
    trimProgress = 0.0;

    notifyListeners();
  }

  @override
  void dispose() {
    positionSubscription?.cancel();
    audioPlayer.dispose();
    waveScrollCtrl.dispose();
    super.dispose();
  }
}
