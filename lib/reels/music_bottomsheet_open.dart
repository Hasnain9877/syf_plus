import 'dart:async';

import '/reels/music_bottomsheet_open_provider.dart';
import '/utils/color.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import '/widget/nodata.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/uil.dart';
import 'package:provider/provider.dart';

class MusicBottomsheetOpen extends StatefulWidget {
  const MusicBottomsheetOpen({super.key});

  @override
  State<MusicBottomsheetOpen> createState() => _MusicBottomsheetOpenState();
}

class _MusicBottomsheetOpenState extends State<MusicBottomsheetOpen> {
  late MusicBottomsheetOpenProvider musicProvider;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      musicProvider = Provider.of<MusicBottomsheetOpenProvider>(
        context,
        listen: false,
      );
      _scrollController.addListener(_scrollListener);
      // Initial load
      musicProvider.getMusic(1, searchQuery: '');
    });
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent - 100 &&
        !_scrollController.position.outOfRange &&
        (musicProvider.currentPage ?? 0) < (musicProvider.totalPage ?? 0)) {
      musicProvider.setLoadMore(true);
      musicProvider.getMusic(
        (musicProvider.currentPage ?? 0) + 1,
        searchQuery: _searchController.text.trim(),
      );
    }
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      musicProvider.getMusic(1, searchQuery: query.trim(), refresh: true);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicBottomsheetOpenProvider>(
      builder: (context, musicProvider, child) {
        return SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.75,
          width: MediaQuery.sizeOf(context).width,
          child: Column(
            children: [
              // Handle
              Container(
                height: 2,
                width: MediaQuery.sizeOf(context).width * 0.2,
                margin: const EdgeInsets.fromLTRB(14, 20, 14, 0),
                decoration: BoxDecoration(color: gray),
              ),
              const SizedBox(height: 10),

              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: MyText(
                        text: "select_music",
                        multilanguage: true,
                        textalign: TextAlign.center,
                        color: black,
                        fontsizeNormal: Dimens.textTitle,
                        fontstyle: FontStyle.normal,
                        fontwaight: FontWeight.w600,
                      ),
                    ),
                    InkWell(
                      splashColor: transparent,
                      focusColor: transparent,
                      highlightColor: transparent,
                      hoverColor: transparent,
                      onTap: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                      },
                      child: const Icon(Icons.close, size: 20, color: black),
                    ),
                  ],
                ),
              ),

              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Search Music',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
              ),

              const Divider(height: 1, color: Colors.grey),

              // List
              Expanded(child: _musicData()),
            ],
          ),
        );
      },
    );
  }

  Widget _musicData() {
    if (musicProvider.loading && !musicProvider.loadMore) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
        child: musicListShimmer(),
      );
    } else {
      if (musicProvider.filteredMusicList != null &&
          (musicProvider.filteredMusicList?.length ?? 0) > 0) {
        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
          itemCount:
              musicProvider.filteredMusicList!.length +
              (musicProvider.loadMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == musicProvider.filteredMusicList!.length) {
              // Load more indicator
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Utils.pageLoader(context),
              );
            }
            final music = musicProvider.filteredMusicList![index];
            return _musicItem(music);
          },
        );
      } else {
        return const NoData();
      }
    }
  }

  Widget _musicItem(dynamic music) {
    return InkWell(
      onTap: () async {
        await musicProvider.initAudio(music?.music ?? "");
        musicProvider.setId(
          music?.id.toString() ?? "",
          music?.music ?? "",
          music?.duration.toString() ?? "",
          music?.title.toString() ?? "",
          music?.image.toString() ?? "",
          music?.totalUsed.toString() ?? "",
        );
        if (!mounted) return;
        _selectMusicSheet();
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            MyNetworkImage(
              imagePath: music?.image ?? "",
              height: 60,
              width: 60,
              radius: 10,
              fit: BoxFit.cover,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MyText(
                    text: music?.title ?? "",
                    multilanguage: false,
                    textalign: TextAlign.left,
                    color: black,
                    maxline: 2,
                    fontsizeNormal: Dimens.textMedium,
                    fontstyle: FontStyle.normal,
                    fontwaight: FontWeight.w600,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      MyText(
                        text:
                            "${Locales.string(context, "total_used")} ${Utils.kmbGenerator(int.parse(music?.totalUsed.toString() ?? "0"))}",
                        multilanguage: false,
                        textalign: TextAlign.left,
                        color: black,
                        maxline: 1,
                        fontsizeNormal: Dimens.textSmall,
                        fontstyle: FontStyle.normal,
                        fontwaight: FontWeight.w600,
                      ),
                      const SizedBox(width: 8),
                      Container(
                        height: 4,
                        width: 4,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: gray,
                        ),
                      ),
                      const SizedBox(width: 8),
                      MyText(
                        text:
                            "${Utils.formatTime(double.parse(music?.duration.toString() ?? "0"))} ${Locales.string(context, "mins")}",
                        multilanguage: false,
                        textalign: TextAlign.left,
                        color: black,
                        maxline: 1,
                        fontsizeNormal: Dimens.textSmall,
                        fontstyle: FontStyle.normal,
                        fontwaight: FontWeight.w600,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget musicListShimmer() {
    return ListView.separated(
      itemBuilder: (context, index) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CustomWidget.roundcorner(height: 60, width: 60),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomWidget.roundcorner(height: 10, width: 360),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      MyText(
                        text: "total_used",
                        multilanguage: true,
                        textalign: TextAlign.left,
                        color: black,
                        maxline: 1,
                        fontsizeNormal: Dimens.textSmall,
                        fontstyle: FontStyle.normal,
                        fontwaight: FontWeight.w600,
                      ),
                      const SizedBox(width: 8),
                      CustomWidget.roundcorner(height: 10, width: 60),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      scrollDirection: Axis.vertical,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 10,
    );
  }

  void _selectMusicSheet() {
    showModalBottomSheet(
      context: context,
      isDismissible: true,
      isScrollControlled: true,
      enableDrag: true,
      sheetAnimationStyle: AnimationStyle(
        curve: Curves.bounceInOut,
        duration: const Duration(milliseconds: 600),
      ),
      builder: (context) {
        return Consumer<MusicBottomsheetOpenProvider>(
          builder: (context, musicProvider, child) {
            return SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.7,
              width: MediaQuery.sizeOf(context).width,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 40),
                child: Column(
                  children: [
                    Container(
                      height: 2,
                      width: MediaQuery.sizeOf(context).width * 0.2,
                      margin: const EdgeInsets.fromLTRB(14, 20, 14, 0),
                      decoration: BoxDecoration(color: gray),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: MyText(
                              text: "select_music",
                              multilanguage: true,
                              textalign: TextAlign.center,
                              color: black,
                              fontsizeNormal: Dimens.textTitle,
                              fontstyle: FontStyle.normal,
                              fontwaight: FontWeight.w600,
                            ),
                          ),
                          InkWell(
                            splashColor: transparent,
                            focusColor: transparent,
                            highlightColor: transparent,
                            hoverColor: transparent,
                            onTap: () {
                              Navigator.pop(context);
                              musicProvider.clearMusic();
                            },
                            child: const Icon(
                              Icons.close,
                              size: 20,
                              color: black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Colors.grey),
                    const SizedBox(height: 20),
                    _musicDetails(),
                    InkWell(
                      splashColor: transparent,
                      focusColor: transparent,
                      highlightColor: transparent,
                      hoverColor: transparent,
                      onTap: () => musicProvider.toggleAudio(),
                      borderRadius: BorderRadius.circular(50),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: Iconify(
                          musicProvider.isAudioPlaying ? Uil.pause : Uil.play,
                          color: white,
                          size: 30,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    InkWell(
                      onTap: () async {
                        final path = await musicProvider.trimSelectedAudio();
                        if (!context.mounted) return;
                        if (path != null && path.isNotEmpty) {
                          Navigator.pop(context); // close trim sheet
                          Navigator.pop(context); // close list sheet
                        }
                      },
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        height: 55,
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: musicProvider.isTrimming
                              ? blackFeed.withValues(alpha: 0.4)
                              : blackFeed,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: musicProvider.isTrimming
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      value: musicProvider.trimProgress,
                                      color: white,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  MyText(
                                    text:
                                        "Trimming ${(musicProvider.trimProgress * 100).toInt()}%",
                                    color: white,
                                    fontsizeNormal: Dimens.textMedium,
                                    fontwaight: FontWeight.w600,
                                  ),
                                ],
                              )
                            : MyText(
                                color: white,
                                text: "continue",
                                textalign: TextAlign.center,
                                fontsizeNormal: Dimens.textTitle,
                                maxline: 1,
                                multilanguage: true,
                                fontwaight: FontWeight.w600,
                                overflow: TextOverflow.ellipsis,
                                fontstyle: FontStyle.normal,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      musicProvider.clearMusic();
    });
  }

  Widget _musicDetails() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          MyNetworkImage(
            imagePath: musicProvider.selectMusicImage ?? "",
            height: 160,
            width: 160,
            radius: 10,
            fit: BoxFit.cover,
          ),
          const SizedBox(height: 10),
          MyText(
            text: musicProvider.selectMusicTitle ?? "",
            multilanguage: false,
            textalign: TextAlign.center,
            color: black,
            maxline: 2,
            fontsizeNormal: Dimens.textTitle,
            fontstyle: FontStyle.normal,
            fontwaight: FontWeight.w600,
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              MyText(
                text:
                    "${Locales.string(context, "total_used")} ${Utils.kmbGenerator(int.tryParse(musicProvider.selectMusicTotalUse ?? "") ?? 0)}",
                multilanguage: false,
                textalign: TextAlign.left,
                color: black,
                maxline: 1,
                fontsizeNormal: Dimens.textSmall,
                fontstyle: FontStyle.normal,
                fontwaight: FontWeight.w600,
              ),
              const SizedBox(width: 8),
              Container(
                height: 4,
                width: 4,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: gray,
                ),
              ),
              const SizedBox(width: 8),
              MyText(
                text:
                    "${Utils.formatTime(musicProvider.selectMusicDuration ?? 0.0)} ${Locales.string(context, "mins")}",
                multilanguage: false,
                textalign: TextAlign.left,
                color: black,
                maxline: 1,
                fontsizeNormal: Dimens.textSmall,
                fontstyle: FontStyle.normal,
                fontwaight: FontWeight.w600,
              ),
            ],
          ),
          if (musicProvider.audioDuration != null) _musicTrimUI(),
        ],
      ),
    );
  }

  Widget _musicTrimUI() {
    final screenWidth = MediaQuery.of(context).size.width;
    const boxWidth = 130.0;

    return Column(
      children: [
        AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: musicProvider.isAudioPlaying ? 0 : 1,
          child: FittedBox(
            child: Container(
              height: 30,
              margin: const EdgeInsets.only(top: 22, bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: ShapeDecoration(
                color: gray.withValues(alpha: 0.6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                "${musicProvider.audioStartSec.toInt()}s - "
                "${(musicProvider.audioStartSec + musicProvider.clipLength).toInt()}s",
                style: GoogleFonts.lato(
                  fontWeight: FontWeight.w600,
                  fontSize: Dimens.textSmall,
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 60,
          child: Stack(
            alignment: Alignment.center,
            children: [
              /// SELECTION BOX + FILL
              Container(
                width: boxWidth,
                height: 40,
                decoration: BoxDecoration(
                  border: Border.all(color: colorPrimary, width: 3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: Stack(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 80),
                        width: boxWidth * musicProvider.currentProgress,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [colorPrimary.withValues(alpha: 0.4), white],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            width:
                                boxWidth * (1 - musicProvider.currentProgress),
                            color: white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              NotificationListener<ScrollNotification>(
                onNotification: (scroll) {
                  if (scroll is ScrollUpdateNotification) {
                    musicProvider.onWaveScroll(
                      musicProvider.waveScrollCtrl.offset,
                    );
                  }
                  return true;
                },
                child: SingleChildScrollView(
                  controller: musicProvider.waveScrollCtrl,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      SizedBox(width: (screenWidth / 2) - (boxWidth / 2)),
                      Row(
                        spacing: 2,
                        children: List.generate(
                          musicProvider.waves.length,
                          (index) => Container(
                            width: 2,
                            height: index % 2 == 0 ? 20 : 12,
                            decoration: BoxDecoration(
                              color: gray.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: (screenWidth / 2) - (boxWidth / 2)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
