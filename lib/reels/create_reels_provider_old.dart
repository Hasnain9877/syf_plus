// import 'dart:async';
// import 'dart:developer';
// import 'dart:io';
// import 'package:audioplayers/audioplayers.dart';
// import 'package:deepar_flutter_plus/deepar_flutter_plus.dart';
// import '/utils/constant.dart';
// import '/utils/utils.dart';
// import '/reels/custom/custom_thumbnail.dart';
// import '/reels/custom/custom_video_time.dart';
// import '/reels/loadingoverlay.dart';
// import '/reels/previewreels.dart';
// import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
// import 'package:ffmpeg_kit_flutter_new/return_code.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';

// class CreateReelsProvider extends ChangeNotifier {
//   // >>>>> >>>>> >>>>> Main Variable <<<<< <<<<< <<<<<

//   DeepArControllerPlus deepArController = DeepArControllerPlus();
//   bool isInitializeEffect = false;
//   bool isShowEffects = false;
//   int selectedEffectIndex = 0;
//   bool isFlashOn = false;
//   bool isFrontCamera = false;
//   int countTime = 0;
//   Timer? timer;
//   int selectedDuration = 15;
//   final List<int> recordingDurations = [15, 30, 45, 60, 90, 120];

//   double? videoTime;
//   String? videoImage;

//   String isRecording = "stop"; // Recording Types => [start,pause,stop]

//   // ===== EFFECT LIST =====
//   List<EffectModel> effectListData = [
//     EffectModel(
//       effect: "None",
//       image: "${Constant.videoImagePath}ic_none.webp",
//       name: "None",
//     ),
//     EffectModel(
//       effect: "${Constant.assetsEffectPath}effect_bright-glasses.deepar",
//       image: "${Constant.assetsEffectPath}img_bright_glasses.webp",
//       name: "Bright Glasses",
//     ),
//     EffectModel(
//       effect: "${Constant.assetsEffectPath}effect_neon_devil_horns.deepar",
//       image: "${Constant.assetsEffectPath}img_neon_devil_horns.webp",
//       name: "Neon Devil Horns",
//     ),
//     EffectModel(
//       effect: "${Constant.assetsEffectPath}effect_makeup-kim.deepar",
//       image: "${Constant.assetsEffectPath}img_makeup-kim.webp",
//       name: "Makeup Kim",
//     ),
//     EffectModel(
//       effect: "${Constant.assetsEffectPath}effect_burning_effect.deepar",
//       image: "${Constant.assetsEffectPath}img_burning_effect.webp",
//       name: "Burning Effect",
//     ),
//     EffectModel(
//       effect: "${Constant.assetsEffectPath}effect_spring-fairy.deepar",
//       image: "${Constant.assetsEffectPath}img_spring_fairy.webp",
//       name: "Spring Fairy",
//     ),
//     EffectModel(
//       effect: "${Constant.assetsEffectPath}effect_bunny_ears.deepar",
//       image: "${Constant.assetsEffectPath}img_bunny_ears.webp",
//       name: "Bunny Ears",
//     ),
//     EffectModel(
//       effect: "${Constant.assetsEffectPath}effect_butterfly_headband.deepar",
//       image: "${Constant.assetsEffectPath}img_butterfly_headband.webp",
//       name: "Butterfly Headband",
//     ),
//     EffectModel(
//       effect:
//           "${Constant.assetsEffectPath}effect_cracked_porcelain_face.deepar",
//       image: "${Constant.assetsEffectPath}img_cracked_porcelain_face.webp",
//       name: "Cracked Porcelain Face",
//     ),
//     EffectModel(
//       effect: "${Constant.assetsEffectPath}effect_face_swap.deepar",
//       image: "${Constant.assetsEffectPath}img_face_swap.webp",
//       name: "Face Swap",
//     ),
//     EffectModel(
//       effect: "${Constant.assetsEffectPath}effect_sequin_butterfly.deepar",
//       image: "${Constant.assetsEffectPath}img_sequin_butterfly.webp",
//       name: "Sequin Butterfly",
//     ),
//     EffectModel(
//       effect: "${Constant.assetsEffectPath}effect_spring_deer.deepar",
//       image: "${Constant.assetsEffectPath}img_spring_deer.webp",
//       name: "Spring Deer",
//     ),
//     EffectModel(
//       effect: "${Constant.assetsEffectPath}effect_small_flowers.deepar",
//       image: "${Constant.assetsEffectPath}img_small_flowers.webp",
//       name: "Small Flowers",
//     ),
//   ];

