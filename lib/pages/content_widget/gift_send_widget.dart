import '/pages/wallet.dart';
import '/provider/gift_provider.dart';
import '/utils/color.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/myimage.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import '/widget/nodata.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';

class GiftSendWidget extends StatefulWidget {
  final int? index;
  final String? toUserId, contentType, contentId;

  const GiftSendWidget({
    super.key,
    required this.index,
    this.toUserId,
    this.contentId,
    this.contentType,
  });

  @override
  State<GiftSendWidget> createState() => _GiftSendWidgetState();
}

class _GiftSendWidgetState extends State<GiftSendWidget> {
  GiftProvider giftProvider = GiftProvider();
  final ScrollController _giftScrollController = ScrollController();
  final TextEditingController messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    giftProvider = Provider.of<GiftProvider>(context, listen: false);
    _giftScrollController.addListener(_scrollGiftListener);
  }

  /* ======= Fetch All Gift Start ============ */

  void _scrollGiftListener() {
    if (!_giftScrollController.hasClients) return;
    if (_giftScrollController.offset >=
            _giftScrollController.position.maxScrollExtent &&
        !_giftScrollController.position.outOfRange &&
        (giftProvider.currentGiftPage ?? 0) <
            (giftProvider.totalGiftPage ?? 0)) {
      giftProvider.setGiftLoadMore(true);
      _fetchGift(giftProvider.currentGiftPage ?? 0);
    }
  }

  Future<void> _fetchGift(int? nextPage) async {
    await giftProvider.fetchGift((nextPage ?? 0) + 1);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GiftProvider>(
      builder: (context, giftProvider, child) {
        if (giftProvider.giftloading && !giftProvider.giftloadMore) {
          return _giftShimmer();
        } else {
          if (giftProvider.giftList != null &&
              (giftProvider.giftList?.length ?? 0) > 0) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (!mounted) return;
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        },
                        child: const Icon(Icons.close, size: 24, color: white),
                      ),
                      MyText(
                        color: white,
                        multilanguage: true,
                        text: "send_a_gift",
                        textalign: TextAlign.center,
                        fontsizeNormal: Dimens.textMedium,
                        maxline: 1,
                        fontwaight: FontWeight.w400,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                      Row(
                        mainAxisAlignment: .start,
                        children: [
                          MyImage(
                            width: 20,
                            height: 20,
                            imagePath: "wallet_ba.png",
                          ),
                          const SizedBox(width: 5),
                          MyText(
                            color: white,
                            multilanguage: false,
                            text:
                                ((giftProvider.profileModel.result?.length ??
                                        0) >
                                    0)
                                ? (giftProvider
                                          .profileModel
                                          .result?[0]
                                          .walletBalance
                                          .toString() ??
                                      "")
                                : "0",
                            textalign: TextAlign.center,
                            fontsizeNormal: Dimens.textSmall,
                            maxline: 1,
                            fontwaight: FontWeight.w600,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _giftScrollController,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                    child: Column(
                      children: [
                        _buildGiftData(shortIndex: widget.index ?? 0),
                        if (giftProvider.giftloadMore)
                          Utils.pageLoader(context)
                        else
                          const SizedBox.shrink(),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        width: 1,
                        color: white,
                        style: BorderStyle.solid,
                      ),
                    ),
                  ),
                  child: SafeArea(
                    child: InkWell(
                      splashColor: transparent,
                      focusColor: transparent,
                      hoverColor: transparent,
                      highlightColor: transparent,
                      onTap: () async {
                        if (Utils.checkLoginUser(context)) {
                          final rawBalance =
                              ((giftProvider.profileModel.result?.length ?? 0) >
                                  0)
                              ? (giftProvider
                                        .profileModel
                                        .result?[0]
                                        .walletBalance
                                        .toString() ??
                                    "")
                              : "0";
                          final rawGiftPrice = giftProvider.giftCoin;

                          final walletBalance =
                              num.tryParse(rawBalance.toString()) ?? 0;
                          final giftPrice =
                              num.tryParse(rawGiftPrice.toString()) ?? 0;

                          if (walletBalance >= giftPrice) {
                            Utils.showProgress(context);
                            try {
                              await giftProvider.getGiftAdd(
                                giftProvider.giftId,
                                giftProvider.giftCoin ?? "",
                                widget.toUserId,
                                widget.contentType,
                                widget.contentId,
                              );

                              if (!context.mounted) return;
                              if (giftProvider.successModel.status == 200) {
                                Utils.displaySuccessMotionToast(
                                  context,
                                  "success",
                                  giftProvider.successModel.message ?? "",
                                  false,
                                );
                                giftProvider.showGiftFor(
                                  duration: const Duration(seconds: 2),
                                  index: widget.index ?? 0,
                                  url: giftProvider.gifImage ?? "",
                                );
                                Utils().hideProgress(context);

                                if (Navigator.canPop(context)) {
                                  Navigator.pop(context);
                                }
                              } else {
                                Utils().hideProgress(context);
                                Utils.displaySuccessMotionToast(
                                  context,
                                  "error",
                                  giftProvider.successModel.message ?? "",
                                  false,
                                );

                                if (Navigator.canPop(context)) {
                                  Navigator.pop(context);
                                }
                              }
                            } catch (e) {
                              printLog("Errorr ===== $e");
                              Utils().hideProgress(context);
                              Utils.displaySuccessMotionToast(
                                context,
                                "error",
                                giftProvider.successModel.message ?? "",
                                false,
                              );

                              if (Navigator.canPop(context)) {
                                Navigator.pop(context);
                              }
                            }
                          } else {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            }
                            Utils.navigatePage(context, Wallet(), "2");
                          }
                        }
                      },
                      child: AnimatedContainer(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                        width: MediaQuery.sizeOf(context).width,
                        duration: Duration(milliseconds: 1000),
                        decoration: BoxDecoration(
                          color: colorAccent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: MyText(
                          color: white,
                          multilanguage: true,
                          text: "send",
                          textalign: TextAlign.center,
                          fontsizeNormal: Dimens.textTitle,
                          maxline: 1,
                          fontwaight: FontWeight.w400,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          } else {
            return NoData();
          }
        }
      },
    );
  }

  Widget _buildGiftData({required int shortIndex}) {
    return ResponsiveGridList(
      minItemWidth: 100,
      maxItemsPerRow: 6,
      minItemsPerRow: 3,
      listViewBuilderOptions: ListViewBuilderOptions(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
      ),
      children: List.generate(giftProvider.giftList?.length ?? 0, (index) {
        final gift = giftProvider.giftList?[index];
        return InkWell(
          splashColor: transparent,
          focusColor: transparent,
          highlightColor: transparent,
          hoverColor: transparent,
          onTap: () {
            giftProvider.setGiftId(
              gift?.id.toString() ?? "",
              gift?.price.toString() ?? "",
              index.toString(),
              gift?.image ?? "",
            );
          },
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: (gift?.id.toString() == giftProvider.giftId)
                  ? blackFeed
                  : transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              spacing: 10,
              mainAxisAlignment: .start,
              crossAxisAlignment: .center,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: MyNetworkImage(
                    imagePath: gift?.image ?? "",
                    fit: BoxFit.cover,
                    height: 50,
                    width: 50,
                  ),
                ),
                Row(
                  mainAxisAlignment: .center,
                  crossAxisAlignment: .center,
                  spacing: 4,
                  children: [
                    MyImage(width: 20, height: 20, imagePath: "wallet_ba.png"),
                    Flexible(
                      fit: FlexFit.loose,
                      child: MyText(
                        color: white,
                        multilanguage: false,
                        text:
                            "${gift?.price.toString() ?? "0"} ${Locales.string(context, "coins")}",
                        fontsizeNormal: Dimens.textMedium,
                        fontstyle: FontStyle.normal,
                        fontwaight: FontWeight.w500,
                        maxline: 1,
                        overflow: TextOverflow.ellipsis,
                        textalign: TextAlign.start,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _giftShimmer() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  if (!mounted) return;
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
                child: const Icon(Icons.close, size: 24, color: white),
              ),
              MyText(
                color: white,
                multilanguage: true,
                text: "send_a_gift",
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textMedium,
                maxline: 1,
                fontwaight: FontWeight.w400,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
              Row(
                mainAxisAlignment: .start,
                children: [
                  MyImage(width: 20, height: 20, imagePath: "wallet_ba.png"),
                  const SizedBox(width: 5),
                  MyText(
                    color: white,
                    multilanguage: false,
                    text: ((giftProvider.profileModel.result?.length ?? 0) > 0)
                        ? (giftProvider.profileModel.result?[0].walletBalance
                                  .toString() ??
                              "")
                        : "0",
                    textalign: TextAlign.center,
                    fontsizeNormal: Dimens.textSmall,
                    maxline: 1,
                    fontwaight: FontWeight.w600,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ResponsiveGridList(
            minItemWidth: 120,
            maxItemsPerRow: 6,
            minItemsPerRow: 3,
            horizontalGridMargin: 16,
            listViewBuilderOptions: ListViewBuilderOptions(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
            ),
            children: List.generate(20, (index) {
              return Column(
                spacing: 10,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CustomWidget.roundcorner(height: 50, width: 50),
                  ),
                  Row(
                    mainAxisAlignment: .center,
                    crossAxisAlignment: .center,
                    spacing: 4,
                    children: [
                      MyImage(
                        width: 20,
                        height: 20,
                        imagePath: "wallet_ba.png",
                      ),
                      Flexible(
                        fit: FlexFit.loose,
                        child: CustomWidget.roundcorner(height: 10, width: 50),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}
