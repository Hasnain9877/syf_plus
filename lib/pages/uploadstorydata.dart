import 'dart:io';
import 'dart:typed_data';

import '../creator_camera/creator_camera_page.dart';
import '../creator_camera/creator_camera_result.dart';

import 'package:dotted_border/dotted_border.dart';
import '../pages/bottombar.dart';
import '../utils/constant.dart';
import '../reels/music_bottomsheet_open.dart';
import '../reels/music_bottomsheet_open_provider.dart';
import '/provider/uploadstoryprovider.dart';
import '/utils/color.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/myimage.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/uil.dart';
import 'package:provider/provider.dart';

class UploadStoryData extends StatefulWidget {
  final String? imageVideoType, imageVideoPath;
  final Uint8List videoThum;
  const UploadStoryData({
    super.key,
    required this.imageVideoPath,
    required this.imageVideoType,
    required this.videoThum,
  });

  @override
  State<UploadStoryData> createState() => _UploadStoryDataState();
}

class _UploadStoryDataState extends State<UploadStoryData> {
  UploadStoryProvider uploadStoryProvider = UploadStoryProvider();
  TextEditingController descController = TextEditingController();

  @override
  void initState() {
    super.initState();
    uploadStoryProvider = Provider.of<UploadStoryProvider>(
      context,
      listen: false,
    );
  }

