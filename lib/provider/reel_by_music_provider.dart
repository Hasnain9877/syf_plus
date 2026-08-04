import 'package:audioplayers/audioplayers.dart';
import '/model/shortmodel.dart' as short;
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';

class ReelByMusicProvider extends ChangeNotifier {
  short.ShortModel shortModel = short.ShortModel();
  List<short.Result>? notificationList = [];
  bool loadmore = false, loading = false;
  int? totalRows, totalPage, currentPage;
  bool? isMorePage;

  Future<void> getNotification(dynamic musicId, pageNo) async {
    loading = true;
    shortModel = await ApiService().musicByReelResponse(musicId, pageNo);
    if (shortModel.status == 200) {
      setPaginationData(
        shortModel.totalRows,
        shortModel.totalPage,
        shortModel.currentPage,
        shortModel.morePage,
      );

      if (shortModel.result != null && (shortModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (shortModel.result?.length ?? 0); i++) {
          notificationList?.add(shortModel.result?[i] ?? short.Result());
        }
        final Map<int, short.Result> postMap = {};
        notificationList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        notificationList = postMap.values.toList();

        setLoadMore(false);
      }
    }
    loading = false;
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

  void setLoadMore(bool loadmore) {
    this.loadmore = loadmore;
    notifyListeners();
  }
  /* ================= AUDIO PLAYER ================= */

  AudioPlayer player = AudioPlayer();

  Duration total = Duration.zero;
  Duration position = Duration.zero;
  bool isPlaying = false;
  Future<void> init(String url) async {
    await player.stop();

    total = Duration.zero;
    position = Duration.zero;
    isPlaying = false;
    notifyListeners();

    await player.setAudioContext(
      AudioContext(
        android: AudioContextAndroid(
          usageType: AndroidUsageType.media,
          contentType: AndroidContentType.music,
          audioFocus: AndroidAudioFocus.gain,
          stayAwake: false,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: {},
        ),
      ),
    );

    _attachListeners(); // ✅ IMPORTANT (only once)

    await player.setSourceUrl(url);

    // 🔥 Force metadata load (safe now)
    await player.resume();
    await Future.delayed(const Duration(milliseconds: 300));
    await player.pause();
  }

  bool _listenersAttached = false;

  void _attachListeners() {
    if (_listenersAttached) return;
    _listenersAttached = true;

    player.onDurationChanged.listen((d) {
      // ❗ Ignore fake duration (0.01 issue)
      if (d.inMilliseconds < 500) return;

      total = d;
      notifyListeners();
    });

    player.onPositionChanged.listen((p) {
      position = p;
      notifyListeners();
    });

    player.onPlayerStateChanged.listen((state) {
      isPlaying = state == PlayerState.playing;
      notifyListeners();
    });
  }

  Future<void> toggle() async {
    if (isPlaying) {
      await player.pause();
    } else {
      await player.resume();
    }
  }

  Future<void> seek(Duration d) async {
    // ❌ Do NOT seek if audio not ready
    if (total == Duration.zero) return;

    try {
      await player.seek(d);
    } catch (e) {
      debugPrint("Seek failed: $e");
    }
  }

  Future<void> stop() async {
    await player.stop();
    isPlaying = false;
    position = Duration.zero;
    notifyListeners();
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  void clearProvider() {
    shortModel = short.ShortModel();
    loading = false;
    notificationList = [];
    notificationList?.clear();
    loadmore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage;
    total = Duration.zero;
    position = Duration.zero;
    isPlaying = false;
  }
}
