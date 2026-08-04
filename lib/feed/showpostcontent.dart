import '/widget/mynetworkimg.dart';
import '/feed/feedprovider.dart';
import '/utils/color.dart';
import '/utils/utils.dart';
import '/widget/nodata.dart';
import '/model/feedmodel.dart' as feedpost;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/typcn.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class ShowPostContent extends StatefulWidget {
  final List<feedpost.FeedContent>? postContent;
  final String? title, type, image, video, contentType;
  final int clickPos;
  const ShowPostContent({
    super.key,
    required this.type,
    this.postContent,
    required this.clickPos,
    required this.title,
    this.image,
    this.video,
    this.contentType,
  });

  @override
  State<ShowPostContent> createState() => _ShowPostContentState();
}

class _ShowPostContentState extends State<ShowPostContent> {
  late PageController pageController;
  @override
  void initState() {
    super.initState();
    pageController = PageController(
      initialPage: widget.clickPos,
      viewportFraction: 1,
    );
    // Pause all feed-card videos when fullscreen opens
    VideoControllerManager.pauseAll();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return buildPostContent();
    } else {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: Utils().otherPageAppBar(context, widget.title ?? "", false),
        body: SafeArea(
          child: (widget.type == "ads") ? adsContent() : buildPostContent(),
        ),
      );
    }
  }

  Widget buildPostContent() {
    return Consumer<FeedProvider>(
      builder: (context, feedprovider, child) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, kIsWeb ? 0 : 50),
          child: Column(
            mainAxisAlignment: .start,
            crossAxisAlignment: .center,
            children: [
              Expanded(
                child: PageView.builder(
                  pageSnapping: true,
                  physics: const AlwaysScrollableScrollPhysics(),
                  controller: pageController,
                  itemCount: (widget.postContent?.length ?? 0),
                  scrollDirection: Axis.horizontal,
                  allowImplicitScrolling: false,
                  onPageChanged: (index) {
                    feedprovider.setCurrentBanner(index);
                    VideoControllerManager.pauseAllFullscreenExcept(index);
                  },
                  itemBuilder: (context, index) {
                    return postContentItem(index: index);
                  },
                ),
              ),
              const SizedBox(height: 20),
              ((widget.postContent?.length ?? 0) > 1)
                  ? SmoothPageIndicator(
                      controller: pageController,
                      count: widget.postContent?.length ?? 0,
                      effect: const ExpandingDotsEffect(
                        dotWidth: 10,
                        dotHeight: 8,
                        dotColor: blackFeed,
                        expansionFactor: 4,
                        offset: 1,
                        activeDotColor: colorPrimary,
                        radius: 100,
                        strokeWidth: 1,
                        spacing: 8,
                      ),
                    )
                  : const SizedBox.shrink(),
            ],
          ),
        );
      },
    );
  }

  Widget postContentItem({required int index}) {
    if (widget.postContent?[index].contentType == 1 ||
        widget.contentType == "1") {
      return PhotoView(
        enableRotation: true,
        tightMode: true,
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => const NoData(),
        backgroundDecoration: const BoxDecoration(color: Colors.black),
        loadingBuilder: (context, event) => Utils.pageLoader(context),
        imageProvider: NetworkImage(
          widget.postContent?[index].image.toString() ?? "",
        ),
      );
    } else {
      return VideoPlayerWidget(
        // Use negative mainIndex namespace to avoid key conflicts with feed cards
        mainIndex: -1,
        pagePos: widget.clickPos,
        imageUrl: widget.postContent?[index].image.toString() ?? "",
        videoUrl: widget.postContent?[index].video.toString() ?? "",
        fit: BoxFit.contain,
      );
    }
  }

  Widget adsContent() {
    return Center(child: adsContentItem());
  }

  Widget adsContentItem() {
    if (widget.contentType == "1") {
      return PhotoView(
        enableRotation: true,
        tightMode: true,
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => const NoData(),
        backgroundDecoration: const BoxDecoration(color: Colors.black),
        loadingBuilder: (context, event) => Utils.pageLoader(context),
        imageProvider: NetworkImage(widget.image ?? ""),
      );
    } else {
      return VideoPlayerWidget(
        mainIndex: -1,
        pagePos: 0,
        imageUrl: widget.image.toString(),
        videoUrl: widget.video ?? "",
        fit: BoxFit.contain,
      );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// VideoPlayerWidget
// ─────────────────────────────────────────────────────────────────────────────

class VideoPlayerWidget extends StatefulWidget {
  final String? videoUrl, imageUrl;
  final int? pagePos, mainIndex;
  final BoxFit fit;
  final bool isFakeVideo;

  const VideoPlayerWidget({
    super.key,
    this.isFakeVideo = false,
    this.imageUrl,
    this.mainIndex,
    this.pagePos,
    this.videoUrl,
    this.fit = BoxFit.cover,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget>
    with AutomaticKeepAliveClientMixin {
  VideoPlayerController? _controller;

  bool _isVisible = false;
  bool _isMuted = false;
  bool _isCompleted = false;
  bool isPlaying = false;

  String get _key => '${widget.mainIndex}_${widget.pagePos}';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    _controller =
        VideoPlayerController.networkUrl(
            Uri.parse(widget.videoUrl ?? ""),
            httpHeaders: const {'Range': 'bytes=0-'},
          )
          ..initialize()
              .then((_) {
                if (!mounted) return;
                _controller!.addListener(_onVideoStateChanged);
                VideoControllerManager.register(_key, _controller!);
                // Only play if VisibilityDetector already confirmed this widget
                // is in view. This prevents off-screen videos (pre-built by
                // ListView) from auto-playing on startup.
                if (_isVisible && !_isCompleted) {
                  _controller?.play();
                }
                setState(() => isPlaying = true);
              })
              .catchError((e) {
                debugPrint('VideoPlayerWidget init error: $e');
              });
  }

  void _onVideoStateChanged() {
    if (!mounted || _controller == null) return;
    final v = _controller!.value;
    final completed =
        !v.isPlaying &&
        v.duration > Duration.zero &&
        v.position >= v.duration &&
        !v.isBuffering;
    if (completed != _isCompleted) {
      setState(() => _isCompleted = completed);
    }
  }

  void _play() {
    if (_controller != null && _isVisible && !_isCompleted) {
      _controller?.play();
      setState(() => isPlaying = true);
    }
  }

  void _pause() {
    _controller?.pause();
    setState(() => isPlaying = false);
  }

  void _toggleMute() {
    if (!mounted) return;
    setState(() {
      _isMuted = !_isMuted;
      _controller?.setVolume(_isMuted ? 0 : 1);
    });
  }

  void _resetVideo() async {
    if (!mounted || _controller == null) return;
    setState(() => _isCompleted = false);
    await _controller!.seekTo(Duration.zero);
    await _controller!.play();
  }

  @override
  void dispose() {
    VideoControllerManager.unregister(_key);
    _controller?.removeListener(_onVideoStateChanged);
    _controller?.pause();
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return VisibilityDetector(
      key: Key('video_$_key'),
      onVisibilityChanged: (info) {
        final visible = info.visibleFraction > 0.6;
        if (_isVisible == visible) return;
        _isVisible = visible;
        if (visible) {
          // Play now if already initialized; otherwise _initController will
          // pick up _isVisible=true and play once initialization completes.
          if (_controller != null &&
              _controller!.value.isInitialized &&
              !_isCompleted) {
            _controller?.play();
          }
        } else {
          _controller?.pause();
        }
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ── Video / Shimmer ───────────────────────────────────────────
          if (_controller != null && _controller!.value.isInitialized)
            Center(
              child: SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: _controller!.value.size.width,
                    height: _controller!.value.size.height,
                    child: AspectRatio(
                      aspectRatio: _controller!.value.aspectRatio,
                      child: VideoPlayer(_controller!),
                    ),
                  ),
                ),
              ),
            )
          else
            MyNetworkImage(
              imagePath: widget.imageUrl,
              fit: BoxFit.cover,
              height: MediaQuery.sizeOf(context).height,
              width: MediaQuery.sizeOf(context).width,
            ),
          if (widget.isFakeVideo == false) ...[
            // ── Replay button ─────────────────────────────────────────────
            if (_isCompleted)
              InkWell(
                onTap: _resetVideo,
                splashColor: transparent,
                focusColor: transparent,
                hoverColor: transparent,
                highlightColor: transparent,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Iconify(Typcn.refresh, size: 36, color: white),
                ),
              ),

            // ── Mute / Unmute ─────────────────────────────────────────────
            Positioned(
              bottom: 10,
              right: 10,
              child: Row(
                spacing: 4,
                crossAxisAlignment: .end,
                mainAxisAlignment: .end,
                children: [
                  if (!_isCompleted)
                    InkWell(
                      onTap: () {
                        if (_controller == null ||
                            !_controller!.value.isInitialized) {
                          return;
                        }
                        if (_controller!.value.isPlaying) {
                          _pause();
                          isPlaying = false;
                        } else {
                          _play();
                          isPlaying = true;
                        }
                      },
                      splashColor: transparent,
                      focusColor: transparent,
                      hoverColor: transparent,
                      highlightColor: transparent,
                      child: Iconify(
                        isPlaying ? Typcn.media_pause : Typcn.media_play,
                        size: 25,
                        color: white,
                      ),
                    ),
                  InkWell(
                    onTap: _toggleMute,
                    splashColor: transparent,
                    focusColor: transparent,
                    hoverColor: transparent,
                    highlightColor: transparent,
                    child: Iconify(
                      _isMuted ? Typcn.volume_mute : Typcn.volume_up,
                      size: 25,
                      color: white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// VideoControllerManager
// ─────────────────────────────────────────────────────────────────────────────

class VideoControllerManager {
  static final Map<String, VideoPlayerController> controllers = {};

  static void register(String key, VideoPlayerController controller) {
    controllers[key] = controller;
  }

  static void unregister(String key) {
    controllers.remove(key);
  }

  /// Pauses every controller except the one matching [feedIndex]_[pageIndex].
  /// Used by feed-card carousel swipes.
  static void pauseAllExcept(int feedIndex, int pageIndex) {
    final activeKey = '${feedIndex}_$pageIndex';
    for (final entry in controllers.entries) {
      if (entry.key != activeKey) {
        _safePause(entry.value);
      }
    }
  }

  /// Pauses every fullscreen controller (mainIndex == -1) except [pageIndex].
  /// Used by ShowPostContent when paging.
  static void pauseAllFullscreenExcept(int pageIndex) {
    final activeKey = '-1_$pageIndex';
    for (final entry in controllers.entries) {
      if (entry.key.startsWith('-1_') && entry.key != activeKey) {
        _safePause(entry.value);
      }
    }
  }

  /// Pauses ALL controllers — called when fullscreen opens so feed videos stop.
  static void pauseAll() {
    for (final controller in controllers.values) {
      _safePause(controller);
    }
  }

  static void _safePause(VideoPlayerController controller) {
    if (controller.value.isInitialized && controller.value.isPlaying) {
      controller.pause();
    }
  }
}
