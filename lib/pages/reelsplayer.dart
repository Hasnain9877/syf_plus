import 'dart:async';
import 'dart:io';

import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/typcn.dart';
import 'package:iconify_flutter/icons/uil.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../services/video_playback_preferences.dart';
import '../core/performance/media_policy.dart';
import '../utils/utils.dart';
import '../widget/myfileimage.dart';
import '/provider/playerprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/widget/mynetworkimg.dart';

class ReelsPlayer extends StatefulWidget {
  final int index;
  final String? videoUrl, hlsUrl, thumbnailImg, contentId, contenttype, type;
  final Map<String, String>? qualityUrls;
  final int? totalViewReels;
  final Widget? contentWidget;
  final bool isFakeVideo, isDownload;

  const ReelsPlayer({
    super.key,
    required this.index,
    this.isFakeVideo = false,
    this.isDownload = false,
    this.type,
    this.contentWidget,
    this.totalViewReels = 0,
    this.contenttype,
    this.contentId,
    this.videoUrl,
    this.hlsUrl,
    this.qualityUrls,
    this.thumbnailImg,
  });

  @override
  State<ReelsPlayer> createState() => _ReelsPlayerState();
}

class _ReelsPlayerState extends State<ReelsPlayer>
    with WidgetsBindingObserver {
  CachedVideoPlayerPlus? videoPlayerPlus;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _bufferWatchdog;
  Timer? _retryTimer;

  bool isVisible = false;
  bool showPlayPauseIcon = false;
  bool isPlaying = false;
  bool isMuted = false;
  bool _initializing = false;
  bool _hasError = false;
  bool _isBuffering = false;
  bool _disposed = false;

  int _candidateIndex = 0;
  int _retryAttempt = 0;
  int _maxRetries = 3;
  List<String> _candidates = const [];
  Duration _lastProgress = Duration.zero;
  DateTime _lastProgressAt = DateTime.now();

  late PlayerProvider playerProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    _loadRetrySettings();
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      _handleConnectivityChanged,
    );
  }

  Future<void> _loadRetrySettings() async {
    _maxRetries = await VideoPlaybackPreferences.retryCount();
  }

  Future<void> _handleConnectivityChanged(
    List<ConnectivityResult> results,
  ) async {
    final online = results.any((result) => result != ConnectivityResult.none);
    if (online && isVisible && (_hasError || videoPlayerPlus == null)) {
      _retryAttempt = 0;
      _candidateIndex = 0;
      await _disposeController();
      await initController(forceReloadCandidates: true);
    }
  }

  void _addViewApi() async {
    final isValidUser = (Constant.userID ?? '').isNotEmpty;
    if (!widget.isFakeVideo && !widget.isDownload && isValidUser) {
      if (!playerProvider.isAlreadyViewed(
        widget.contenttype ?? '',
        widget.contentId ?? '',
      )) {
        await playerProvider.addVideoView(
          widget.contenttype,
          widget.contentId,
          0,
        );
        playerProvider.markViewed(
          widget.contenttype ?? '',
          widget.contentId ?? '',
          widget.totalViewReels ?? 0,
        );
      }
    }
  }

  Future<void> initController({bool forceReloadCandidates = false}) async {
    if (_disposed || _initializing || videoPlayerPlus != null) return;
    _initializing = true;
    if (mounted) setState(() => _hasError = false);

    try {
      if (widget.isDownload) {
        _candidates = [widget.videoUrl ?? ''];
      } else if (_candidates.isEmpty || forceReloadCandidates) {
        _candidates = await VideoPlaybackPreferences.candidateUrls(
          fallbackUrl: widget.videoUrl ?? '',
          hlsUrl: widget.hlsUrl,
          qualities: widget.qualityUrls,
        );
      }

      if (_candidates.isEmpty) {
        _setError();
        return;
      }

      if (_candidateIndex >= _candidates.length) _candidateIndex = 0;
      final selectedUrl = _candidates[_candidateIndex];
      if (selectedUrl.isEmpty) {
        await _tryNextSource();
        return;
      }

      final controller = widget.isDownload
          ? CachedVideoPlayerPlus.file(
              File(selectedUrl),
              videoPlayerOptions: VideoPlayerOptions(
                mixWithOthers: false,
                allowBackgroundPlayback: false,
              ),
            )
          : CachedVideoPlayerPlus.networkUrl(
              Uri.parse(selectedUrl),
              videoPlayerOptions: VideoPlayerOptions(
                mixWithOthers: false,
                allowBackgroundPlayback: false,
              ),
              invalidateCacheIfOlderThan: SyfMediaPolicy.instance.mediaCacheMaxAge,
            );

      try {
        await controller.initialize().timeout(SyfMediaPolicy.instance.videoInitializeTimeout);
      } catch (error) {
        await controller.dispose();
        printLog('Video initialization failed: $error');
        await _tryNextSource();
        return;
      }

      if (_disposed || !mounted) {
        await controller.dispose();
        return;
      }

      await controller.controller.setLooping(true);
      await controller.controller.setVolume(isMuted ? 0 : 1);
      controller.controller.addListener(_videoListener);

      setState(() {
        videoPlayerPlus = controller;
        _hasError = false;
        _isBuffering = false;
      });

      _retryAttempt = 0;
      _lastProgress = controller.controller.value.position;
      _lastProgressAt = DateTime.now();
      _startBufferWatchdog();

      if (isVisible) {
        await controller.controller.play();
        if (mounted) setState(() => isPlaying = true);
      }
    } finally {
      _initializing = false;
    }
  }

  Future<void> _tryNextSource() async {
    if (_disposed) return;
    if (_candidateIndex + 1 < _candidates.length) {
      _candidateIndex++;
      _initializing = false;
      await initController();
      return;
    }
    _scheduleRetry();
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    if (_retryAttempt >= _maxRetries) {
      _setError();
      return;
    }

    final delaySeconds = 1 << _retryAttempt.clamp(0, 3).toInt();
    _retryAttempt++;
    _retryTimer = Timer(Duration(seconds: delaySeconds), () async {
      if (_disposed || !isVisible) return;
      _candidateIndex = 0;
      await _disposeController();
      await initController(forceReloadCandidates: true);
    });
  }

  void _setError() {
    if (!mounted || _disposed) return;
    setState(() {
      _hasError = true;
      _isBuffering = false;
      isPlaying = false;
    });
  }

  void _videoListener() {
    if (!mounted || videoPlayerPlus == null) return;
    final value = videoPlayerPlus!.controller.value;
    if (!value.isInitialized) return;

    if (value.hasError) {
      printLog('Video playback error: ${value.errorDescription}');
      _recoverFromBufferFailure();
      return;
    }

    final position = value.position;
    if (position > _lastProgress) {
      _lastProgress = position;
      _lastProgressAt = DateTime.now();
    }

    if (_isBuffering != value.isBuffering) {
      setState(() => _isBuffering = value.isBuffering);
    }
  }

  void _startBufferWatchdog() {
    _bufferWatchdog?.cancel();
    _bufferWatchdog = Timer.periodic(const Duration(seconds: 4), (_) {
      final controller = videoPlayerPlus?.controller;
      if (controller == null || !isVisible || !controller.value.isPlaying) {
        return;
      }
      final stalledFor = DateTime.now().difference(_lastProgressAt);
      if (controller.value.isBuffering && stalledFor > const Duration(seconds: 12)) {
        _recoverFromBufferFailure();
      }
    });
  }

  Future<void> _recoverFromBufferFailure() async {
    if (_disposed || _initializing) return;
    final oldPosition = videoPlayerPlus?.controller.value.position ?? Duration.zero;
    await _disposeController();

    if (_candidateIndex + 1 < _candidates.length) {
      _candidateIndex++;
    } else {
      _candidateIndex = 0;
    }

    await initController(forceReloadCandidates: _candidateIndex == 0);
    final controller = videoPlayerPlus?.controller;
    if (controller != null && controller.value.isInitialized) {
      final duration = controller.value.duration;
      final safePosition = oldPosition < duration ? oldPosition : Duration.zero;
      await controller.seekTo(safePosition);
      if (isVisible) await controller.play();
    }
  }

  Future<void> _disposeController() async {
    _bufferWatchdog?.cancel();
    final controller = videoPlayerPlus;
    videoPlayerPlus = null;
    if (controller != null) {
      controller.controller.removeListener(_videoListener);
      await controller.controller.pause();
      await controller.dispose();
    }
    if (mounted && !_disposed) setState(() {});
  }

  void resetVideo() {
    videoPlayerPlus?.controller.seekTo(Duration.zero);
    play();
  }

  Future<void> play() async {
    if (videoPlayerPlus == null) {
      await initController();
    }
    final controller = videoPlayerPlus?.controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (!controller.value.isPlaying) {
      await controller.play();
      if (mounted) setState(() => isPlaying = true);
    }
  }

  Future<void> pause() async {
    final controller = videoPlayerPlus?.controller;
    if (controller != null &&
        controller.value.isInitialized &&
        controller.value.isPlaying) {
      await controller.pause();
      if (mounted) setState(() => isPlaying = false);
    }
  }

  void toggleMute() {
    final controller = videoPlayerPlus?.controller;
    if (controller == null) return;
    isMuted = !isMuted;
    controller.setVolume(isMuted ? 0 : 1);
    setState(() {});
  }

  Future<void> _manualRetry() async {
    _retryAttempt = 0;
    _candidateIndex = 0;
    await _disposeController();
    await initController(forceReloadCandidates: true);
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _connectivitySubscription?.cancel();
    _retryTimer?.cancel();
    _bufferWatchdog?.cancel();
    final controller = videoPlayerPlus;
    videoPlayerPlus = null;
    controller?.controller.removeListener(_videoListener);
    controller?.controller.pause();
    controller?.dispose();
    super.dispose();
  }

  @override
  void deactivate() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      videoPlayerPlus?.controller.pause();
    });
    super.deactivate();
  }

  @override
  void didUpdateWidget(covariant ReelsPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl ||
        oldWidget.hlsUrl != widget.hlsUrl ||
        oldWidget.qualityUrls != widget.qualityUrls) {
      _candidates = const [];
      _candidateIndex = 0;
      _retryAttempt = 0;
      _disposeController().then((_) {
        if (isVisible) initController(forceReloadCandidates: true);
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && isVisible) {
      play();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: ValueKey('${widget.contentId}-${widget.videoUrl}'),
      onVisibilityChanged: (info) async {
        final fraction = info.visibleFraction;

        // Adjacent PageView items are built early. Initializing at a very small
        // visible fraction preloads the next reel without downloading the whole feed.
        if (fraction > 0.02 && videoPlayerPlus == null && !_initializing) {
          await initController();
        }

        final newVisible = fraction > 0.60;
        if (newVisible && !isVisible) _addViewApi();

        if ((Constant.userID ?? '').isNotEmpty &&
            !widget.isDownload &&
            !widget.isFakeVideo &&
            isVisible &&
            !newVisible) {
          final controller = videoPlayerPlus?.controller;
          if (controller != null && controller.value.isInitialized) {
            playerProvider.getVideoDuration(
              widget.contentId,
              widget.type,
              controller.value.position.inMilliseconds,
              controller.value.duration.inMilliseconds,
            );
          }
        }

        isVisible = newVisible;
        if (!mounted) return;
        if (isVisible) {
          await play();
        } else {
          await pause();
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          if (_hasError) {
            await _manualRetry();
            return;
          }
          final playing = videoPlayerPlus?.controller.value.isPlaying ?? false;
          if (playing) {
            await pause();
          } else {
            await play();
          }
          if (!mounted) return;
          setState(() => showPlayPauseIcon = true);
          Future.delayed(const Duration(milliseconds: 600), () {
            if (mounted) setState(() => showPlayPauseIcon = false);
          });
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (videoPlayerPlus == null ||
                !videoPlayerPlus!.controller.value.isInitialized)
              _buildLoadingLayer()
            else
              FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: videoPlayerPlus!.controller.value.size.width,
                  height: videoPlayerPlus!.controller.value.size.height,
                  child: VideoPlayer(videoPlayerPlus!.controller),
                ),
              ),
            if (_isBuffering && !_hasError)
              const Center(
                child: CircularProgressIndicator(
                  color: white,
                  backgroundColor: colorPrimary,
                ),
              ),
            if (_hasError)
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: black.withValues(alpha: 0.70),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.wifi_off_rounded, color: white, size: 34),
                      const SizedBox(height: 8),
                      const Text(
                        'Connection is weak',
                        style: TextStyle(color: white, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tap to retry',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 10),
                      FilledButton.icon(
                        onPressed: () {
                          _manualRetry();
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            if (!widget.isFakeVideo) ...[
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: showPlayPauseIcon ? 1 : 0,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 20,
                    children: [
                      _circleButton(
                        onTap: toggleMute,
                        icon: isMuted ? Typcn.volume_mute : Typcn.volume_up,
                        size: 20,
                        padding: const EdgeInsets.all(12),
                      ),
                      _circleButton(
                        onTap: () {
                          if (isPlaying) {
                            pause();
                          } else {
                            play();
                          }
                        },
                        icon: isPlaying ? Uil.pause : Uil.play,
                        size: 36,
                        padding: const EdgeInsets.all(12),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        fit: FlexFit.loose,
                        child: Padding(
                          padding: const EdgeInsets.only(
                            left: 12,
                            right: 8,
                          ),
                          child: widget.contentWidget ?? const SizedBox(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (videoPlayerPlus != null &&
                          videoPlayerPlus!.controller.value.isInitialized)
                        VideoProgressIndicator(
                          videoPlayerPlus!.controller,
                          allowScrubbing: true,
                          colors: VideoProgressColors(
                            playedColor: colorPrimary,
                            bufferedColor: white.withValues(alpha: 0.6),
                            backgroundColor: gray,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingLayer() {
    return Stack(
      alignment: Alignment.center,
      children: [
        _buildImage(),
        if (!_hasError)
          const CircularProgressIndicator(
            color: white,
            backgroundColor: colorPrimary,
          ),
      ],
    );
  }

  Widget _buildImage() {
    if (widget.isDownload) {
      return MyFileImage(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        imagePath: widget.thumbnailImg ?? '',
        fit: BoxFit.cover,
      );
    }
    return MyNetworkImage(
      height: MediaQuery.of(context).size.height,
      width: MediaQuery.of(context).size.width,
      imagePath: widget.thumbnailImg ?? '',
      fit: BoxFit.cover,
    );
  }

  Widget _circleButton({
    required VoidCallback onTap,
    required String icon,
    double size = 24,
    EdgeInsets padding = const EdgeInsets.all(8),
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: black.withValues(alpha: 0.6),
        shape: BoxShape.circle,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(50),
        child: Iconify(icon, color: white, size: size),
      ),
    );
  }
}
