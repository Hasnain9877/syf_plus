import 'dart:io';
import '/main.dart';
import '/provider/videopreviewprovider.dart';
import '/utils/color.dart';
import '/utils/utils.dart';
import '/reels/custom/app_button_ui.dart';
import '/reels/uploadshort.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class PreviewReels extends StatefulWidget {
  final String? filePath, fileType, videoImageFile, musicId;

  const PreviewReels({
    super.key,
    this.musicId,
    this.filePath,
    this.fileType,
    this.videoImageFile,
  });

  @override
  State<PreviewReels> createState() => _PreviewReelsState();
}

class _PreviewReelsState extends State<PreviewReels> with RouteAware {
  late VideoPreviewProvider videoPreviewProvider;
  VideoPlayerController? _controller;

  @override
  void initState() {
    printLog("musicId ====> ${widget.musicId}");
    printLog("filePath ====> ${widget.filePath}");
    printLog("fileType ====> ${widget.fileType}");
    printLog("videoImage ==> ${widget.videoImageFile}");
    videoPreviewProvider = Provider.of<VideoPreviewProvider>(
      context,
      listen: false,
    );
    initController();
    super.initState();
  }

  @override
  void didChangeDependencies() {
    routeObserver.subscribe(this, ModalRoute.of(context)!);
    super.didChangeDependencies();
  }

  @override
  void didPop() {
    printLog("========= didPop =========");
    super.didPop();
  }

  @override
  void didPopNext() {
    printLog("========= didPopNext =========");
    if (_controller == null) {
      initController();
    }
    super.didPopNext();
  }

  Future<void> initController() async {
    if (widget.fileType != "video") return;

    try {
      final file = File(widget.filePath ?? "");

      if (!file.existsSync()) {
        printLog("❌ Video file does not exist");
        return;
      }

      _controller = VideoPlayerController.file(
        file,
        videoPlayerOptions: VideoPlayerOptions(
          mixWithOthers: true,
          allowBackgroundPlayback: false,
        ),
      );

      await _controller!.initialize();

      if (!mounted) return;

      _controller!
        ..setLooping(true)
        ..play();

      setState(() {});
    } catch (e) {
      printLog("❌ Video init error => $e");
    }
  }

  @override
  void didPush() {
    printLog("========= didPush =========");
    super.didPush();
  }

  @override
  void didPushNext() {
    printLog(
      "visibleInfo =====didPushNext====> ${videoPreviewProvider.visibleInfo?.visibleFraction}",
    );

    printLog("========= didPushNext =========");
    super.didPushNext();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: const Key('Preview'),
      onVisibilityChanged: (visibilityInfo) {
        if (!mounted || _controller == null) return;

        final visible = visibilityInfo.visibleFraction > 0.3;

        if (visible) {
          if (!_controller!.value.isPlaying) {
            _controller!.play();
          }
        } else {
          if (_controller!.value.isPlaying) {
            _controller!.pause();
          }
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          title: MyText(
            multilanguage: false,
            color: colorPrimaryDark,
            text: "Preview",
            fontsizeNormal: 18,
            fontwaight: FontWeight.w600,
            maxline: 1,
            overflow: TextOverflow.ellipsis,
            textalign: TextAlign.center,
            fontstyle: FontStyle.normal,
          ),
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: colorPrimaryDark,
            ),
            color: colorPrimaryDark,
            onPressed: () async {
              if (Navigator.canPop(context)) {
                if (!mounted) return;
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              }
            },
          ),
        ),
        extendBodyBehindAppBar: true,
        body: _buildUI(),
      ),
    );
  }

  Widget _buildUI() {
    return Stack(
      children: [
        (widget.fileType == "video") ? _buildPlayer() : _buildImage(),
        Positioned(
          bottom: 40,
          child: SizedBox(
            width: MediaQuery.of(context).size.width,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.of(context).size.width / 5,
              ),
              child: AppButtonUi(
                fontSize: 18,
                color: blackFeed,
                fontColor: white,
                title: "Next",
                callback: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UploadShort(
                        musicId: widget.musicId,
                        videoFile: File(widget.filePath ?? ""),
                        videoImageFile: File(widget.videoImageFile ?? ""),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayer() {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    return GestureDetector(
      onTap: () {
        if (_controller!.value.isPlaying) {
          _controller!.pause();
        } else {
          _controller!.play();
        }
      },
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _controller!.value.size.width,
            height: _controller!.value.size.height,
            child: VideoPlayer(_controller!),
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    return Container(
      height: MediaQuery.of(context).size.height,
      width: MediaQuery.of(context).size.width,
      alignment: Alignment.center,
      child: Image.file(File(widget.filePath ?? ""), fit: BoxFit.contain),
    );
  }
}
