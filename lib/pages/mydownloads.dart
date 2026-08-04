import 'package:flutter/foundation.dart';

import '../pages/reelsplayer.dart';
import '../utils/color.dart';
import '../widget/nodata.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/majesticons.dart';
import 'package:readmore/readmore.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';

import '../model/download_item.dart';
import '../utils/constant.dart';
import '../utils/dimens.dart';
import '../utils/utils.dart';
import '../widget/myfileimage.dart';
import '../widget/mytext.dart';

class MyDownloads extends StatefulWidget {
  const MyDownloads({super.key});

  @override
  State<MyDownloads> createState() => _MyDownloadsState();
}

class _MyDownloadsState extends State<MyDownloads> {
  Box<DownloadItem>? downloadBox;
  @override
  void initState() {
    super.initState();

    _initHive();
  }

  Future<void> _initHive() async {
    // Generate correct names
    final downloadName = Constant.userID != null
        ? '${Constant.hiveDownloadBox}_${Constant.userID}'
        : Constant.hiveDownloadBox;

    // OPEN ALL BOXES FIRST (very important)
    await Hive.openBox<DownloadItem>(downloadName);
    // Now safely fetch data
    _getData();
  }

  void _getData() {
    /* Initilize Hive */
    downloadBox = Hive.box<DownloadItem>(
      Constant.userID != null
          ? '${Constant.hiveDownloadBox}_${Constant.userID}'
          : Constant.hiveDownloadBox,
    );

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(
        context,
        "download_reel",
        true,
        centerTitle: false,
      ),
      body: _buildDownloadList(),
    );
  }

  Widget _buildDownloadList() {
    if (downloadBox == null || !downloadBox!.isOpen) {
      return const Center(child: CircularProgressIndicator());
    }

    final downloads = downloadBox!.values.toList();

    if (downloads.isEmpty) {
      return NoData(title: "no_downloads", subTitle: "no_downloads_desc");
    }

    return ResponsiveGridList(
      minItemWidth: 150,
      minItemsPerRow: 2,
      maxItemsPerRow: 4,
      horizontalGridMargin: 0,
      verticalGridMargin: 4,
      verticalGridSpacing: 0,
      horizontalGridSpacing: 0,
      listViewBuilderOptions: ListViewBuilderOptions(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const AlwaysScrollableScrollPhysics(),
      ),
      children: List.generate(downloads.length, (index) {
        final item = downloads[index];
        return InkWell(
          onTap: () {
            Utils.navigatePage(
              context,
              DownloadReelPlay(downloadItems: downloads, position: index),
              "2",
            );
          },
          child: Stack(
            children: [
              MyFileImage(
                imagePath: item.portraitImg ?? "",
                height: 200,
                fit: BoxFit.fill,
                width: 200,
              ),
              Positioned(
                bottom: 4,
                right: 20,
                child: SafeArea(
                  bottom: false,
                  child: InkWell(
                    splashColor: transparent,
                    focusColor: transparent,
                    hoverColor: transparent,
                    highlightColor: transparent,
                    onTap: () {
                      deleteCertificateAtIndex(index);
                    },
                    child: const Iconify(
                      Majesticons.trash_line,
                      size: 20,
                      color: white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Future<void> deleteCertificateAtIndex(int index) async {
    if ((downloadBox?.isOpen ?? true) &&
        (downloadBox?.values.length ?? 0) > index) {
      await downloadBox?.deleteAt(index);
      printLog("Deleted certificate at index $index");
      if (mounted) setState(() {});
    } else {
      printLog("Index out of range or box not open");
    }
  }
}

class DownloadReelPlay extends StatefulWidget {
  final int? position;
  final List<DownloadItem>? downloadItems;
  const DownloadReelPlay({super.key, this.position, this.downloadItems});

  @override
  State<DownloadReelPlay> createState() => _DownloadReelPlayState();
}

class _DownloadReelPlayState extends State<DownloadReelPlay> {
  PageController? pageController;
  @override
  void initState() {
    super.initState();
    pageController = PageController(initialPage: widget.position ?? 0);
  }

  @override
  void dispose() {
    pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      body: Stack(
        children: [
          PageView.builder(
            controller: pageController,
            scrollDirection: Axis.vertical,
            itemCount: widget.downloadItems?.length ?? 0,
            itemBuilder: (context, index) {
              final item = widget.downloadItems?[index];
              return ReelsPlayer(
                index: index,
                videoUrl: item?.savedFile ?? "",
                isDownload: true,
                thumbnailImg: item?.portraitImg ?? "",
                contentWidget: otherWidget(index),
              );
            },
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
                child: const Icon(Icons.arrow_back, size: 30, color: white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget otherWidget(int index) {
    final item = widget.downloadItems?[index];
    return Column(
      crossAxisAlignment: .start,
      mainAxisAlignment: .start,
      children: [
        /* Uploded Reels User Image */
        Row(
          crossAxisAlignment: .center,
          mainAxisAlignment: .start,
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            /* profile button show */
            kIsWeb
                ? MyFileImage(
                    width: 34,
                    height: 34,
                    radius: 50,
                    fit: BoxFit.cover,
                    imagePath: item?.userImage.toString() ?? "",
                  )
                : Utils.gradientBorder(
                    thickness: 2,
                    width: 34,
                    height: 34,
                    radius: 50,
                    child: Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: MyFileImage(
                        width: 34,
                        height: 34,
                        radius: 50,
                        fit: BoxFit.cover,
                        imagePath: item?.userImage.toString() ?? "",
                      ),
                    ),
                  ),
            Flexible(
              fit: FlexFit.loose,
              child: Column(
                crossAxisAlignment: .start,
                mainAxisAlignment: .start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      Flexible(
                        fit: FlexFit.loose,
                        child: MyText(
                          color: white,
                          text: item?.userName ?? "",
                          multilanguage: false,
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textMedium,
                          maxline: 1,
                          fontwaight: FontWeight.w600,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                      ),
                      if ((item?.isVerified.toString()) == "1")
                        const Icon(Icons.verified, size: 16, color: blue),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: .start,
                    mainAxisAlignment: .start,
                    spacing: 4,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Iconify(Majesticons.music, size: 14, color: white),
                      Flexible(
                        fit: FlexFit.loose,
                        child: MyText(
                          color: white,
                          text: "Title • Original audio",
                          multilanguage: false,
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textSmall,
                          maxline: 1,
                          fontwaight: FontWeight.w600,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        /* Date and View show */
        Row(
          children: [
            Flexible(
              fit: FlexFit.loose,
              child: MyText(
                color: white,
                text: Utils.dateConvert(
                  item?.createdAt.toString() ?? "",
                  "dd MMM, yyyy",
                ),
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textMedium,
                multilanguage: false,
                maxline: 1,
                fontwaight: FontWeight.w500,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
            ),
            const SizedBox(width: 10),
            CircleAvatar(radius: 2, backgroundColor: white),
            const SizedBox(width: 10),
            MyText(
              color: white,
              text: "${Utils.kmbGenerator(item?.totalView ?? 0)} views",
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textMedium,
              multilanguage: false,
              maxline: 1,
              fontwaight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ],
        ),
        const SizedBox(height: 4),
        /* User Title */
        if ((item?.title.toString() ?? "") != "" &&
            (item?.title.toString() ?? "").isNotEmpty)
          ReadMoreText(
            item?.title.toString() ?? "",
            moreStyle: GoogleFonts.inter(
              fontSize: Dimens.textMedium,
              fontStyle: FontStyle.normal,
              color: white,
              fontWeight: FontWeight.w700,
            ),
            lessStyle: GoogleFonts.inter(
              fontSize: Dimens.textMedium,
              fontStyle: FontStyle.normal,
              color: white,
              fontWeight: FontWeight.w700,
            ),
            style: GoogleFonts.lato(
              fontSize: Dimens.textMedium,
              fontStyle: FontStyle.normal,
              color: white,
              fontWeight: FontWeight.w400,
            ),
            trimCollapsedText: 'Read More',
            trimExpandedText: "Read Less",
            trimMode: TrimMode.Line,
            trimLines: 2,
          ),
      ],
    );
  }
}