//   final List effectsCollection = [
//     "None",
//     "${Constant.assetsEffectPath}effect_bright-glasses.deepar",
//     "${Constant.assetsEffectPath}effect_neon_devil_horns.deepar",
//     "${Constant.assetsEffectPath}effect_makeup-kim.deepar",
//     "${Constant.assetsEffectPath}effect_burning_effect.deepar",
//     "${Constant.assetsEffectPath}effect_spring-fairy.deepar",
//     "${Constant.assetsEffectPath}effect_bunny_ears.deepar",
//     "${Constant.assetsEffectPath}effect_butterfly_headband.deepar",
//     "${Constant.assetsEffectPath}effect_cracked_porcelain_face.deepar",
//     "${Constant.assetsEffectPath}effect_face_swap.deepar",
//     // "${Constant.assetsEffectPath}effect_nick_shoes.deepar",
//     "${Constant.assetsEffectPath}effect_sequin_butterfly.deepar",
//     "${Constant.assetsEffectPath}effect_spring_deer.deepar",
//     "${Constant.assetsEffectPath}effect_small_flowers.deepar",
//   ];

//   final List<String> effectImages = [
//     "None",
//     "${Constant.assetsEffectPath}img_bright_glasses.webp",
//     "${Constant.assetsEffectPath}img_neon_devil_horns.webp",
//     "${Constant.assetsEffectPath}img_makeup-kim.webp",
//     "${Constant.assetsEffectPath}img_burning_effect.webp",
//     "${Constant.assetsEffectPath}img_spring_fairy.webp",
//     "${Constant.assetsEffectPath}img_bunny_ears.webp",
//     "${Constant.assetsEffectPath}img_butterfly_headband.webp",
//     "${Constant.assetsEffectPath}img_cracked_porcelain_face.webp",
//     "${Constant.assetsEffectPath}img_face_swap.webp",
//     // "${Constant.assetsImagesPath}img_nick_shoes.webp",
//     "${Constant.assetsEffectPath}img_sequin_butterfly.webp",
//     "${Constant.assetsEffectPath}img_small_flowers.webp",
//     "${Constant.assetsEffectPath}img_spring_deer.webp",
//   ];

//   final List<String> effectNames = [
//     "None",
//     "Bright Glasses",
//     "Neon Devil Horns",
//     "Makeup Kim",
//     "Burning Effect",
//     "Spring Fairy",
//     "Bunny Ears",
//     "Butterfly Headband",
//     "Cracked Porcelain Face",
//     "Face Swap",
//     // "Nick Shoes",
//     "Sequin Butterfly",
//     "Spring Deer",
//     "Small Flowers",
//   ];

//   final List effectsImageCollection = [];
//   bool _initializing = false;

//   Future<void> onGetPermission(BuildContext context) async {
//     if (_initializing) return;
//     _initializing = true;
//     final statuses = await [Permission.camera, Permission.microphone].request();

//     final camera = statuses[Permission.camera];
//     final microphone = statuses[Permission.microphone];

//     if (camera?.isGranted == true && microphone?.isGranted == true) {
//       await _initDeepAR();
//     } else {
//       if (!context.mounted) return;
//       Utils.showSnackbar(context, "Please allow permission !!", false);
//     }
//     _initializing = false;
//   }

//   Future<void> _initDeepAR() async {
//     try {
//       final result = await deepArController.initialize(
//         androidLicenseKey: Constant.effectAndroidLicenseKey,
//         iosLicenseKey: Constant.effectIosLicenseKey,
//         resolution: Resolution.medium,
//       );

//       if (result.success) {
//         isInitializeEffect = true;
//         isFrontCamera = true;
//         notifyListeners();
//         log("DeepAR initialized successfully");
//       } else {
//         // ✅ License failed — do NOT set isInitializeEffect = true
//         // ✅ Do NOT call destroy() — controller is in bad state
//         log("DeepAR license invalid — effects disabled");
//         isInitializeEffect = false;
//         await deepArController.destroy();
//         notifyListeners();
//       }
//     } catch (e) {
//       log("DeepAR init error: $e");
//       isInitializeEffect = false;
//       await deepArController.destroy();
//       notifyListeners();
//     }
//   }

