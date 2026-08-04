import 'package:camera/camera.dart';
import '/pages/gallery_image_video.dart';
import '/reels/music_bottomsheet_open.dart';
import '/reels/music_bottomsheet_open_provider.dart';
import '/utils/color.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/reels/circle_icon_button_ui.dart';
import '/reels/createreelsprovider.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class CreateReels extends StatefulWidget {
  const CreateReels({super.key});

  @override
  State<CreateReels> createState() => _CreateReelsState();
}

class _CreateReelsState extends State<CreateReels> with WidgetsBindingObserver {
  late CreateReelsProvider createReelsProvider;
  late MusicBottomsheetOpenProvider musicBottomsheetOpenProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    createReelsProvider = Provider.of<CreateReelsProvider>(
      context,
      listen: false,
    );
    musicBottomsheetOpenProvider = Provider.of<MusicBottomsheetOpenProvider>(
      context,
      listen: false,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      createReelsProvider.onGetPermission(context);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    createReelsProvider.onDisposeEffect();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final ctrl = createReelsProvider.cameraController;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      createReelsProvider.onDisposeEffect();
    } else if (state == AppLifecycleState.resumed) {
      createReelsProvider.onGetPermission(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    return Consumer2<CreateReelsProvider, MusicBottomsheetOpenProvider>(
      builder:
          (context, createReelsProvider, musicBottomsheetOpenProvider, child) {
            return PopScope(
              onPopInvokedWithResult: (didPop, result) {
                createReelsProvider.resetReelState();
                createReelsProvider.onDisposeEffect();
                musicBottomsheetOpenProvider.clearSelectedMusic();
              },
              child: Scaffold(
                backgroundColor: Colors.black,
                body: _buildView(),
              ),
            );
          },
    );
  }

  Widget _buildView() {
    final isInit = createReelsProvider.isCameraInitialized;
    final controller = createReelsProvider.cameraController;

    return Stack(
      alignment: Alignment.center,
      children: [
        // ─── Camera Preview (full screen, no stretching) ──
        if (isInit && controller != null)
          Positioned.fill(
            child: SizedBox(
              width: MediaQuery.sizeOf(context).width,
              height:
                  MediaQuery.sizeOf(context).width /
                  controller.value.aspectRatio,
              child: CameraPreview(controller),
            ),
          )
        else
          Container(
            color: Colors.black,
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.videocam_off, color: Colors.white54, size: 48),
                  SizedBox(height: 12),
                  Text(
                    'Camera initializing...',
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),

        // ─── Music chip ──────────────────────────────────
        if (musicBottomsheetOpenProvider.hasSelectedMusic)
          Positioned(
            top: 20,
            child: SafeArea(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 60,
                    width: 200,
                    padding: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: black.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: .center,
                      spacing: 6,
                      children: [
                        MyNetworkImage(
                          imagePath:
                              musicBottomsheetOpenProvider.selectMusicImage,
                          height: 40,
                          width: 40,
                          radius: 10,
                          fit: BoxFit.cover,
                        ),
                        Expanded(
                          child: MyText(
                            text:
                                musicBottomsheetOpenProvider.selectMusicTitle ??
                                "",
                            color: white,
                            maxline: 2,
                            fontsizeNormal: Dimens.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: -8,
                    right: -8,
                    child: InkWell(
                      splashColor: transparent,
                      focusColor: transparent,
                      hoverColor: transparent,
                      highlightColor: transparent,
                      onTap: () {
                        musicBottomsheetOpenProvider.clearSelectedMusic();
                      },
                      child: Icon(Icons.close, size: 25, color: white),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // ─── Top right buttons ──────────────────────────
        Positioned(
          top: 65,
          child: Container(
            width: MediaQuery.sizeOf(context).width,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              crossAxisAlignment: .end,
              children: [
                CircleIconButtonUi(
                  circleSize: 40,
                  iconSize: 20,
                  color: blackFeed,
                  icon: "ic_close.webp",
                  iconColor: white,
                  callback: () {
                    if (Navigator.canPop(context)) Navigator.pop(context);
                    createReelsProvider.resetReelState();
                  },
                ),
                const SizedBox(height: 20),
                CircleIconButtonUi(
                  circleSize: 40,
                  iconSize: 20,
                  color: blackFeed,
                  icon: createReelsProvider.isFlashOn
                      ? "ic_flash_on.webp"
                      : "ic_flash_off.webp",
                  iconColor: white,
                  callback: createReelsProvider.onSwitchEffectFlash,
                ),
                const SizedBox(height: 20),
                CircleIconButtonUi(
                  circleSize: 40,
                  iconSize: 20,
                  color: blackFeed,
                  icon: "ic_rotate_camera.webp",
                  iconColor: white,
                  callback: () {
                    createReelsProvider.onSwitchEffectCamera(context);
                  },
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    musicBottomsheetOpenProvider.setTrimDuration(
                      createReelsProvider.selectedDuration,
                    );
                    showModalBottomSheet(
                      context: context,
                      isDismissible: true,
                      isScrollControlled: true,
                      enableDrag: true,
                      sheetAnimationStyle: AnimationStyle(
                        curve: Curves.bounceInOut,
                        duration: const Duration(milliseconds: 600),
                      ),
                      builder: (_) => const MusicBottomsheetOpen(),
                    );
                  },
                  child: Container(
                    height: 40,
                    width: 40,
                    padding: const EdgeInsets.only(right: 2),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: blackFeed,
                    ),
                    child: const Center(
                      child: Icon(Icons.music_note, size: 20, color: white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ─── Duration chips ──────────────────────────────
        Positioned(
          bottom: 125,
          child: Visibility(
            visible: createReelsProvider.isRecording == "stop",
            child: Container(
              height: 43,
              width: MediaQuery.sizeOf(context).width,
              color: transparent,
              child: Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: 15),
                  child: ListView.builder(
                    shrinkWrap: true,
                    scrollDirection: Axis.horizontal,
                    itemCount: createReelsProvider.recordingDurations.length,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GestureDetector(
                        onTap: () => createReelsProvider
                            .onChangeRecordingDuration(index),
                        child: Container(
                          height: 20,
                          width: 50,
                          decoration: BoxDecoration(
                            color:
                                createReelsProvider.selectedDuration ==
                                    createReelsProvider
                                        .recordingDurations[index]
                                ? colorPrimary
                                : white.withValues(alpha: .6),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Center(
                            child: MyText(
                              text:
                                  "${createReelsProvider.recordingDurations[index]}s",
                              color:
                                  createReelsProvider.selectedDuration ==
                                      createReelsProvider
                                          .recordingDurations[index]
                                  ? white
                                  : blackFeed,
                              fontsizeNormal: 14,
                              fontwaight: FontWeight.w500,
                              maxline: 1,
                              multilanguage: false,
                              overflow: TextOverflow.ellipsis,
                              textalign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        // ─── Bottom bar ──────────────────────────────────
        Positioned(
          bottom: 20,
          child: Container(
            width: MediaQuery.sizeOf(context).width,
            color: transparent,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                const Expanded(child: Offstage()),
                GestureDetector(
                  onTap: () async {
                    Utils.navigatePage(
                      context,
                      GalleryImageVideo(uploadType: "reel"),
                      "2",
                    );
                  },
                  child: Container(
                    height: 40,
                    width: 40,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: blackFeed,
                    ),
                    child: const Icon(
                      Icons.photo_rounded,
                      size: 20,
                      color: white,
                    ),
                  ),
                ),
                const SizedBox(width: 40),
                Expanded(
                  child: GestureDetector(
                    onLongPressStart: (details) {
                      createReelsProvider.onLongPressStart(
                        context,
                        details,
                        musicBottomsheetOpenProvider.trimMusicPath,
                        musicBottomsheetOpenProvider.selectMusicId,
                      );
                    },
                    onTap: () {
                      // optional
                    },
                    onLongPressEnd: (details) {
                      createReelsProvider.onLongPressEnd(
                        context,
                        musicBottomsheetOpenProvider.trimMusicPath,
                        musicBottomsheetOpenProvider.selectMusicId,
                      );
                    },
                    child: Container(
                      height: 100,
                      width: 100,
                      color: transparent,
                      child: Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              height: 55,
                              width: 55,
                              child: CircularProgressIndicator(
                                value: createReelsProvider.isRecording == "stop"
                                    ? 1
                                    : createReelsProvider.countTime *
                                          (1 /
                                              createReelsProvider
                                                  .selectedDuration),
                                backgroundColor: Colors.white.withValues(
                                  alpha: 51,
                                ),
                                color: createReelsProvider.isRecording == "stop"
                                    ? white
                                    : colorAccent,
                                strokeWidth: 8,
                                strokeCap: StrokeCap.round,
                              ),
                            ),
                            Container(
                              height: 45,
                              width: 45,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    (createReelsProvider.isRecording == "stop")
                                    ? blackFeed
                                    : colorPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 40),
                const Expanded(child: Offstage()),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
