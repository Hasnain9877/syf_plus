import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/model/introscreenmodel.dart';
import 'package:flutter/material.dart';
import '/pages/bottombar.dart';
import '/utils/color.dart';
import '/utils/sharedpre.dart';
import '/widget/mytext.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class Intro extends StatefulWidget {
  final List<Result>? introList;
  const Intro({super.key, this.introList});

  @override
  State<Intro> createState() => _IntroState();
}

class _IntroState extends State<Intro> {
  SharedPre sharedPre = SharedPre();

  PageController pageController = PageController();
  int position = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      body: Column(
        children: [
          Flexible(
            fit: FlexFit.loose,
            child: PageView.builder(
              itemCount: widget.introList?.length ?? 0,
              controller: pageController,
              scrollDirection: Axis.horizontal,
              itemBuilder: (BuildContext context, int index) {
                return Stack(
                  children: [
                    MyNetworkImage(
                      imagePath:
                          widget.introList?[index].image.toString() ?? "",
                      width: MediaQuery.of(context).size.width,
                      height: MediaQuery.of(context).size.height,
                      fit: BoxFit.cover,
                    ),
                    Positioned.fill(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: appbgcolor,
                          border: Border.all(width: 2, color: appbgcolor),
                          gradient: LinearGradient(
                            colors: [
                              transparent,
                              transparent.withValues(alpha: 1),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            tileMode: TileMode.mirror,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
              onPageChanged: (index) {
                if (mounted) {
                  setState(() {
                    position = index;
                    printLog("position :==> $position");
                  });
                }
              },
            ),
          ),
          SizedBox(height: 40),
          MyText(
            color: white,
            text: widget.introList?[position].description.toString() ?? "",
            textalign: TextAlign.center,
            fontsizeNormal: Dimens.textExtraBig,
            multilanguage: false,
            maxline: 4,
            fontwaight: FontWeight.w500,
            overflow: TextOverflow.ellipsis,
            fontstyle: FontStyle.normal,
          ),
          SizedBox(height: 10),
          Align(
            alignment: Alignment.center,
            child: SmoothPageIndicator(
              controller: pageController,
              count: widget.introList?.length ?? 0,
              effect: const ExpandingDotsEffect(
                dotWidth: 8,
                dotHeight: 8,
                dotColor: lightgray,
                expansionFactor: 4,
                offset: 1,
                activeDotColor: colorPrimary,
                radius: 100,
                strokeWidth: 1,
                spacing: 8,
              ),
            ),
          ),
          SizedBox(height: 30),
          InkWell(
            focusColor: transparent,
            hoverColor: transparent,
            highlightColor: transparent,
            splashColor: transparent,
            onTap: () async {
              if (position == ((widget.introList?.length ?? 0) - 1)) {
                await sharedPre.save("seen", "1");
                if (!context.mounted) return;
                Utils.navigatePage(
                  context,
                  Bottombar(bottomIndex: 0, userId: Constant.userID, isAd: "0"),
                  "1",
                );
              }
              pageController.nextPage(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeIn,
              );
            },
            child: Container(
              width: MediaQuery.sizeOf(context).width,
              height: 45,
              margin: EdgeInsets.fromLTRB(20, 30, 20, 50),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                color: colorPrimary,
              ),
              child: MyText(
                color: white,
                text: position == ((widget.introList?.length ?? 0) - 1)
                    ? "Finish"
                    : "Next",
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textTitle,
                multilanguage: true,
                maxline: 1,
                fontwaight: FontWeight.w500,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
