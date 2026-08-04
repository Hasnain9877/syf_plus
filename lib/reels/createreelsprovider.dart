import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:camera/camera.dart';
import '/utils/utils.dart';
import '/reels/custom/custom_thumbnail.dart';
import '/reels/custom/custom_video_time.dart';
import '/reels/loadingoverlay.dart';
import '/reels/previewreels.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class CreateReelsProvider extends ChangeNotifier {
  // ─── Camera ────────────────────────────────────────────────
  CameraController? cameraController;
  bool isCameraInitialized = false;
  bool isFrontCamera = true;
  bool isFlashOn = false;

  // ─── Recording ────────────────────────────────────────────
  int countTime = 0;
  Timer? timer;
  int selectedDuration = 15;
  final List<int> recordingDurations = [15, 30, 45, 60, 90, 120];
  String isRecording = "stop"; // start, pause, stop

  // ─── Video metadata ────────────────────────────────────────
  double? videoTime;
  String? videoImage;

  // ─── Initialisation ──────────────────────────────────────
  bool _initializing = false;

  // ─── Permission & init ────────────────────────────────────
  Future<void> onGetPermission(BuildContext context) async {
    if (_initializing) return;
    _initializing = true;
    final statuses = await [Permission.camera, Permission.microphone].request();

    if (statuses[Permission.camera]!.isGranted &&
        statuses[Permission.microphone]!.isGranted) {
      await _initCamera();
    } else {
      if (context.mounted) {
        Utils.showSnackbar(context, "Please allow camera & microphone", false);
      }
    }
    _initializing = false;
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      final camera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      cameraController = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: true,
      );
      await cameraController!.initialize();
      try {
        cameraController!.prepareForVideoRecording();
        await Future.wait([
          cameraController!.setExposureMode(ExposureMode.auto),
          cameraController!.setFocusMode(FocusMode.auto),
          cameraController!.setExposureOffset(0.0),
        ]);
        log("Camera init successfull");
      } catch (e) {
        log("Camera Init error: $e");
      }

      isCameraInitialized = true;
      isFrontCamera = camera.lensDirection == CameraLensDirection.front;
      notifyListeners();
    } catch (e) {
      printLog("Camera init error: $e");
    }
  }

  Future<void> onDisposeEffect() async {
    await cameraController?.dispose();
    cameraController = null;
    isCameraInitialized = false;
    isFlashOn = false;
    isRecording = "stop";
    notifyListeners();
  }

  // ─── Flash ─────────────────────────────────────────────────
  Future<void> onSwitchEffectFlash() async {
    // Flash only works on back camera
    if (!isFrontCamera) {
      isFlashOn = !isFlashOn;
      await cameraController?.setFlashMode(
        isFlashOn ? FlashMode.torch : FlashMode.off,
      );
      notifyListeners();
    }
  }

  // ─── Flip Camera ───────────────────────────────────────────
  Future<void> onSwitchEffectCamera(BuildContext context) async {
    if (isRecording != "stop") {
      printLog("Can't switch while recording");
      return;
    }
    LoadingOverlay().show(context);
    try {
      final cameras = await availableCameras();
      final currentLens = isFrontCamera
          ? CameraLensDirection.back
          : CameraLensDirection.front;
      final newCam = cameras.firstWhere(
        (cam) => cam.lensDirection == currentLens,
        orElse: () => cameras.first,
      );
      await cameraController?.dispose();
      cameraController = CameraController(
        newCam,
        ResolutionPreset.medium,
        enableAudio: true,
      );
      await cameraController!.initialize();
      await Future.wait([
        cameraController!.setExposureMode(ExposureMode.auto),
        cameraController!.setFocusMode(FocusMode.auto),
        cameraController!.setExposureOffset(0.0),
      ]);
      isFrontCamera = currentLens == CameraLensDirection.front;
      isFlashOn = false;
      notifyListeners();
    } catch (e) {
      printLog("Flip camera error: $e");
    }
    LoadingOverlay().hide();
  }

  // ─── Recording ─────────────────────────────────────────────
  Future<void> onStartEffectRecording() async {
    try {
      if (cameraController == null || !isCameraInitialized) return;
      await cameraController!.startVideoRecording();
      await Future.wait([
        cameraController!.setExposureMode(ExposureMode.auto),
        cameraController!.setFocusMode(FocusMode.auto),
        cameraController!.setExposureOffset(0.0),
      ]);
      onChangeRecordingEvent("start");
      printLog("Recording started");
    } catch (e) {
      onChangeRecordingEvent("stop");
      printLog("Start recording error: $e");
    }
  }

  Future<String?> onStopEffectRecording(BuildContext context) async {
    try {
      if (cameraController == null ||
          !cameraController!.value.isRecordingVideo) {
        return null;
      }
      final XFile file = await cameraController!.stopVideoRecording();
      onChangeRecordingEvent("stop");
      printLog("Recording saved: ${file.path}");
      return file.path;
    } catch (e) {
      onChangeRecordingEvent("stop");
      printLog("Stop recording error: $e");
      return null;
    }
  }

  // ─── Long press handlers ──────────────────────────────────
  Future<void> onLongPressStart(
    BuildContext context,
    LongPressStartDetails details,
    String? audioPath,
    String? musicId,
  ) async {
    onChangeRecordingEvent("start");
    onChangeTimer(context, audioPath: audioPath, musicId: musicId);
    onStartEffectRecording();
  }

  Future<void> onLongPressEnd(
    BuildContext context,
    String? audioPath,
    musicId,
  ) async {
    onChangeRecordingEvent("stop");
    onChangeTimer(context);
    if (!context.mounted) return;
    final videoPath = await onStopEffectRecording(context);
    if (videoPath != null && context.mounted) {
      onPreviewVideo(
        context,
        videoPath,
        audioPath: audioPath,
        musicId: musicId,
      );
    }
  }

  // ─── Timer ─────────────────────────────────────────────────
  Future<void> onChangeTimer(
    BuildContext context, {
    String? audioPath,
    String? musicId,
  }) async {
    if (isRecording == "start") {
      timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
        if (isRecording == "start" && countTime <= selectedDuration) {
          countTime++;
          notifyListeners();
          if (countTime == selectedDuration) {
            countTime = 0;
            timer.cancel();
            onChangeRecordingEvent("stop");
            if (!context.mounted) return;
            final videoPath = await onStopEffectRecording(context);
            if (videoPath != null && context.mounted) {
              onPreviewVideo(
                context,
                videoPath,
                audioPath: audioPath ?? "",
                musicId: musicId ?? "0",
              );
            }
          }
        }
      });
    } else if (isRecording == "pause") {
      timer?.cancel();
      notifyListeners();
    } else {
      countTime = 0;
      timer?.cancel();
      onChangeRecordingEvent("stop");
      notifyListeners();
    }
  }

  // ─── Duration ──────────────────────────────────────────────
  Future<void> onChangeRecordingDuration(int index) async {
    selectedDuration = recordingDurations[index];
    notifyListeners();
  }

  Future<void> onChangeRecordingEvent(String type) async {
    isRecording = type;
    notifyListeners();
  }

  // ─── Reset ─────────────────────────────────────────────────
  void resetReelState() {
    timer?.cancel();
    timer = null;
    countTime = 0;
    isRecording = "stop";
    videoTime = null;
    videoImage = null;
    isFlashOn = false;
    selectedDuration = 15;
    notifyListeners();
  }

  // ─── FFmpeg: Remove audio ─────────────────────────────────
  Future<String?> onRemoveAudio(String videoPath) async {
    final outputPath =
        '${(await getTemporaryDirectory()).path}/RM_${DateTime.now().millisecondsSinceEpoch}.mp4';

    final cmd = '-i "$videoPath" -c copy -an "$outputPath"';

    final session = await FFmpegKit.execute(cmd);
    final rc = await session.getReturnCode();

    if (ReturnCode.isSuccess(rc)) {
      printLog("Remove Audio Success => $outputPath");
      return outputPath;
    } else {
      printLog("Remove Audio Failed => $rc");
      return null;
    }
  }

  // ─── FFmpeg: Merge audio + video ──────────────────────────
  Future<String?> onMergeAudioWithVideo(
    String videoPath,
    String audioPath,
  ) async {
    final outputPath =
        '${(await getTemporaryDirectory()).path}/FV_${DateTime.now().millisecondsSinceEpoch}.mp4';

    final cmd =
        '-i "$videoPath" '
        '-i "$audioPath" '
        '-c:v copy '
        '-c:a aac -b:a 128k '
        '-map 0:v:0 -map 1:a:0 '
        '-shortest '
        '"$outputPath"';

    final session = await FFmpegKit.execute(cmd);
    final rc = await session.getReturnCode();

    if (ReturnCode.isSuccess(rc)) {
      printLog("Merge Success => $outputPath");
      return outputPath;
    } else {
      printLog("Merge Failed => $rc");
      return null;
    }
  }

  // ─── Preview ───────────────────────────────────────────────
  Future<void> onPreviewVideo(
    BuildContext context,
    String videoPath, {
    String? audioPath,
    String? musicId,
  }) async {
    LoadingOverlay().show(context);

    try {
      videoImage = await CustomThumbnail.onGet(videoPath);
      videoTime = (await CustomVideoTime.onGet(videoPath) ?? 0).toDouble();

      final bool hasAudio =
          audioPath != null &&
          audioPath.isNotEmpty &&
          File(audioPath).existsSync();

      if (!hasAudio) {
        if (!context.mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => PreviewReels(
              filePath: videoPath,
              musicId: musicId,
              videoImageFile: videoImage,
              fileType: 'video',
            ),
          ),
        ).then((_) {
          // Reset effect (none, just reset state)
          resetReelState();
        });
        return;
      } else {
        printLog("Using Trimmed Audio => $audioPath");
        if (!context.mounted) return;

        if (!File(audioPath).existsSync()) {
          Utils.showSnackbar(context, "Music file not found", false);
          return;
        }

        final muteVideoPath = await onRemoveAudio(videoPath);
        if (muteVideoPath == null) {
          if (!context.mounted) return;
          Utils.showSnackbar(context, "Audio remove failed", false);
          return;
        }

        final mergedPath = await onMergeAudioWithVideo(
          muteVideoPath,
          audioPath,
        );

        if (mergedPath == null) {
          if (!context.mounted) return;
          Utils.showSnackbar(context, "Merge failed", false);
          return;
        }

        if (!context.mounted) return;

        Navigator.push(
          context,
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => PreviewReels(
              filePath: mergedPath,
              videoImageFile: videoImage,
              musicId: musicId,
              fileType: 'video',
            ),
          ),
        ).then((_) {
          resetReelState();
        });
      }
    } catch (e, s) {
      printLog("Preview error => $e");
      printLog(s.toString());
      if (context.mounted) {
        Utils.showSnackbar(context, "Something went wrong", false);
      }
    } finally {
      LoadingOverlay().hide();
    }
  }

  // ─── Get audio duration ────────────────────────────────────
  Future<double?> onGetSoundTime(String audioPath) async {
    final AudioPlayer tempPlayer = AudioPlayer();

    try {
      await tempPlayer.setSource(DeviceFileSource(audioPath));
      final duration = await tempPlayer.getDuration();
      await tempPlayer.dispose();
      return duration?.inSeconds.toDouble();
    } catch (e) {
      await tempPlayer.dispose();
      printLog("Get sound time error => $e");
      return null;
    }
  }
}
