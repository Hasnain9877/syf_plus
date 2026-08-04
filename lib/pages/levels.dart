import '/provider/levelsprovider.dart';
import '/utils/color.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/myimage.dart';
import '/widget/mytext.dart';
import '/widget/nodata.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Levels extends StatefulWidget {
  const Levels({super.key});

  @override
  State<Levels> createState() => _LevelsState();
}

class _LevelsState extends State<Levels> {
  LevelsProvider levelsProvider = LevelsProvider();
  final ScrollController _giftScrollController = ScrollController();
  @override
  void initState() {
    super.initState();
    levelsProvider = Provider.of<LevelsProvider>(context, listen: false);

    _giftScrollController.addListener(_scrollGiftListener);
    _fetchGift(0);
  }

  /* ======= Fetch All Gift Start ============ */

  void _scrollGiftListener() {
    if (!_giftScrollController.hasClients) return;
    if (_giftScrollController.offset >=
            _giftScrollController.position.maxScrollExtent &&
        !_giftScrollController.position.outOfRange &&
        (levelsProvider.currentGiftPage ?? 0) <
            (levelsProvider.totalGiftPage ?? 0)) {
      levelsProvider.setGiftLoadMore(true);
      _fetchGift(levelsProvider.currentGiftPage ?? 0);
    }
  }

  Future<void> _fetchGift(int? nextPage) async {
    await levelsProvider.fetchGift((nextPage ?? 0) + 1);
  }

  @override
  void dispose() {
    levelsProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(context, "levels", true),
      body: Consumer<LevelsProvider>(
        builder: (context, shortprovider, child) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 20, 14, 20),
                  child: Column(
                    crossAxisAlignment: .start,
                    spacing: 20,
                    children: [
                      MyImage(
                        width: MediaQuery.sizeOf(context).width,
                        height: 210,
                        imagePath: "gifts.png",
                      ),
                      Row(
                        mainAxisAlignment: .spaceBetween,
                        spacing: 20,
                        crossAxisAlignment: .start,
                        children: [
                          MyText(
                            color: white,
                            text: "levels",
                            textalign: TextAlign.left,
                            fontsizeNormal: Dimens.textMedium,
                            multilanguage: true,
                            maxline: 2,
                            fontwaight: FontWeight.w400,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                          MyText(
                            color: white,
                            text: "Collection",
                            textalign: TextAlign.left,
                            fontsizeNormal: Dimens.textMedium,
                            multilanguage: false,
                            maxline: 2,
                            fontwaight: FontWeight.w400,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ],
                      ),
                      _buildLevelsData(),
                      if (levelsProvider.giftloadMore)
                        SizedBox(height: 50, child: Utils.pageLoader(context))
                      else
                        const SizedBox.shrink(),
                    ],
                  ),
                ),
              ),
              Utils.showBannerAd(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLevelsData() {
    if (levelsProvider.giftloading && !levelsProvider.giftloadMore) {
      return shimmer();
    } else {
      if (levelsProvider.giftList != null &&
          (levelsProvider.giftList?.length ?? 0) > 0) {
        return walletCoinlist();
      } else {
        return const NoData();
      }
    }
  }

  Widget walletCoinlist() {
    return ListView.separated(
      itemBuilder: (context, index) {
        final giftList = levelsProvider.giftList?[index];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              width: 1,
              color: white.withValues(alpha: 0.8),
              style: BorderStyle.solid,
            ),
          ),
          child: Row(
            crossAxisAlignment: .center,
            spacing: 14,
            children: [
              MyText(
                color: white,
                multilanguage: false,
                text: "${(index + 1).toString()}.",
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textlargeBig,
                maxline: 1,
                fontwaight: FontWeight.w400,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
              Expanded(
                child: MyText(
                  color: white,
                  multilanguage: false,
                  text: giftList?.name ?? "",
                  textalign: TextAlign.left,
                  fontsizeNormal: Dimens.textBig,
                  maxline: 1,
                  fontwaight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colorPrimary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: MyText(
                  color: white,
                  multilanguage: false,
                  text: "you",
                  textalign: TextAlign.center,
                  fontsizeNormal: Dimens.textTitle,
                  maxline: 1,
                  fontwaight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
              ),
              MyImage(width: 24, height: 24, imagePath: "ic_coin.png"),
              MyText(
                color: white,
                multilanguage: false,
                text: giftList?.price.toString() ?? "",
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textTitle,
                maxline: 1,
                fontwaight: FontWeight.w600,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
            ],
          ),
        );
      },
      shrinkWrap: true,
      scrollDirection: Axis.vertical,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      separatorBuilder: (context, index) => SizedBox(height: 10),
      itemCount: levelsProvider.giftList?.length ?? 0,
    );
  }

  Widget shimmer() {
    return ListView.separated(
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              width: 1,
              color: white.withValues(alpha: 0.8),
              style: BorderStyle.solid,
            ),
          ),
          child: Row(
            crossAxisAlignment: .center,
            spacing: 14,
            children: [
              MyText(
                color: white,
                multilanguage: false,
                text: "${(index + 1).toString()}.",
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textlargeBig,
                maxline: 1,
                fontwaight: FontWeight.w400,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
              Expanded(child: CustomWidget.roundcorner(height: 10, width: 200)),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colorPrimary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: MyText(
                  color: white,
                  multilanguage: false,
                  text: "you",
                  textalign: TextAlign.center,
                  fontsizeNormal: Dimens.textTitle,
                  maxline: 1,
                  fontwaight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
              ),
              MyImage(width: 24, height: 24, imagePath: "ic_coin.png"),
              CustomWidget.roundcorner(height: 10, width: 50),
            ],
          ),
        );
      },
      shrinkWrap: true,
      scrollDirection: Axis.vertical,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      separatorBuilder: (context, index) => SizedBox(height: 10),
      itemCount: 10,
    );
  }
}