//   // ===== EFFECT CHANGE (ONLY FUNCTION USED) =====
//   Future<void> onNewChangeEffect(int index) async {
//     try {
//       selectedEffectIndex = index;
//       printLog("========================= My Effed Index $selectedEffectIndex");

//       await deepArController.switchEffect(
//         effectListData[selectedEffectIndex].effect,
//       );

//       notifyListeners();
//     } catch (e) {
//       printLog("Switch Effect Failed => $e");
//     }
//   }

//   Future<void> onChangeEffect(int index) async {
//     try {
//       selectedEffectIndex = index;
//       await deepArController.switchEffect(
//         effectsCollection[selectedEffectIndex],
//       );
//       notifyListeners();
//     } catch (e) {
//       printLog("Switch Effect Failed => $e");
//     }
//   }

//   Future<void> onClearEffect(int index) async {
//     try {
//       if (selectedEffectIndex != 0) {
//         selectedEffectIndex = index;
//         notifyListeners();
//         if (isInitializeEffect) {
//           await onDisposeEffect();
//           await _initDeepAR();
//         }
//       }
//     } catch (e) {
//       printLog("Clear Effect Failed => $e");
//     }
//   }

//   Future<void> onDisposeEffect() async {
//     try {
//       if (isInitializeEffect && deepArController.isInitialized) {
//         await deepArController.destroy();
//       }
//     } catch (e) {
//       // ✅ Swallow the crash — invalid license causes native SIGABRT
//       printLog("DeepAR dispose error (safe): $e");
//     } finally {
//       // ✅ Always reset state regardless of error
//       deepArController = DeepArControllerPlus();
//       isInitializeEffect = false;
//       isFlashOn = false;
//       isRecording = "stop";
//       // notifyListeners();
//     }
//   }

//   // ===== TOGGLE EFFECT LIST =====
//   void onToggleEffect() {
//     isShowEffects = !isShowEffects;
//     notifyListeners();
//   }

//   // Future<void> onDisposeEffect() async {
//   //   try {
//   //     printLog("🔴 Destroying DeepAR...");
//   //     await deepArController.destroy();
//   //   } catch (e) {
//   //     printLog("Destroy DeepAR error => $e");
//   //   } finally {
//   //     isInitializeEffect = false;
//   //     isFlashOn = false;
//   //     isRecording = "stop";
//   //   }
//   // }

//   /// STEP 3: Safe Flash Toggle
//   Future<void> onSwitchEffectFlash() async {
//     if (isFrontCamera == false) {
//       if (isFlashOn) {
//         isFlashOn = false;
//         await deepArController.toggleFlash();
//       } else {
//         isFlashOn = true;
//         await deepArController.toggleFlash();
//       }
//       notifyListeners();
//     }
//   }

//   /// STEP 4: Safe Camera Switch
//   Future<void> onSwitchEffectCamera(BuildContext context) async {
//     if (isRecording == "stop") {
//       LoadingOverlay().show(context); // Start Loading...
//       if (isFlashOn) {
//         onSwitchEffectFlash();
//       }

//       try {
//         await deepArController.flipCamera();
//         isFrontCamera = !isFrontCamera;
//       } catch (e) {
//         printLog("Effect Flip Camera Failed !! =>$e");
//       }

//       LoadingOverlay().hide(); // Stop Loading...
//     } else {
//       printLog("Please Try After Complete Video Recording...");
//     }
//   }

//   /// STEP 7: Safe Recording Start
//   Future<void> onStartEffectRecording() async {
//     try {
//       if (isInitializeEffect) {
//         if (isShowEffects) {
//           onToggleEffect();
//         }
//         await deepArController.startVideoRecording();
//         onChangeRecordingEvent("start");
//         printLog("Video Recording Starting....");
//       }
//     } catch (e) {
//       onChangeRecordingEvent("stop");
//       printLog("Recording Starting Error => $e");
//     }
//   }

//   /// STEP 8: Safe Recording Stop
//   Future<String?> onStopEffectRecording(BuildContext context) async {
//     XFile? videoUrl;
//     try {
//       if (isFlashOn) {
//         onSwitchEffectFlash();
//       }
//       LoadingOverlay().show(context); // Start Loading...

//       final file = await deepArController.stopVideoRecording();
//       videoUrl = XFile(file.path);

//       LoadingOverlay().hide(); // Stop Loading...

