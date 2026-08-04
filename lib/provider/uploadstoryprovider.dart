import 'dart:io';

import '/model/successmodel.dart';
import '/utils/utils.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class UploadStoryProvider extends ChangeNotifier {
  SuccessModel successModel = SuccessModel();
  bool uploadLoading = false;
  String? contentPickedType = "1";
  String storyDuration = "5"; // seconds: "5", "10", "15"
  String? selectedMusicId;
  String? selectedMusicTitle;
  int selectedMusicStartMs = 0;
  int selectedMusicEndMs = 0;

  void setMusic(String? id, String? title, {int startMs = 0, int endMs = 0}) {
    selectedMusicId = id;
    selectedMusicTitle = title;
    selectedMusicStartMs = startMs;
    selectedMusicEndMs = endMs;
    notifyListeners();
  }

  void setContent(dynamic contentType) {
    contentPickedType = contentType;
    imageFile = null;
    videoThum = "";
    notifyListeners();
  }

  Future<void> uploadStory(dynamic description, content, contentType) async {
    setUpload(true);
    successModel = await ApiService().uploadStoryResponse(
      description,
      content,
      contentType,
      duration: storyDuration,
      musicId: selectedMusicId,
      musicStartMs: selectedMusicStartMs,
      musicEndMs: selectedMusicEndMs,
    );
    setUpload(false);
  }

  void setUpload(dynamic isLoding) {
    uploadLoading = isLoding;
    notifyListeners();
  }

  File? imageFile;
  String? videoThum;

  Future imageVideoPickedData(BuildContext context) async {
    XFile? pickedImage;
    if (contentPickedType == "1") {
      pickedImage = await ImagePicker().pickImage(source: ImageSource.gallery);
    } else {
      pickedImage = await ImagePicker().pickVideo(source: ImageSource.gallery);
    }
    if (pickedImage != null) {
      if (contentPickedType == "2") {
        final tempDir = await getTemporaryDirectory();
        videoThum = await VideoThumbnail.thumbnailFile(
          video: pickedImage.path,
          thumbnailPath: tempDir.path,
          imageFormat: ImageFormat.JPEG,
          quality: 80,
        );
      }

      imageFile = File(pickedImage.path);
      printLog("$imageFile");
    }
    notifyListeners();
  }

  Future imageVideoCameraPickedData(BuildContext context) async {
    XFile? pickedImage;
    if (contentPickedType == "1") {
      pickedImage = await ImagePicker().pickImage(source: ImageSource.camera);
    } else {
      pickedImage = await ImagePicker().pickVideo(source: ImageSource.camera);
    }
    if (pickedImage != null) {
      if (contentPickedType == "2") {
        final tempDir = await getTemporaryDirectory();
        videoThum = await VideoThumbnail.thumbnailFile(
          video: pickedImage.path,
          thumbnailPath: tempDir.path,
          imageFormat: ImageFormat.JPEG,
          quality: 80,
        );
      }
      imageFile = File(pickedImage.path);
    }
    notifyListeners();
  }


  Future<void> applyCreatorCameraResult(String path, bool isVideo) async {
    contentPickedType = isVideo ? "2" : "1";
    imageFile = File(path);
    videoThum = "";
    if (isVideo) {
      final tempDir = await getTemporaryDirectory();
      videoThum = await VideoThumbnail.thumbnailFile(
        video: path,
        thumbnailPath: tempDir.path,
        imageFormat: ImageFormat.JPEG,
        quality: 85,
      );
    }
    notifyListeners();
  }

  void clearProvider() {
    successModel = SuccessModel();
    uploadLoading = false;
    contentPickedType = "1";
    storyDuration = "5";
    selectedMusicId = null;
    selectedMusicTitle = null;
    selectedMusicStartMs = 0;
    selectedMusicEndMs = 0;
    imageFile = null;
    videoThum = "";
  }
}
