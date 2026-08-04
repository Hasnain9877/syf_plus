import 'dart:io';
import '/utils/utils.dart';
import 'package:video_player/video_player.dart';

class CustomVideoTime {
  static VideoPlayerController? _videoPlayerController;

  static Future<int?> onGet(String videoPath) async {
    try {
      _videoPlayerController = VideoPlayerController.file(File(videoPath));
      await _videoPlayerController?.initialize();
      if (_videoPlayerController!.value.isInitialized) {
        final videoTime = _videoPlayerController?.value.duration.inSeconds;
        printLog("Get Video Time => $videoTime");
        return videoTime;
      } else {
        printLog("Get Video Time Error => Video Not Initialize");
        return null;
      }
    } catch (e) {
      printLog("Get Video Time Error => $e");
      return null;
    }
  }
}
