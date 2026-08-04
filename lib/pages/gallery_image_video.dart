import 'dart:convert';
import 'dart:io';
import '../provider/video_challenge_details_provider.dart';
import '/model/picked_content_model.dart';
import '/pages/uploadfeed.dart';
import '/pages/create_text_story_page.dart';
import '/pages/uploadstorydata.dart';
import '/provider/gallery_image_video_provider.dart';
import '/reels/createreels.dart';
import '/reels/uploadshort.dart';
import '/utils/color.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/majesticons.dart';
import 'package:iconify_flutter/icons/teenyicons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import 'package:provider/provider.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:badges/badges.dart' as badges;

class GalleryImageVideo extends StatefulWidget {
  final String? uploadType, challengeId;
  final bool isForEdit;

  const GalleryImageVideo({
    super.key,
    required this.uploadType,
    this.challengeId,
    this.isForEdit = false,
  });

  @override
  State<GalleryImageVideo> createState() => _GalleryImageVideoState();
}

class _GalleryImageVideoState extends State<GalleryImageVideo> {
  late GalleryImageVideoProvider galleryImageVideoProvider;

  @override
  void initState() {
    super.initState();
    galleryImageVideoProvider = Provider.of<GalleryImageVideoProvider>(
      context,
      listen: false,
    );
    _requestPermissionAndLoad();
  }

  /// 🔐 Ask permission + load gallery
  Future<void> _requestPermissionAndLoad() async {
    final PermissionState permission =
        await PhotoManager.requestPermissionExtend();

    if (permission.isAuth || permission.isLimited) {
      await galleryImageVideoProvider.loadImages(widget.uploadType ?? "");
    } else {
      PhotoManager.openSetting();
    }
  }

