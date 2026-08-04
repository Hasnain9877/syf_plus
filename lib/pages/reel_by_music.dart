import 'dart:async';

import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'short_pages.dart';
import '../reels/createreels.dart';
import '../reels/music_bottomsheet_open_provider.dart';
import '/provider/reel_by_music_provider.dart';
import '/utils/color.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import '/widget/nodata.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';

class ReelByMusic extends StatefulWidget {
  final String? musicId, name, url, image;
  const ReelByMusic({
    super.key,
    required this.musicId,
    required this.image,
    required this.name,
    required this.url,
  });

  @override
  State<ReelByMusic> createState() => _ReelByMusicState();
}

class _ReelByMusicState extends State<ReelByMusic> with WidgetsBindingObserver {
  late ReelByMusicProvider reelByMusicProvider;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    printLog("My Music URL ${widget.url ?? ""}");
    reelByMusicProvider = Provider.of<ReelByMusicProvider>(
      context,
      listen: false,
    );
    _scrollController.addListener(_scrollListener);
    _fetchData(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      reelByMusicProvider.init(widget.url ?? "");
    });
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange &&
        (reelByMusicProvider.currentPage ?? 0) <
            (reelByMusicProvider.totalPage ?? 0)) {
      reelByMusicProvider.setLoadMore(true);
      _fetchData(reelByMusicProvider.currentPage ?? 0);
    }
  }

  Future<void> _fetchData(int? nextPage) async {
    await reelByMusicProvider.getNotification(
      widget.musicId ?? "",
      (nextPage ?? 0) + 1,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    // ✅ STOP AUDIO WHEN PAGE LEAVES
    reelByMusicProvider.stop();

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      reelByMusicProvider.player.pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(
        context,
        "reel_by_music",
        centerTitle: false,
        true,
      ),
      body: Consumer<ReelByMusicProvider>(
        builder: (context, profileProvider, child) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
                child: Row(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .start,
                  spacing: 16,
                  children: [
                    MyNetworkImage(
                      imagePath: widget.image ?? "",
                      height: 100,
                      width: 100,
                      radius: 10,
                      fit: BoxFit.fill,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        spacing: 10,
                        mainAxisAlignment: .start,
                        children: [
                          Container(
                            constraints: BoxConstraints(minHeight: 45),
                            child: MyText(
                              color: gray,
                              text: widget.name ?? "",
                              textalign: TextAlign.left,
                              fontsizeNormal: Dimens.textMedium,
                              multilanguage: false,
                              maxline: 2,
                              fontwaight: FontWeight.w400,
                              overflow: TextOverflow.ellipsis,
                              fontstyle: FontStyle.normal,
                            ),
                          ),
                          Text(
                            '${reelByMusicProvider.notificationList?.length ?? 0} videos use this sound',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          reelAudioButton(),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                final music = Provider.of<MusicBottomsheetOpenProvider>(context, listen: false);
                                music.setId(
                                  widget.musicId ?? '',
                                  widget.url ?? '',
                                  reelByMusicProvider.total.inSeconds.toString(),
                                  widget.name ?? '',
                                  widget.image ?? '',
                                  (reelByMusicProvider.notificationList?.length ?? 0).toString(),
                                );
                                music.hasSelectedMusic = true;
                                Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateReels()));
                              },
                              icon: const Icon(Icons.music_note),
                              label: const Text('Use sound'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: buildReelData()),
              Utils.showBannerAd(context),
            ],
          );
        },
      ),
    );
  }

  Widget buildReelData() {
    if (reelByMusicProvider.loading && !reelByMusicProvider.loadmore) {
      return videoShimmer();
    } else {
      if (reelByMusicProvider.notificationList != null &&
          (reelByMusicProvider.notificationList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              video(),
              const SizedBox(height: 20),
              if (reelByMusicProvider.loadmore)
                Container(
                  alignment: Alignment.center,
                  margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
                  child: Utils.pageLoader(context),
                )
              else
                const SizedBox.shrink(),
            ],
          ),
        );
      } else {
        return NoData();
      }
    }
  }

  Widget video() {
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: ResponsiveGridList(
        minItemWidth: 120,
        minItemsPerRow: 3,
        maxItemsPerRow: 3,
        horizontalGridMargin: 0,
        horizontalGridSpacing: 2,
        verticalGridSpacing: 0,
        verticalGridMargin: 0,
        listViewBuilderOptions: ListViewBuilderOptions(
          scrollDirection: Axis.vertical,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
        ),
        children: List.generate(
          reelByMusicProvider.notificationList?.length ?? 0,
          (index) {
            final shortList = reelByMusicProvider.notificationList?[index];
            return InkWell(
              splashColor: transparent,
              focusColor: transparent,
              hoverColor: transparent,
              highlightColor: transparent,
              onTap: () {
                if ((shortList?.isPublish ?? 0) == 1) {
                  Utils.navigatePage(
                    context,
                    ShortPages(
                      initialIndex: index,
                      shortType: "music",
                      reelId: shortList?.musicId.toString(),
                    ),
                    "2",
                  );
                }
              },
              child: Stack(
                children: [
                  MyNetworkImage(
                    width: MediaQuery.of(context).size.width,
                    height: 165,
                    fit: BoxFit.cover,
                    imagePath: (shortList?.isAd ?? 0) == 1
                        ? shortList?.image ?? ""
                        : shortList?.portraitImg ?? "",
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: LinearGradient(
                          colors: [
                            transparent,
                            transparent.withValues(alpha: 0.7),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          tileMode: TileMode.mirror,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    right: 10,
                    child: Row(
                      crossAxisAlignment: .start,
                      mainAxisAlignment: .start,
                      spacing: 4,
                      children: [
                        const Icon(Icons.play_arrow, size: 20, color: white),
                        MyText(
                          color: white,
                          text: Utils.kmbGenerator(shortList?.totalView ?? 0),
                          textalign: TextAlign.start,
                          fontsizeNormal: Dimens.textMedium,
                          multilanguage: false,
                          maxline: 2,
                          fontwaight: FontWeight.w500,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget videoShimmer() {
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: ResponsiveGridList(
        minItemWidth: 120,
        minItemsPerRow: 3,
        maxItemsPerRow: 3,
        horizontalGridMargin: 0,
        horizontalGridSpacing: 0,
        verticalGridSpacing: 0,
        verticalGridMargin: 0,
        listViewBuilderOptions: ListViewBuilderOptions(
          scrollDirection: Axis.vertical,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
        ),
        children: List.generate(10, (index) {
          return Stack(
            children: [
              CustomWidget.roundrectborder(
                width: MediaQuery.of(context).size.width,
                height: 165,
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: LinearGradient(
                      colors: [transparent, transparent.withValues(alpha: 0.7)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      tileMode: TileMode.mirror,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 10,
                right: 10,
                child: CustomWidget.roundrectborder(width: 80, height: 10),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget reelAudioButton() {
    return Row(
      children: [
        GestureDetector(
          onTap: reelByMusicProvider.toggle,
          child: Container(
            height: 30,
            width: 30,
            decoration: const BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
            child: Icon(
              reelByMusicProvider.isPlaying ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ProgressBar(
            progress: reelByMusicProvider.position,
            total: reelByMusicProvider.total == Duration.zero
                ? const Duration(seconds: 1)
                : reelByMusicProvider.total,
            onSeek: reelByMusicProvider.total == Duration.zero
                ? null
                : reelByMusicProvider.seek,
            barHeight: 3,
            thumbRadius: 6,
            baseBarColor: Colors.white24,
            progressBarColor: green,
            thumbColor: white,
            timeLabelLocation: TimeLabelLocation.below,
            timeLabelTextStyle: const TextStyle(color: white, fontSize: 10),
          ),
        ),
      ],
    );
  }
}