//       onChangeRecordingEvent("stop");
//       printLog("Recording Video Path => ${videoUrl.path}");

//       return videoUrl.path;
//     } catch (e) {
//       onChangeRecordingEvent("stop");
//       printLog("Recording Stop Failed !! => $e");
//       return null;
//     }
//   }

//   Future<void> onLongPressStart(
//     BuildContext context,
//     LongPressStartDetails details,
//     String? audioPath,
//     String? musicId,
//   ) async {
//     onChangeRecordingEvent("start");
//     onChangeTimer(context, audioPath: audioPath, musicId: musicId);
//     onStartEffectRecording();
//   }

//   Future<void> onLongPressEnd(
//     BuildContext context,
//     String? audioPath,
//     musicId,
//   ) async {
//     printLog("My Trim path api pass the  $audioPath === $musicId");
//     onChangeRecordingEvent("stop");
//     onChangeTimer(context);
//     if (!context.mounted) return;
//     final videoPath = await onStopEffectRecording(context);
//     if (videoPath != null && context.mounted) {
//       onPreviewVideo(
//         context,
//         videoPath,
//         audioPath: audioPath,
//         musicId: musicId,
//       );
//     }
//   }

//   /// 🔄 Reset reel state after preview / back navigation
//   void resetReelState() {
//     // recording
//     timer?.cancel();
//     timer = null;
//     countTime = 0;
//     isRecording = "stop";

//     // video meta
//     videoTime = null;
//     videoImage = null;
//     isInitializeEffect = false;
//     isShowEffects = false;
//     selectedEffectIndex = 0;
//     isFlashOn = false;
//     isFrontCamera = false;

//     selectedDuration = 15;

//     notifyListeners();
//   }

//   //  >>>>> >>>>> >>>>>  Video Duration Method <<<<< <<<<< <<<<<

//   Future<void> onChangeTimer(
//     BuildContext context, {
//     String? audioPath,
//     String? musicId,
//   }) async {
//     if (isRecording == "start") {
//       timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
//         if (isRecording == "start" && countTime <= selectedDuration) {
//           countTime++;
//           notifyListeners();
//           if (countTime == selectedDuration) {
//             countTime = 0;
//             timer.cancel();
//             onChangeRecordingEvent("stop");
//             if (!context.mounted) return;
//             final videoPath = await onStopEffectRecording(context);

//             if (videoPath != null && context.mounted) {
//               // Pass the music path captured at press-start so the timer-based
//               // auto-stop applies the selected music, same as a manual release.
//               onPreviewVideo(
//                 context,
//                 videoPath,
//                 audioPath: audioPath ?? "",
//                 musicId: musicId ?? "0",
//               );
//             }
//           }
//         }
//       });
//     } else if (isRecording == "pause") {
//       timer?.cancel();
//       notifyListeners();
//     } else {
//       countTime = 0;
//       timer?.cancel();
//       onChangeRecordingEvent("stop");
//       notifyListeners();
//     }
//   }

//   Future<void> onChangeRecordingDuration(int index) async {
//     selectedDuration = recordingDurations[index];
//     notifyListeners();
//   }

//   Future<void> onChangeRecordingEvent(String type) async {
//     isRecording = type;
//     notifyListeners();
//   }

//   //  >>>>> >>>>> >>>>>  Preview Video Method <<<<< <<<<< <<<<<

//   Future<String?> onRemoveAudio(String videoPath) async {
//     final outputPath =
//         '${(await getTemporaryDirectory()).path}/RM_${DateTime.now().millisecondsSinceEpoch}.mp4';

//     final cmd = '-i "$videoPath" -c copy -an "$outputPath"';

//     final session = await FFmpegKit.execute(cmd);
//     final rc = await session.getReturnCode();

//     if (ReturnCode.isSuccess(rc)) {
//       printLog("Remove Audio Success => $outputPath");
//       return outputPath;
//     } else {
//       printLog("Remove Audio Failed => $rc");
//       return null;
//     }
//   }

//   Future<String?> onMergeAudioWithVideo(
//     String videoPath,
//     String audioPath,
//   ) async {
//     final outputPath =
//         '${(await getTemporaryDirectory()).path}/FV_${DateTime.now().millisecondsSinceEpoch}.mp4';