  @override
  void dispose() {
    galleryImageVideoProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: AppBar(
        elevation: 5,
        backgroundColor: appbgcolor,
        surfaceTintColor: transparent,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: transparent,
          systemNavigationBarColor: transparent,
        ),
        centerTitle: false,
        titleSpacing: 0,
        leading: Navigator.canPop(context)
            ? InkWell(
                splashColor: transparent,
                focusColor: transparent,
                hoverColor: transparent,
                highlightColor: transparent,
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Icon(Icons.arrow_back, size: 20, color: white),
              )
            : null,
        title: MyText(
          text: widget.uploadType == "story"
              ? "add_to_story"
              : widget.uploadType == "feed"
              ? "add_to_feed"
              : widget.uploadType == "video"
              ? "Videos"
              : widget.uploadType == "challenge"
              ? "join_challenge"
              : "add_to_reel",
          multilanguage: true,
          fontsizeNormal: Dimens.textBig,
          fontstyle: FontStyle.normal,
          fontwaight: FontWeight.bold,
          textalign: TextAlign.center,
          color: white,
        ),
        actions: [
          if (widget.uploadType == "reel" || widget.uploadType == "feed" || widget.uploadType == "video")
            _nextButton(),
          if (widget.uploadType == "reel" || widget.uploadType == "feed" || widget.uploadType == "video")
            SizedBox(width: 10),
        ],
      ),
      body: Consumer<GalleryImageVideoProvider>(
        builder: (context, gale, child) {
          if (widget.uploadType == "reel") {
            return _buildReelData();
          } else if (widget.uploadType == "feed" || widget.uploadType == "video") {
            return _buildFeedData();
          } else if (widget.uploadType == "challenge") {
            return _buildJoinChallenge();
          } else {
            return _buildStoryImageVideo();
          }
        },
      ),
    );
  }

  Widget _nextButton() {
    return Consumer<GalleryImageVideoProvider>(
      builder: (context, gale, child) {
        if (galleryImageVideoProvider.isSending == true) {
          return SizedBox(
            height: 30,
            width: 30,
            child: Utils.pageLoader(context),
          );
        } else {
          return TextButton(
            onPressed: () {
              if (widget.uploadType == "reel") {
                onReelTapItemNavigate();
              } else {
                onFeedTapItemNavigate();
              }
            },
            child: MyText(
              text: "next",
              multilanguage: true,
              fontsizeNormal: Dimens.textBig,
              fontstyle: FontStyle.normal,
              fontwaight: FontWeight.bold,
              textalign: TextAlign.center,
              color: colorAccent,
            ),
          );
        }
      },
    );
  }

  Future<void> onReelTapItemNavigate() async {
    if (!mounted) return;

    final asset = galleryImageVideoProvider.selectedAsset;

    if (asset.type != AssetType.video) {
      printLog("❌ Selected asset is not a video");
      return;
    }

    final videoFile = await asset.file;
    if (videoFile == null || !videoFile.existsSync()) {
      printLog("❌ Video file not found");
      return;
    }

    final thumbData = await asset.thumbnailDataWithSize(
      const ThumbnailSize(400, 400),
    );
    if (thumbData == null) return;

    final dir = await getTemporaryDirectory();
    final thumbPath = '${dir.path}/${asset.id}.jpg';
    final thumbFile = File(thumbPath);
    await thumbFile.parent.create(recursive: true);
    await thumbFile.writeAsBytes(thumbData);

    if (!mounted) return;

    if (widget.isForEdit) {
      // Return both video and thumbnail to the edit screen
      final media = PickedMediaModel(
        assetId: '',
        image: thumbFile.path,
        videoName: '',
        videoContentUrl: videoFile.path,
        imageContentUrl: thumbFile.path,
        contentType: "2",
      );
      Navigator.pop(context, [media]);
    } else {
      // Normal flow: go to upload screen
      Utils.navigatePage(
        context,
        UploadShort(
          musicId: "",
          videoFile: videoFile,
          videoImageFile: thumbFile,
        ),
        "2",
      );
    }
  }

  /* Feed item navigate */
  Future<void> onFeedTapItemNavigate() async {
    if (widget.uploadType == 'video' && galleryImageVideoProvider.mediaFiles.any((media) => media.contentType != '2')) {
      Utils.displaySuccessMotionToast(context, 'info', 'Videos accepts video files only', false);
      return;
    }
    if (widget.uploadType == 'feed' && galleryImageVideoProvider.mediaFiles.any((media) => media.contentType != '1')) {
      Utils.displaySuccessMotionToast(context, 'info', 'Feeds accepts images only', false);
      return;
    }
    /* Json Formate pass the data */
    String? feedContentJson = '';
    List<PickedModel> feedContentList = [];

    feedContentList = galleryImageVideoProvider.mediaFiles.map((media) {
      return PickedModel(
        contentType: media.contentType ?? "",
        image: media.image ?? "",
        video: media.videoName ?? "",
      );
    }).toList();

    if (widget.isForEdit) {
      Navigator.pop(context, galleryImageVideoProvider.mediaFiles);
    } else {
      feedContentJson = jsonEncode(
        feedContentList.map((media) => media.toJson()).toList(),
      );

      printLog("My Json Formate data show the$feedContentJson");

      if (!mounted) return;

      if (galleryImageVideoProvider.mediaFiles.isEmpty) {
        Utils.displaySuccessMotionToast(
          context,
          "info",
          "Please Picked the image or video",
          false,
        );
      } else {
        Utils.navigatePage(
          context,
          UploadFeed(
            feedContentJson: feedContentJson,
            mediaFile: galleryImageVideoProvider.mediaFiles,
            uploadType: widget.uploadType ?? 'feed',
          ),
          "2",
        );
      }
    }
  }

  /* Reel video Picked Code */
  Widget _buildReelData() {
    return Column(
      crossAxisAlignment: .start,
      children: [
        // 🔥 PREVIEW
        galleryImageVideoProvider.images.isEmpty
            ? const SizedBox.shrink()
            : AssetEntityImage(
                galleryImageVideoProvider.selectedAsset,
                height: MediaQuery.sizeOf(context).height * 0.4,
                width: MediaQuery.sizeOf(context).width,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
                isOriginal: true,
              ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: MyText(
            color: white,
            multilanguage: true,
            text: "recents",
            textalign: TextAlign.left,
            fontsizeNormal: Dimens.textBig,
            maxline: 1,
            fontwaight: FontWeight.w600,
            overflow: TextOverflow.ellipsis,
            fontstyle: FontStyle.normal,
          ),
        ),
        /* Galley video list */
        Expanded(child: galleyVideoList()),
        SizedBox(height: 20),
      ],
    );
  }

  Widget galleyVideoList() {
    return ResponsiveGridList(
      minItemWidth: 150,
      minItemsPerRow: 3,
      verticalGridMargin: 0,
      horizontalGridMargin: 0,
      horizontalGridSpacing: 2,
      verticalGridSpacing: 2,
      maxItemsPerRow: Utils.crossAxisCount(context),
      listViewBuilderOptions: ListViewBuilderOptions(
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
      ),
      children: List.generate(galleryImageVideoProvider.images.length + 1, (
        index,
      ) {
        if (index == 0) {
          return InkWell(
            onTap: () {
              if (Utils.checkLoginUser(context)) {
                Utils.navigatePage(context, CreateReels(), "2");
              }
            },
            child: Container(
              height: 200,
              padding: const EdgeInsets.all(30),
              decoration: const BoxDecoration(color: black),
              child: const Iconify(Majesticons.camera, size: 20, color: white),
            ),
          );
        }
        final assets = galleryImageVideoProvider.images[index - 1];
        return SafeArea(
          child: Stack(
            children: [
              InkWell(
                splashColor: transparent,
                focusColor: transparent,
                highlightColor: transparent,
                hoverColor: transparent,
                onTap: () {
                  if (widget.uploadType == 'video' && assets.type != AssetType.video) {
                    Utils.displaySuccessMotionToast(context, 'info', 'Please select a video', false);
                    return;
                  }
                  galleryImageVideoProvider.setAsset(assets);
                },
                child: AssetEntityImage(
                  assets,
                  height: 150,
                  width: MediaQuery.sizeOf(context).width,
                  fit: BoxFit.cover,
                  isOriginal: false,
                ),
              ),

              /* Video show is play icon */
              if (assets.type == AssetType.video)
                Positioned(
                  bottom: 0,
                  left: 10,
                  child: MyText(
                    color: white,
                    multilanguage: false,
                    text: Utils.formatHourSecond(
                      assets.videoDuration.toString(),
                    ),
                    textalign: TextAlign.left,
                    fontsizeNormal: Dimens.textTitle,
                    maxline: 1,
                    fontwaight: FontWeight.w600,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  /* ================== END ================== */
  /* ================== Join Challenge Page ================== */
  Widget _buildJoinChallenge() {
    return Column(
      crossAxisAlignment: .start,
      mainAxisAlignment: .start,
      spacing: 14,
      children: [
        /* Select image */
        // 🔥 PREVIEW
        galleryImageVideoProvider.images.isEmpty
            ? const SizedBox.shrink()
            : AssetEntityImage(
                galleryImageVideoProvider.selectedAsset,
                height: MediaQuery.sizeOf(context).height * 0.4,
                width: MediaQuery.sizeOf(context).width,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
                isOriginal: true,
              ),
        /* Galley video list */
        Expanded(
          child: ResponsiveGridList(
            minItemWidth: 150,
            minItemsPerRow: 3,
            verticalGridMargin: 0,
            horizontalGridMargin: 14,
            horizontalGridSpacing: 2,
            verticalGridSpacing: 2,
            maxItemsPerRow: Utils.crossAxisCount(context),
            listViewBuilderOptions: ListViewBuilderOptions(
              shrinkWrap: true,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
            ),
            children: List.generate(galleryImageVideoProvider.images.length, (
              index,
            ) {
              final assets = galleryImageVideoProvider.images[index];
              return SafeArea(
                child: Stack(
                  children: [
                    InkWell(
                      splashColor: transparent,
                      focusColor: transparent,
                      highlightColor: transparent,
                      hoverColor: transparent,
                      onTap: () {
                        galleryImageVideoProvider.setAsset(assets);
                      },
                      child: AssetEntityImage(
                        assets,
                        height: 150,
                        width: MediaQuery.sizeOf(context).width,
                        fit: BoxFit.cover,
                        isOriginal: false,
                      ),
                    ),

                    /* Video show is play icon */
                    if (assets.type == AssetType.video)
                      Positioned(
                        bottom: 0,
                        left: 10,
                        child: MyText(
                          color: white,
                          multilanguage: false,
                          text: Utils.formatHourSecond(
                            assets.videoDuration.toString(),
                          ),
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textTitle,
                          maxline: 1,
                          fontwaight: FontWeight.w600,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
        ),
        /* Button show */
        InkWell(
          focusColor: transparent,
          highlightColor: transparent,
          hoverColor: transparent,
          splashColor: transparent,
          onTap: () {
            if (!galleryImageVideoProvider.uploadLoading) {
              getChallengeContentUpload();
            }
          },
          child: AnimatedContainer(
            padding: const EdgeInsets.all(14),
            alignment: Alignment.center,
            margin: EdgeInsets.all(14),
            duration: Duration(milliseconds: 400),
            decoration: BoxDecoration(
              color: colorPrimary,
              borderRadius: BorderRadius.circular(10),
              shape: BoxShape.rectangle,
            ),
            child: (galleryImageVideoProvider.uploadLoading)
                ? Row(
                    spacing: 10,
                    mainAxisAlignment: .center,
                    crossAxisAlignment: .center,
                    children: [
                      CircularProgressIndicator(
                        color: white,
                        value: galleryImageVideoProvider.uploadProgress / 100,
                        strokeWidth: 3.0,
                        backgroundColor: lightgray,
                      ),
                      MyText(
                        color: white,
                        text:
                            "${galleryImageVideoProvider.uploadProgress.toStringAsFixed(0)}%",
                        textalign: TextAlign.center,
                        fontsizeNormal: Dimens.textBig,
                        maxline: 1,
                        multilanguage: false,
                        fontwaight: FontWeight.bold,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ],
                  )
                : MyText(
                    text: 'upload',
                    multilanguage: true,
                    color: white,
                    fontsizeNormal: Dimens.textMedium,
                    fontwaight: FontWeight.w500,
                  ),
          ),
        ),
      ],
    );
  }

  /* Api Call */
  Future<void> getChallengeContentUpload() async {
    final pro = Provider.of<VideoChallengeDetailsProvider>(
      context,
      listen: false,
    );
    final asset = galleryImageVideoProvider.selectedAsset;

    /// ✅ Ensure video asset
    if (asset.type != AssetType.video) {
      printLog("❌ Selected asset is not a video");
      return;
    }

    /// 🎥 Get video file
    final videoFile = await asset.file;
    if (videoFile == null || !videoFile.existsSync()) {
      printLog("❌ Video file not found");
      return;
    }
    final thumbData = await asset.thumbnailDataWithSize(
      const ThumbnailSize(400, 400),
    );
    if (thumbData != null) {
      final dir = await getTemporaryDirectory();
      final thumbFile = File('${dir.path}/${asset.id}.jpg');
      await thumbFile.writeAsBytes(thumbData);

      printLog("My Filed Type is $videoFile");
      printLog("My Filed Type is ${await asset.file}");
      galleryImageVideoProvider.setShortUploadLoading(true);

      try {
        await galleryImageVideoProvider.processShortInChunks(
          challengeId: widget.challengeId ?? "",
          videoFileOrBytes: videoFile,
          pickedCoverImage: thumbFile,
        );
        galleryImageVideoProvider.setShortUploadLoading(false);
        if (!mounted) return;
        if (galleryImageVideoProvider.successModel.status == 200) {
          Utils.displaySuccessMotionToast(
            context,
            "success",
            galleryImageVideoProvider.successModel.message ?? "",
            false,
          );
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
          await pro.getFollow(widget.challengeId ?? "", 1);
        } else {
          Utils.displaySuccessMotionToast(
            context,
            "error",
            galleryImageVideoProvider.successModel.message ?? "",
            false,
          );
        }
      } catch (e) {
        if (!mounted) return;
        galleryImageVideoProvider.setShortUploadLoading(false);
        printLog("getChallengeContentUpload Error ====> $e");
        Utils.displaySuccessMotionToast(
          context,
          "error",
          galleryImageVideoProvider.successModel.message ?? "",
          false,
        );
      }
    }
  }

  /* ================== Join Challenge Page ================== */

  /* ================== Feed Ui create ========================== */
  Widget _buildFeedData() {
    return Column(
      crossAxisAlignment: .start,
      mainAxisAlignment: .start,
      spacing: 10,
      children: [
        _buildSelectedMediaList(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            crossAxisAlignment: .center,
            mainAxisAlignment: .spaceBetween,
            spacing: 20,
            children: [
              Expanded(
                child: MyText(
                  color: white,
                  multilanguage: true,
                  text: "recents",
                  textalign: TextAlign.left,
                  fontsizeNormal: Dimens.textBig,
                  maxline: 1,
                  fontwaight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
              ),
              InkWell(
                splashColor: transparent,
                focusColor: transparent,
                highlightColor: transparent,
                hoverColor: transparent,
                onTap: () {
                  galleryImageVideoProvider.toggleMultiSelect();
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: blackFeed,
                    shape: BoxShape.circle,
                  ),
                  child: badges.Badge(
                    badgeAnimation: badges.BadgeAnimation.fade(
                      curve: Curves.bounceInOut,
                      animationDuration: Duration(milliseconds: 400),
                    ),
                    position: badges.BadgePosition.topEnd(top: -5),
                    showBadge: galleryImageVideoProvider.isMultiSelect
                        ? true
                        : false,
                    child: const Iconify(
                      Teenyicons.layers_subtract_solid,
                      size: 20,
                      color: white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _buildFeedImageVideo()),
      ],
    );
  }

  Widget _buildSelectedMediaList() {
    if (galleryImageVideoProvider.mediaFiles.isEmpty) {
      return const SizedBox.shrink();
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const AlwaysScrollableScrollPhysics(),
      child: Row(
        crossAxisAlignment: .start,
        mainAxisAlignment: .start,
        spacing: 10,
        children: List.generate(galleryImageVideoProvider.mediaFiles.length, (
          index,
        ) {
          final asset = galleryImageVideoProvider.mediaFiles[index];

          return Stack(
            children: [
              /// Thumbnail
              MyNetworkImage(
                imagePath: asset.imageContentUrl ?? "",
                width: 150,
                height: 150,
                radius: 10,
                fit: BoxFit.cover,
              ),

              /// 🎥 Video icon
              if (asset.contentType == "2")
                const Positioned(
                  bottom: 6,
                  left: 6,
                  child: Icon(Icons.videocam, size: 18, color: white),
                ),

              /// ❌ Remove button
              Positioned(
                top: 4,
                right: 4,
                child: InkWell(
                  onTap: () {
                    galleryImageVideoProvider.removeData(index);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 16, color: white),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildFeedImageVideo() {
    return ResponsiveGridList(
      minItemWidth: 120,
      minItemsPerRow: 3,
      verticalGridMargin: 0,
      horizontalGridMargin: 0,
      horizontalGridSpacing: 2,
      verticalGridSpacing: 2,
      maxItemsPerRow: Utils.crossAxisCount(context),
      listViewBuilderOptions: ListViewBuilderOptions(
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
      ),
      children: List.generate(galleryImageVideoProvider.images.length + 1, (
        index,
      ) {
        /// 📷 Camera tile
        if (index == 0) {
          return InkWell(
            onTap: () {
              showFeedCameraBottomSheet();
            },
            child: Container(
              height: 200,
              padding: const EdgeInsets.all(30),
              decoration: const BoxDecoration(color: black),
              child: const Iconify(Majesticons.camera, size: 20, color: white),
            ),
          );
        }

        final assets = galleryImageVideoProvider.images[index - 1];
        final isSelected = galleryImageVideoProvider.isAssetSelected(assets.id);

        return Stack(
          children: [
            /// Asset image/video
            InkWell(
              splashColor: transparent,
              highlightColor: transparent,
              onTap: () {
                if (widget.uploadType == 'feed' && assets.type != AssetType.image) {
                  Utils.displaySuccessMotionToast(context, 'info', 'Please select an image', false);
                  return;
                }
                if (widget.uploadType == 'video' && assets.type != AssetType.video) {
                  Utils.displaySuccessMotionToast(context, 'info', 'Please select a video', false);
                  return;
                }
                galleryImageVideoProvider.onAssetTap(assets, context);
              },
              child: AssetEntityImage(
                assets,
                height: 200,
                width: MediaQuery.sizeOf(context).width,
                fit: BoxFit.cover,
                isOriginal: false,
              ),
            ),

            /// 🔘 Multi-select indicator (UI only)
            if (galleryImageVideoProvider.isMultiSelect)
              Positioned(
                top: 4,
                right: 4,
                child: InkWell(
                  splashColor: transparent,
                  focusColor: transparent,
                  highlightColor: transparent,
                  hoverColor: transparent,
                  onTap: () {
                    galleryImageVideoProvider.removeData(index);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: (isSelected) ? colorPrimary : transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: .6,
                        color: white,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: MyText(
                      text:
                          "${galleryImageVideoProvider.selectedIndex(assets.id)}",
                      color: white,
                      fontsizeNormal: Dimens.textSmall,
                      fontwaight: FontWeight.w800,
                      fontstyle: FontStyle.normal,
                    ),
                  ),
                ),
              ),

            /// ⏱ Video duration
            if (assets.type == AssetType.video)
              Positioned(
                bottom: 6,
                left: 10,
                child: MyText(
                  color: white,
                  multilanguage: false,
                  text: Utils.formatHourSecond(assets.videoDuration.toString()),
                  fontsizeNormal: Dimens.textTitle,
                  fontwaight: FontWeight.w600,
                ),
              ),
          ],
        );
      }),
    );
  }
  /* ================== Feed Ui create ========================== */

  /* Stroy Image Video list  */
  Widget _buildStoryImageVideo() {
    return ResponsiveGridList(
      minItemWidth: 120,
      minItemsPerRow: 3,
      verticalGridMargin: 0,
      horizontalGridMargin: 0,
      horizontalGridSpacing: 2,
      verticalGridSpacing: 2,
      maxItemsPerRow: Utils.crossAxisCount(context),
      listViewBuilderOptions: ListViewBuilderOptions(
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
      ),
      children: List.generate(galleryImageVideoProvider.images.length + 2, (
        index,
      ) {
        if (index == 0) {
          return InkWell(
            onTap: () {
              showCustomBottomSheet();
            },
            child: Container(
              height: 200,
              padding: const EdgeInsets.all(30),
              decoration: const BoxDecoration(color: black),
              child: const Iconify(Majesticons.camera, size: 20, color: white),
            ),
          );
        }
        if (index == 1) {
          return InkWell(
            onTap: () {
              Utils.navigatePage(context, const CreateTextStoryPage(), "2");
            },
            child: Container(
              height: 200,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [gradient1, gradient3],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: .center,
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  const Icon(Icons.text_fields, color: white, size: 28),
                  MyText(
                    text: "Aa",
                    multilanguage: false,
                    color: white,
                    fontsizeNormal: Dimens.textTitle,
                    fontwaight: FontWeight.w700,
                    fontstyle: FontStyle.normal,
                  ),
                  MyText(
                    text: "Text",
                    multilanguage: false,
                    color: white.withValues(alpha: 0.8),
                    fontsizeNormal: Dimens.textSmall,
                    fontwaight: FontWeight.w500,
                    fontstyle: FontStyle.normal,
                  ),
                ],
              ),
            ),
          );
        }
        final assets = galleryImageVideoProvider.images[index - 2];
        return Stack(
          children: [
            InkWell(
              splashColor: transparent,
              focusColor: transparent,
              highlightColor: transparent,
              hoverColor: transparent,
              onTap: () async {
                Uint8List? thumbData;
                String assetType = assets.type == AssetType.image ? "1" : "2";
                final file = await assets.file;
                // Get thumbnail (for both image & video)
                thumbData = await assets.thumbnailDataWithSize(
                  const ThumbnailSize(300, 300),
                );

                if (!mounted) return;
                Utils.navigatePage(
                  context,
                  UploadStoryData(
                    imageVideoPath: file?.path ?? "",
                    imageVideoType: assetType,
                    videoThum: thumbData ?? Uint8List(0),
                  ),
                  "2",
                );
              },
              child: AssetEntityImage(
                assets,
                height: 200,
                width: MediaQuery.sizeOf(context).width,
                fit: BoxFit.cover,
                isOriginal: false,
              ),
            ),

            /* Video show is play icon */
            if (assets.type == AssetType.video)
              Positioned(
                bottom: 0,
                left: 10,
                child: MyText(
                  color: white,
                  multilanguage: false,
                  text: Utils.formatHourSecond(assets.videoDuration.toString()),
                  textalign: TextAlign.left,
                  fontsizeNormal: Dimens.textTitle,
                  maxline: 1,
                  fontwaight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
              ),
          ],
        );
      }),
    );
  }

  /* camera image and video picked code only for feed */
  void showFeedCameraBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: colorPrimaryDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        return Consumer<GalleryImageVideoProvider>(
          builder: (sheetContext, provider, child) {
            return Wrap(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: .start,
                    crossAxisAlignment: .center,
                    children: [
                      MyText(
                        color: white,
                        multilanguage: true,
                        text: "camera",
                        textalign: TextAlign.left,
                        fontsizeNormal: Dimens.textBig,
                        maxline: 1,
                        fontwaight: FontWeight.w600,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                      if (widget.uploadType != 'video')
                      ListTile(
                        leading: const Icon(Icons.camera, color: white),
                        title: MyText(
                          color: white,
                          multilanguage: true,
                          text: "takeaphoto",
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textTitle,
                          maxline: 1,
                          fontwaight: FontWeight.w500,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                        onTap: () async {
                          final success = await provider
                              .imageVideoCameraPickedData(sheetContext, "1");
                          if (!success) return;
                          if (!sheetContext.mounted) return;
                          Navigator.pop(sheetContext);
                          WidgetsBinding.instance.addPostFrameCallback((
                            _,
                          ) async {
                            if (!mounted) return;
                            await provider.uploadCameraFileForFeed(
                              context,
                              "1",
                            );
                          });
                        },
                      ),
                      if (widget.uploadType == 'video')
                      ListTile(
                        leading: const Icon(
                          Icons.video_call_outlined,
                          color: white,
                        ),
                        title: MyText(
                          color: white,
                          multilanguage: true,
                          text: "takeavideo",
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textTitle,
                          maxline: 1,
                          fontwaight: FontWeight.w500,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                        onTap: () async {
                          final success = await provider
                              .imageVideoCameraPickedData(sheetContext, "2");
                          if (!success) return;
                          if (!sheetContext.mounted) return;
                          Navigator.pop(sheetContext);
                          WidgetsBinding.instance.addPostFrameCallback((
                            _,
                          ) async {
                            if (!mounted) return;
                            await provider.uploadCameraFileForFeed(
                              context,
                              "2",
                            );
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /* camera image and video pickde code only for story */
  void showCustomBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: colorPrimaryDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Consumer<GalleryImageVideoProvider>(
          builder: (context, galleryImageVideoProvider, child) {
            return Wrap(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: .start,
                    crossAxisAlignment: .center,
                    children: [
                      MyText(
                        color: white,
                        multilanguage: true,
                        text: "selectimage",
                        textalign: TextAlign.left,
                        fontsizeNormal: Dimens.textBig,
                        maxline: 1,
                        fontwaight: FontWeight.w600,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                      ListTile(
                        leading: const Icon(Icons.camera, color: white),
                        title: MyText(
                          color: white,
                          multilanguage: true,
                          text: "takeaphoto",
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textTitle,
                          maxline: 1,
                          fontwaight: FontWeight.w500,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                        onTap: () async {
                          final success = await galleryImageVideoProvider
                              .imageVideoCameraPickedData(context, "1");

                          if (!success) return;
                          if (!context.mounted) return;
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => UploadStoryData(
                                  imageVideoPath:
                                      galleryImageVideoProvider.imageFile ?? "",
                                  imageVideoType: "1",
                                  videoThum: Uint8List(0),
                                ),
                              ),
                            );
                          });
                        },
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.video_call_outlined,
                          color: white,
                        ),
                        title: MyText(
                          color: white,
                          multilanguage: true,
                          text: "takeavideo",
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textTitle,
                          maxline: 1,
                          fontwaight: FontWeight.w500,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                        onTap: () async {
                          final success = await galleryImageVideoProvider
                              .imageVideoCameraPickedData(context, "2");

                          if (!success) return;
                          if (!context.mounted) return;
                          if (!context.mounted) return;
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                          // ✅ WAIT FOR NEXT FRAME
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => UploadStoryData(
                                  imageVideoPath:
                                      galleryImageVideoProvider.imageFile ?? "",
                                  imageVideoType: "2",
                                  videoThum:
                                      galleryImageVideoProvider.videoThum ??
                                      Uint8List(0),
                                ),
                              ),
                            );
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
