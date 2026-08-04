import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import '/model/successmodel.dart';
import '/model/uploadvideomodel.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '/utils/utils.dart';

class UploadShortProvider extends ChangeNotifier {
  /* Upload Reels */
  SuccessModel successModel = SuccessModel();
  UploadVideoModel uploadVideoModel = UploadVideoModel();
  bool uploadLoading = false, isSchedule = false;
  String scheduleValue = "0" /* 0 and 1 pass */;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  bool isSubscription = false;
  int isLike = 1;
  int isComment = 1;
  int isDownload = 0;

  Uint8List? pickedCoverBytes;
  Uint8List? videoBytes;
  String? videoName;

  /* Chunk Field */
  File? videoFile;
  File? pickedCoverFile;
  String? directory = '';
  String? videoFileName = "";
  double uploadProgress = 0;

  List<Map<String, dynamic>> collaborators = [];

  void addCollaborator(Map<String, dynamic> user) {
    if (collaborators.length >= 10) return;
    if (!collaborators.any((c) => c['id'] == user['id'])) {
      collaborators.add(user);
      notifyListeners();
    }
  }

  void removeCollaborator(int userId) {
    collaborators.removeWhere((c) => c['id'] == userId);
    notifyListeners();
  }

  void clearCollaborators() {
    collaborators.clear();
    notifyListeners();
  }

  String get collaboratorsJson {
    return jsonEncode(collaborators.map((c) => c['id']).toList());
  }

  void setSchedule(bool value) {
    isSchedule = value;
    scheduleValue = value ? "1" : "0";
    notifyListeners();
  }

  void toggleSubscription(bool value) {
    isSubscription = value;
    notifyListeners();
  }

  /* Date and Time */
  /// 📅 Pick Date
  void pickDate(DateTime? initialDate) {
    selectedDate = initialDate;
    notifyListeners();
  }

  /// ⏰ Pick Time
  void pickTime(TimeOfDay? initialTime) {
    selectedTime = initialTime;
    notifyListeners();
  }

  /// Upload only the video file (chunked) and return the new filename after successful upload.
  /// Does NOT call the final uploadShort API.
  Future<String?> uploadVideoOnly(File videoFile) async {
    const int chunkSize = 1 * 1024 * 1024; // 1 MB
    int fileLength = await videoFile.length();
    int totalChunks =
        (fileLength ~/ chunkSize) + (fileLength % chunkSize == 0 ? 0 : 1);
    int offset = 0;
    String? directory;
    String? videoFileName;

    for (int i = 0; offset < fileLength; i++) {
      int end = offset + chunkSize > fileLength
          ? fileLength
          : offset + chunkSize;
      Uint8List chunkBytes = await videoFile
          .openRead(offset, end)
          .fold(BytesBuilder(), (b, d) => b..add(d))
          .then((b) => b.takeBytes());

      try {
        final tempDir = await getTemporaryDirectory();
        File chunkFile = File("${tempDir.path}/chunk_$i.mp4")
          ..writeAsBytesSync(chunkBytes);

        final response = await ApiService().uploadVideoChunk(
          videoFile.path.split("/").last,
          i,
          totalChunks,
          "video_${DateTime.now().millisecondsSinceEpoch}.mp4",
          chunkFile,
          directory,
        );

        chunkFile.deleteSync();

        if (response.status == 206) {
          directory = response.result?.directory;
        } else if (response.status == 200) {
          videoFileName = response.result?.filePath;
          uploadProgress = 0;
          return videoFileName;
        }
        uploadProgress = ((i + 1) / totalChunks) * 100;
        notifyListeners();
      } catch (e) {
        debugPrint("Error uploading chunk: $e");
        uploadProgress = 0;
        return null;
      }
      offset = end;
    }
    return null;
  }

  /* ==============  Upload Reels  ============== */