  @override
  void dispose() {
    descController.dispose();
    uploadStoryProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        backgroundColor: transparent,
        // appBar: Utils.myAppBarWithBack(context, "upload_story", true),
        bottomNavigationBar: BottomAppBar(
          color: transparent,
          /* Upload Button */
          child: uploadButton(),
        ),
        body: Consumer<UploadStoryProvider>(
          builder: (context, uploadStoryProvider, child) {
            return buildStoryUI();
          },
        ),
      ),
    );
  }

  /* New Stroy Picked Code */

  Widget buildStoryUI() {
    return Stack(
      alignment: Alignment.center,
      children: [
        if (widget.imageVideoType == "1")
          Image.file(
            File(widget.imageVideoPath ?? ""),
            height: MediaQuery.sizeOf(context).height,
            width: MediaQuery.sizeOf(context).width,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.high,
          )
        else
          Image.memory(
            widget.videoThum,
            height: MediaQuery.sizeOf(context).height,
            width: MediaQuery.sizeOf(context).width,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.high,
          ),
        /* Video play button */
        if (widget.imageVideoType == "2")
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: black.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
            child: const Iconify(Uil.play, color: white, size: 30),
          ),

        /* Back button */
        Positioned(
          top: 0,
          left: 10,
          child: SafeArea(
            bottom: false,
            child: InkWell(
              splashColor: transparent,
              focusColor: transparent,
              hoverColor: transparent,
              highlightColor: transparent,
              onTap: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
              child: Container(
                height: 30,
                width: 30,
                alignment: Alignment.center,
                padding: const EdgeInsets.fromLTRB(1, 2, 4, 2),
                decoration: BoxDecoration(
                  color: black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 20,
                  color: white,
                ),
              ),
            ),
          ),
        ),

        /* Shadow */
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: AnimatedContainer(
            height: 200,
            duration: Duration(milliseconds: 500),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  transparent.withValues(alpha: 0),
                  transparent.withValues(alpha: 1),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                tileMode: TileMode.mirror,
              ),
            ),
          ),
        ),

        Positioned(
          top: 60,
          right: 12,
          child: Consumer<MusicBottomsheetOpenProvider>(
            builder: (context, music, _) => InkWell(
              onTap: () async {
                await showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const MusicBottomsheetOpen(),
                );
                if (!mounted) return;
                uploadStoryProvider.setMusic(music.selectMusicId, music.selectMusicTitle, startMs: (music.audioStartSec * 1000).round(), endMs: ((music.audioStartSec + music.clipLength) * 1000).round());
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.music_note, color: Colors.white, size: 18),
                    const SizedBox(width: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 150),
                      child: Text(
                        music.hasSelectedMusic ? (music.selectMusicTitle ?? 'Sound') : 'Add music',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        /* TextFiled show */
        Positioned(
          bottom: 10,
          left: 10,
          right: 10,
          child: TextFormField(
            textAlign: TextAlign.left,
            obscureText: false,
            keyboardType: TextInputType.multiline,
            minLines: 1,
            maxLines: 2,
            controller: descController,
            textInputAction: TextInputAction.newline,
            cursorColor: white,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontStyle: FontStyle.normal,
              color: white,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              isCollapsed: true,
              isDense: true,
              contentPadding: EdgeInsets.zero,
              hintText: Locales.string(context, "enteryourpostdiscription"),
              hintStyle: GoogleFonts.inter(
                fontSize: 14,
                fontStyle: FontStyle.normal,
                color: white,
                fontWeight: FontWeight.w500,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  /* Image and Video Picked Data */

  Widget imageVideoPickedData() {
    return Container(
      width: MediaQuery.sizeOf(context).width,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: BoxDecoration(
        color: blackTransparent,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colorPrimary.withValues(alpha: 0.2),
            blurRadius: 8,
            blurStyle: BlurStyle.outer,
            offset: Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Positioned(
                bottom: 0,
                child: Container(
                  height: 2,
                  width: MediaQuery.sizeOf(context).width,
                  color: gray,
                ),
              ),
              Row(
                children: [
                  _buildTabItem(
                    context: context,
                    icon: FontAwesomeIcons.image,
                    label: "image",
                    value: "1",
                  ),
                  SizedBox(width: 20),
                  _buildTabItem(
                    context: context,
                    icon: FontAwesomeIcons.video,
                    label: "video",
                    value: "2",
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: DottedBorder(
              options: RectDottedBorderOptions(
                dashPattern: const [3, 3],
                color: colorPrimary,
              ),
              child: InkWell(
                onTap: () {
                  showCustomBottomSheet(context);
                },
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                  height: 135,
                  width: MediaQuery.sizeOf(context).width,
                  decoration: BoxDecoration(
                    color: blackTransparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: .center,
                    spacing: 20,
                    crossAxisAlignment: .center,
                    children: [
                      MyImage(
                        width: 50,
                        height: 45,
                        imagePath: "upload_icon.png",
                        fit: BoxFit.fill,
                      ),
                      MyText(
                        color: white,
                        multilanguage: true,
                        text: uploadStoryProvider.contentPickedType == "1"
                            ? "upload_image"
                            : "upload_videos",
                        textalign: TextAlign.left,
                        fontsizeNormal: Dimens.textBig,
                        maxline: 1,
                        fontwaight: FontWeight.w600,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          /* Content show */
          (uploadStoryProvider.imageFile != null ||
                  (uploadStoryProvider.videoThum ?? "").isNotEmpty)
              ? const SizedBox(height: 20)
              : const SizedBox.shrink(),
          buildSelectedContent(),
        ],
      ),
    );
  }

  Widget _buildTabItem({
    required BuildContext context,
    required dynamic icon,
    required String label,
    required String value,
  }) {
    bool isSelected = uploadStoryProvider.contentPickedType == value;

    return InkWell(
      onTap: () {
        uploadStoryProvider.setContent(value);
      },
      child: Container(
        padding: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? colorPrimary : transparent,
              width: 2,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FaIcon(icon, color: isSelected ? colorPrimary : white, size: 16),
            const SizedBox(width: 12),
            MyText(
              color: isSelected ? colorPrimary : white,
              multilanguage: true,
              text: label,
              textalign: TextAlign.left,
              fontsizeNormal: Dimens.textBig,
              maxline: 1,
              fontwaight: FontWeight.w600,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSelectedContent() {
    if (uploadStoryProvider.imageFile != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: DottedBorder(
          options: RectDottedBorderOptions(
            dashPattern: const [3, 3],
            color: colorPrimary,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 120,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  image: DecorationImage(
                    image: (uploadStoryProvider.contentPickedType ?? "") == "1"
                        ? FileImage(uploadStoryProvider.imageFile ?? File(""))
                        : FileImage(File(uploadStoryProvider.videoThum ?? "")),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              ((uploadStoryProvider.contentPickedType ?? "") == "2")
                  ? FaIcon(FontAwesomeIcons.play, color: white, size: 35)
                  : const SizedBox.shrink(),
            ],
          ),
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  void showCustomBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: colorPrimaryDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Consumer<UploadStoryProvider>(
          builder: (context, uploadStoryProvider, child) {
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
                      uploadStoryProvider.contentPickedType == "1"
                          ? Column(
                              children: [
                                ListTile(
                                  leading: const Icon(
                                    Icons.photo_library,
                                    color: white,
                                  ),
                                  title: MyText(
                                    color: white,
                                    multilanguage: true,
                                    text: "gallery",
                                    textalign: TextAlign.left,
                                    fontsizeNormal: Dimens.textTitle,
                                    maxline: 1,
                                    fontwaight: FontWeight.w500,
                                    overflow: TextOverflow.ellipsis,
                                    fontstyle: FontStyle.normal,
                                  ),
                                  onTap: () {
                                    if (Navigator.canPop(context)) {
                                      Navigator.pop(context);
                                    }

                                    uploadStoryProvider.imageVideoPickedData(
                                      context,
                                    );
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.camera,
                                    color: white,
                                  ),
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
                                  onTap: () {
                                    if (Navigator.canPop(context)) {
                                      Navigator.pop(context);
                                    }

                                    _openProfessionalStoryCamera(
                                      uploadStoryProvider,
                                      CreatorCaptureMode.photo,
                                    );
                                  },
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                ListTile(
                                  leading: const Icon(
                                    Icons.video_call_outlined,
                                    color: white,
                                  ),
                                  title: MyText(
                                    color: white,
                                    multilanguage: true,
                                    text: "picvideofromgallary",
                                    textalign: TextAlign.left,
                                    fontsizeNormal: Dimens.textTitle,
                                    maxline: 1,
                                    fontwaight: FontWeight.w500,
                                    overflow: TextOverflow.ellipsis,
                                    fontstyle: FontStyle.normal,
                                  ),
                                  onTap: () {
                                    if (Navigator.canPop(context)) {
                                      Navigator.pop(context);
                                    }

                                    uploadStoryProvider.imageVideoPickedData(
                                      context,
                                    );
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
                                  onTap: () {
                                    if (Navigator.canPop(context)) {
                                      Navigator.pop(context);
                                    }

                                    _openProfessionalStoryCamera(
                                      uploadStoryProvider,
                                      CreatorCaptureMode.video,
                                    );
                                  },
                                ),
                              ],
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


  Future<void> _openProfessionalStoryCamera(
    UploadStoryProvider provider,
    CreatorCaptureMode mode,
  ) async {
    final result = await Navigator.of(context).push<CreatorCameraResult>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => CreatorCameraPage(
          initialMode: mode,
          maxVideoSeconds: 60,
          title: 'Story',
        ),
      ),
    );
    if (result != null) {
      await provider.applyCreatorCameraResult(result.path, result.isVideo);
    }
  }

  /* Upload Button */
  Widget uploadButton() {
    return Consumer<UploadStoryProvider>(
      builder: (context, uploadStoryProvider, child) {
        return InkWell(
          focusColor: transparent,
          hoverColor: transparent,
          highlightColor: transparent,
          splashColor: transparent,
          borderRadius: BorderRadius.circular(50),
          onTap: () async {
            uploadFeedApi(
              descController.text.toString(),
              File(widget.imageVideoPath ?? ""),
              widget.imageVideoType ?? "",
            );
          },
          child: Align(
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              width: uploadStoryProvider.uploadLoading
                  ? 100
                  : MediaQuery.of(context).size.width,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: colorPrimary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: uploadStoryProvider.uploadLoading
                  ? const CircularProgressIndicator(
                      color: white,
                      strokeWidth: 2,
                    )
                  : MyText(
                      color: white,
                      multilanguage: true,
                      text: "upload",
                      textalign: TextAlign.center,
                      fontsizeNormal: Dimens.textTitle,
                      maxline: 1,
                      fontwaight: FontWeight.w700,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
            ),
          ),
        );
      },
    );
  }

  Future<void> uploadFeedApi(dynamic description, content, contentType) async {
    uploadStoryProvider.setUpload(true);
    try {
      await uploadStoryProvider.uploadStory(description, content, contentType);
      if (!mounted) return;
      if (uploadStoryProvider.successModel.status == 200) {
        uploadStoryProvider.setUpload(false);
        Utils.displaySuccessMotionToast(
          context,
          "success",
          uploadStoryProvider.successModel.message ?? "",
          false,
        );
        Utils.navigatePage(
          context,
          Bottombar(userId: Constant.userID ?? "", bottomIndex: 0),
          "",
        );
      } else {
        uploadStoryProvider.setUpload(false);
        Utils.displaySuccessMotionToast(
          context,
          "error",
          uploadStoryProvider.successModel.message ?? "",
          false,
        );
      }
    } catch (e) {
      printLog(e.toString());
      uploadStoryProvider.setUpload(false);
      if (!mounted) return;
      Utils.displaySuccessMotionToast(
        context,
        "error",
        uploadStoryProvider.successModel.message ?? "",
        false,
      );
    }
  }
}