//     // Use -shortest so FFmpeg stops when the video ends, avoiding the need to
//     // read audio duration via AudioPlayer (which can return null on first call).
//     final cmd =
//         '-i "$videoPath" '
//         '-i "$audioPath" '
//         '-c:v copy '
//         '-c:a aac -b:a 128k '
//         '-map 0:v:0 -map 1:a:0 '
//         '-shortest '
//         '"$outputPath"';

//     final session = await FFmpegKit.execute(cmd);
//     final rc = await session.getReturnCode();

//     if (ReturnCode.isSuccess(rc)) {
//       printLog("Merge Success => $outputPath");
//       return outputPath;
//     } else {
//       printLog("Merge Failed => $rc");
//       return null;
//     }
//   }

//   Future<void> onPreviewVideo(
//     BuildContext context,
//     String videoPath, {
//     String? audioPath,
//     String? musicId,
//   }) async {
//     LoadingOverlay().show(context);

//     try {
//       /// Thumbnail
//       videoImage = await CustomThumbnail.onGet(videoPath);

//       /// Video duration
//       videoTime = (await CustomVideoTime.onGet(videoPath) ?? 0).toDouble();

//       /// =========================
//       /// 🎥 NO MUSIC SELECTED
//       /// =========================
//       final bool hasAudio =
//           audioPath != null &&
//           audioPath.isNotEmpty &&
//           File(audioPath).existsSync();

//       if (!hasAudio) {
//         if (!context.mounted) return;

//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             fullscreenDialog: true,
//             builder: (_) => PreviewReels(
//               filePath: videoPath,
//               musicId: musicId,
//               videoImageFile: videoImage,
//               fileType: 'video',
//             ),
//           ),
//         ).then((_) {
//           // Clear the selected effect when the user returns from preview so
//           // the effect list shows "None" as active on the next recording.
//           if (selectedEffectIndex != 0) {
//             onClearEffect(0);
//           }
//         });
//         return;
//       } else {
//         /// =========================
//         /// 🎵 MUSIC SELECTED
//         /// =========================
//         printLog("Using Trimmed Audio => $audioPath");
//         if (!context.mounted) return;

//         /// Ensure audio file exists
//         if (!File(audioPath).existsSync()) {
//           Utils.showSnackbar(context, "Music file not found", false);
//           return;
//         }

//         /// Remove original audio
//         final muteVideoPath = await onRemoveAudio(videoPath);
//         if (muteVideoPath == null) {
//           if (!context.mounted) return;
//           Utils.showSnackbar(context, "Audio remove failed", false);
//           return;
//         }

//         /// Merge audio + video
//         final mergedPath = await onMergeAudioWithVideo(
//           muteVideoPath,
//           audioPath,
//         );

//         if (mergedPath == null) {
//           if (!context.mounted) return;
//           Utils.showSnackbar(context, "Merge failed", false);
//           return;
//         }

//         if (!context.mounted) return;

//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             fullscreenDialog: true,
//             builder: (_) => PreviewReels(
//               filePath: mergedPath,
//               videoImageFile: videoImage,
//               musicId: musicId,
//               fileType: 'video',
//             ),
//           ),
//         ).then((_) {
//           // Clear the selected effect when the user returns from preview so
//           // the effect list shows "None" as active on the next recording.
//           if (selectedEffectIndex != 0) {
//             onClearEffect(0);
//           }
//         });
//       }
//     } catch (e, s) {
//       printLog("Preview error => $e");
//       printLog(s.toString());
//       if (context.mounted) {
//         Utils.showSnackbar(context, "Something went wrong", false);
//       }
//     } finally {
//       /// 🔥 GUARANTEED TO CLOSE
//       LoadingOverlay().hide();
//     }
//   }

//   Future<double?> onGetSoundTime(String audioPath) async {
//     final AudioPlayer tempPlayer = AudioPlayer();

//     try {
//       await tempPlayer.setSource(DeviceFileSource(audioPath));
//       final duration = await tempPlayer.getDuration();
//       await tempPlayer.dispose();
//       return duration?.inSeconds.toDouble();
//     } catch (e) {
//       await tempPlayer.dispose();
//       printLog("Get sound time error => $e");
//       return null;
//     }
//   }
// }

// class EffectModel {
//   final String effect; // deepar file path OR "None"
//   final String image; // preview image path OR "None"
//   final String name; // display name

//   const EffectModel({
//     required this.effect,
//     required this.image,
//     required this.name,
//   });
// }