  Future<void> processShortInChunks({
    dynamic videoFileOrBytes,
    title,
    File? portraitImage,
    musicId,
    isSchedule,
    scheduleAt,
    address,
    area,
    city,
    state,
    country,
    pincode,
    latitude,
    longitude,
    collaborators,
  }) async {
    const int chunkSize = 1 * 1024 * 1024; // 1 MB
    int fileLength;
    String? originalFileName;
    int offset = 0;

    if (kIsWeb) {
      // 👉 Web case (Uint8List)
      final Uint8List videoBytes = videoFileOrBytes;
      fileLength = videoBytes.length;
      originalFileName = "upload_video.mp4";
    } else {
      // 👉 Mobile case (File)
      final File videoFile = videoFileOrBytes;
      fileLength = await videoFile.length();
      originalFileName = videoFile.path.split("/").last;
    }

    int totalChunks =
        (fileLength ~/ chunkSize) + (fileLength % chunkSize == 0 ? 0 : 1);

    for (int i = 0; offset < fileLength; i++) {
      final int end = offset + chunkSize > fileLength
          ? fileLength
          : offset + chunkSize;

      Uint8List chunkBytes;

      if (kIsWeb) {
        // 👉 Extract chunk from Uint8List
        final Uint8List videoBytes = videoFileOrBytes;
        chunkBytes = videoBytes.sublist(offset, end);
      } else {
        // 👉 Extract chunk from File
        final File videoFile = videoFileOrBytes;
        chunkBytes = await videoFile
            .openRead(offset, end)
            .fold(BytesBuilder(), (b, d) => b..add(d))
            .then((b) => b.takeBytes());
      }

      try {
        // 🔥 Mobile → File create and upload
        final tempDir = await getTemporaryDirectory();
        final File chunkFile = File("${tempDir.path}/chunk_$i.mp4")
          ..writeAsBytesSync(chunkBytes);

        uploadVideoModel = await ApiService().uploadVideoChunk(
          originalFileName,
          i,
          totalChunks,
          originalFileName,
          chunkFile,
          directory,
        );

        // cleanup
        if (chunkFile.existsSync()) {
          chunkFile.deleteSync();
        }

        // 👉 Handle API response
        if (uploadVideoModel.status == 206) {
          directory = uploadVideoModel.result?.directory ?? "";
        } else if (uploadVideoModel.status == 200) {
          videoFileName = uploadVideoModel.result?.filePath ?? "";

          uploadShort(
            title,
            portraitImage,
            videoFileName,
            musicId,
            isSchedule,
            scheduleAt,
            address,
            area,
            city,
            state,
            country,
            pincode,
            latitude,
            longitude,
            collaborators,
          );

          uploadProgress = 0;
        }

        uploadProgress = ((i + 1) / totalChunks) * 100;
        notifyListeners();
      } catch (e) {
        uploadProgress = 0;
        setShortUploadLoading(false);
        printLog("Error uploading chunk $i: $e");
        break;
      }

      offset = end;
    }

    notifyListeners();
  }

  /* ================  Toogal Button ================ */

  void toggleLike(int value) {
    isLike = value;
    notifyListeners();
  }

  void toggleComment(int value) {
    isComment = value;
    notifyListeners();
  }

  void toggleDownload(int value) {
    isDownload = value;
    notifyListeners();
  }

  /* ================  Toogal Button ================ */

  Future<void> uploadShort(
    dynamic title,
    File? portraitImage,
    video,
    musicId,
    isSchedule,
    scheduleAt,
    address,
    area,
    city,
    state,
    country,
    pincode,
    latitude,
    longitude,
    String collaboratorsJson,
  ) async {
    setShortUploadLoading(true);
    successModel = await ApiService().uploadReel(
      title,
      portraitImage,
      video,
      musicId,
      isSchedule,
      scheduleAt,
      address,
      area,
      city,
      state,
      country,
      pincode,
      latitude,
      longitude,
      isLike,
      isComment,
      isSubscription == true ? "1" : "0",
      isDownload,
      collaboratorsJson,
    );
    setShortUploadLoading(false);
    notifyListeners();
  }

  void setShortUploadLoading(bool isSending) {
    uploadLoading = isSending;
    notifyListeners();
  }

  /* ==============  Upload Reels  ============== */

  void saveMedia(dynamic isVideo, file, image, {String? fileName}) async {
    videoFile = file;
    pickedCoverFile = image;

    notifyListeners();
  }

  void clearProvider() {
    /* Upload Reels */
    uploadVideoModel = UploadVideoModel();
    uploadLoading = false;

    pickedCoverBytes = null;
    videoBytes = null;
    videoName = "";

    /* Chunk Field */
    videoFile = null;
    directory = '';
    videoFileName = "";
    uploadProgress = 0;
    isSubscription = false;
    isLike = 1;
    isComment = 1;
    isDownload = 0;
    isSchedule = false;
    scheduleValue = "0" /* 0 and 1 pass */;
    selectedDate = null;
    selectedTime = null;
    collaborators.clear();
  }
}
