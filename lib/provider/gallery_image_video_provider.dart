import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../model/successmodel.dart';
import '/model/picked_content_model.dart';
import '/model/postcontentuploadmodel.dart';
import '/model/uploadvideomodel.dart';
import '/utils/loadingoverlay.dart';
import '/utils/utils.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class GalleryImageVideoProvider extends ChangeNotifier {
  List<AssetEntity> images = [];

  String? imageFile;
  Uint8List? videoThum;
  SuccessModel successModel = SuccessModel();
  UploadVideoModel uploadVideoModel = UploadVideoModel();

  late AssetEntity selectedAsset;
  bool uploadLoading = false, isSending = false;
  /* Feed for */
  bool isMultiSelect = false;
  PostContentUploadModel postContentUploadModel = PostContentUploadModel();
  List<PickedMediaModel> mediaFiles = []; // List to store media files
  bool loading = false;

  /// 📷 Load gallery images
  Future<void> loadImages(String type) async {
    final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
      type: type == "reel" || type == "challenge" || type == "video"
          ? RequestType.video
          : type == "feed"
              ? RequestType.image
              : RequestType.common,
      hasAll: true,
    );

    /// 🔹 Check albums empty
    if (albums.isEmpty) {
      images = [];
      notifyListeners();
      return;
    }

    final List<AssetEntity> media = await albums.first.getAssetListPaged(
      page: 0,
      size: 5000,
    );

    images = media
      ..sort((a, b) {
        final aDate = a.createDateSecond ?? 0;
        final bDate = b.createDateSecond ?? 0;
        return bDate.compareTo(aDate);
      });

    if (type == "reel" || type == "challenge") {
      if (images.isNotEmpty) {
        await setAsset(images.first);
      }
    }

    notifyListeners();
  }

  /// 🎯 Set selected asset (image / video)
  String? selectedVideoThumb;

  Future<void> setAsset(AssetEntity asset) async {
    selectedAsset = asset;
    notifyListeners();
  }

  Future<bool> imageVideoCameraPickedData(
    BuildContext context,
    String contentPickedType,
  ) async {
    imageFile = "";
    videoThum = null;

    XFile? pickedFile;

    if (contentPickedType == "1") {
      pickedFile = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 60,
      );
    } else {
      pickedFile = await ImagePicker().pickVideo(source: ImageSource.camera);
    }

    // ❌ User cancelled
    if (pickedFile == null) return false;

    imageFile = pickedFile.path;

    // 🎥 Generate thumbnail for video
    if (contentPickedType == "2") {
      videoThum = await VideoThumbnail.thumbnailData(
        video: imageFile!,
        imageFormat: ImageFormat.JPEG,
        quality: 80,
      );
    }

    notifyListeners();
    return true; // ✅ success
  }

  /* ==================================== Challenge DATA STARTED ========================================== */
  /* Chunk Field */
  String? directory = '';
  String? videoFileName = "";
  double uploadProgress = 0;

  /* Chunk Process */
  Future<void> processShortInChunks({
    dynamic videoFileOrBytes,
    challengeId,
    pickedCoverImage,
  }) async {
    printLog("THis is my chunk");
    const int chunkSize = 1 * 1024 * 1024; // 1 MB
    int fileLength;
    int offset = 0;

    if (kIsWeb) {
      // 👉 Web case (Uint8List)
      final Uint8List videoBytes = videoFileOrBytes;
      fileLength = videoBytes.length;
    } else {
      // 👉 Mobile case (File)
      final File videoFile = videoFileOrBytes;
      fileLength = await videoFile.length();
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
        printLog("My Chunk FIled: ${chunkFile.path}");
        uploadVideoModel = await ApiService().participateVideoChunk(
          i,
          totalChunks,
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

          await uploadShort(challengeId, videoFileName, pickedCoverImage);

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

  Future<void> uploadShort(dynamic challengeId, video, image) async {
    setShortUploadLoading(true);
    successModel = await ApiService().participateVideo(
      challengeId,
      video,
      image,
    );
    setShortUploadLoading(false);
  }

  void setShortUploadLoading(bool isSending) {
    uploadLoading = isSending;
    notifyListeners();
  }
  /* ==================================== Challenge DATA ENDED ========================================== */

  /* ==================================== FEDD DATA STARTED ========================================== */

  Future<void> getFeedContentUpload(dynamic contentType, image, video) async {
    setLoading(true);
    postContentUploadModel = await ApiService().feedContentResponse(
      contentType,
      image,
      video,
    );
    setLoading(true);
  }

  void setLoading(dynamic isLoading) {
    loading = isLoading;
    notifyListeners();
  }

  /* Feed item selecte or not */

  /// remove a index wise
  void removeData(int index) {
    mediaFiles.removeAt(index);
    notifyListeners();
  }

  /// single/multiple image and video selected button
  void toggleMultiSelect() {
    isMultiSelect = !isMultiSelect;

    // Clear ONLY when switching to single mode
    if (!isMultiSelect) {
      mediaFiles.clear();
    }

    notifyListeners();
  }

  /// handel for multiple and single item store and remove
  Future<void> onAssetTap(AssetEntity asset, BuildContext context) async {
    // DO NOT clear here for multi select; camera captures are always preserved
    if (!isMultiSelect) {
      mediaFiles.removeWhere((e) => e.isCameraCapture != true);
    }

    await _uploadAsset(asset, context);
  }

  /// selected image and video file upload an api get a response this name pass the main feed upload api
  Future<void> _uploadAsset(AssetEntity asset, BuildContext context) async {
    final File? file = await asset.file;
    if (file == null) {
      return;
    }
    if (!context.mounted) return;
    LoadingOverlay().show(context);

    if (asset.type == AssetType.video) {
      final tempDir = await getTemporaryDirectory();
      final thumbPath = await VideoThumbnail.thumbnailFile(
        video: file.path,
        thumbnailPath: tempDir.path,
        imageFormat: ImageFormat.JPEG,
        quality: 80,
      );

      await getFeedContentUpload(
        "2",
        thumbPath != null ? File(thumbPath) : File(""),
        file,
      );
    } else {
      await getFeedContentUpload("1", file, File(""));
    }

    _handleApiResponse(asset.id);

    LoadingOverlay().hide();
    notifyListeners();
  }

  void _handleApiResponse(String id, {bool isCameraCapture = false}) {
    if (postContentUploadModel.status == 200) {
      mediaFiles.add(
        PickedMediaModel(
          assetId: id,
          contentType: postContentUploadModel.result?.contentType ?? "",
          image: postContentUploadModel.result?.image ?? "",
          videoName: postContentUploadModel.result?.video ?? "",
          imageContentUrl: postContentUploadModel.result?.imageUrl ?? "",
          videoContentUrl: postContentUploadModel.result?.videoUrl ?? "",
          isCameraCapture: isCameraCapture,
        ),
      );

      printLog("✅ Media Count => ${mediaFiles.length}");
    } else {
      printLog("❌ Upload Failed");
    }
  }

  Future<void> uploadCameraFileForFeed(
    BuildContext context,
    String contentType,
  ) async {
    if (imageFile == null || imageFile!.isEmpty) return;

    final file = File(imageFile!);
    if (!context.mounted) return;
    LoadingOverlay().show(context);

    if (contentType == "2") {
      final tempDir = await getTemporaryDirectory();
      final thumbPath = await VideoThumbnail.thumbnailFile(
        video: file.path,
        thumbnailPath: tempDir.path,
        imageFormat: ImageFormat.JPEG,
        quality: 80,
      );
      await getFeedContentUpload(
        "2",
        thumbPath != null ? File(thumbPath) : File(""),
        file,
      );
    } else {
      await getFeedContentUpload("1", file, File(""));
    }

    _handleApiResponse(imageFile!, isCameraCapture: true);
    LoadingOverlay().hide();
    notifyListeners();
  }

  bool isAssetSelected(String assetId) {
    return mediaFiles.any((e) => e.assetId == assetId);
  }

  int selectedIndex(String assetId) {
    return mediaFiles.indexWhere((e) => e.assetId == assetId) + 1;
  }

  void clearProvider() {
    images = [];
    images.clear();
    isMultiSelect = false;
    mediaFiles.clear();
    mediaFiles = [];
    loading = false;
    postContentUploadModel = PostContentUploadModel();

    isSending = false;
    imageFile = "";
    videoThum = Uint8List(0);
    selectedVideoThumb = "";
    directory = '';
    videoFileName = "";
    uploadProgress = 0;
  }
}
