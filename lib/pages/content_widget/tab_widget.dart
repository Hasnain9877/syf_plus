import '/pages/login.dart';
import '/provider/tab_widget_provider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class TabWidget extends StatefulWidget {
  const TabWidget({super.key});

  @override
  State<TabWidget> createState() => _TabWidgetState();
}

class _TabWidgetState extends State<TabWidget>
    with SingleTickerProviderStateMixin {
  late TabWidgetProvider tabWidgetProvider;
  late Animation<double> animation;
  late AnimationController controller;

  @override
  void initState() {
    super.initState();
    tabWidgetProvider = Provider.of<TabWidgetProvider>(context, listen: false);

    controller = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    animation = CurvedAnimation(parent: controller, curve: Curves.linear);
  }

  void onToggleDropDown() {
    if (animation.status != AnimationStatus.completed) {
      controller.forward();
      tabWidgetProvider.setShow(true);
    } else {
      onAnimationBack();
    }
  }

  void onAnimationBack() {
    tabWidgetProvider.setShow(false);
    controller.animateBack(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.linear,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TabWidgetProvider>(
      builder: (context, tabWidgetProvider, child) {
        return Stack(
          children: [
            SafeArea(
              bottom: false,
              child: GestureDetector(
                onTap: () {
                  onToggleDropDown();
                },
                child: Row(
                  mainAxisAlignment: .center,
                  crossAxisAlignment: .center,
                  children: [
                    MyText(
                      color: white,
                      text: tabWidgetProvider.tabValueName ?? "",
                      fontsizeNormal: Dimens.textBig,
                      fontwaight: FontWeight.bold,
                      multilanguage: true,
                      maxline: 1,
                      overflow: TextOverflow.ellipsis,
                      textalign: TextAlign.center,
                      fontstyle: FontStyle.normal,
                    ),
                    const Icon(Icons.arrow_drop_down, size: 30, color: white),
                  ],
                ),
              ),
            ),
            tabWidgetProvider.isShow == false
                ? const SizedBox.shrink()
                : _buildTab(),
          ],
        );
      },
    );
  }

  /* Custome Tab */
  Widget _buildTab() {
    return SafeArea(
      minimum: EdgeInsets.only(top: AppBar().preferredSize.height * 1.7),
      child: SizeTransition(
        sizeFactor: animation,
        axis: Axis.vertical,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0),
          child: Column(
            children: [
              Center(
                child: CustomPaint(
                  painter: TrianglePainter(
                    strokeColor: colorPrimaryDark,
                    strokeWidth: 0,
                    paintingStyle: PaintingStyle.fill,
                  ),
                  child: const SizedBox(height: 9, width: 15),
                ),
              ),
              Container(
                width: MediaQuery.of(context).size.width,
                constraints: const BoxConstraints(maxHeight: 200),
                decoration: ShapeDecoration(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  color: colorPrimaryDark,
                ),
                child: ListView.builder(
                  primary: false,
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: Constant.tabValue.length,
                  itemBuilder: (context, index) {
                    final tabType = Constant.tabValue[index];
                    int dataIndex = index + 1;
                    bool isSelected =
                        tabWidgetProvider.tabValueIndex == dataIndex;

                    return Column(
                      crossAxisAlignment: .start,
                      mainAxisAlignment: .start,
                      children: [
                        InkWell(
                          onTap: () {
                            onAnimationBack();
                            if (dataIndex == 2 &&
                                (Constant.userID == null ||
                                    (Constant.userID ?? "").isEmpty)) {
                              /// Login page open
                              Utils.navigatePage(context, const Login(), "2");

                              /// Tab reset to discover
                              tabWidgetProvider.setTabValue(1, "discover");
                              return;
                            }

                            /// Normal tab change
                            tabWidgetProvider.setTabValue(dataIndex, tabType);
                          },
                          child: Container(
                            height: 25,
                            margin: const EdgeInsets.symmetric(
                              vertical: 8.0,
                              horizontal: 15,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: MyText(
                                    color: white,
                                    text: tabType,
                                    fontsizeNormal: Dimens.textTitle,
                                    fontwaight: FontWeight.w500,
                                    multilanguage: true,
                                    maxline: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textalign: TextAlign.left,
                                    fontstyle: FontStyle.normal,
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(
                                    Icons.check,
                                    size: 20,
                                    color: white,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        if (index < Constant.tabValue.length - 1)
                          Utils.buildGradLine(),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TrianglePainter extends CustomPainter {
  final Color strokeColor;
  final PaintingStyle paintingStyle;
  final double strokeWidth;

  TrianglePainter({
    this.strokeColor = Colors.black,
    this.strokeWidth = 3,
    this.paintingStyle = PaintingStyle.stroke,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = strokeColor
      ..strokeWidth = strokeWidth
      ..style = paintingStyle;

    canvas.drawPath(getTrianglePath(size.width, size.height), paint);
  }

  Path getTrianglePath(double x, double y) {
    return Path()
      ..moveTo(0, y)
      ..lineTo(x / 2, 0)
      ..lineTo(x, y)
      ..lineTo(0, y);
  }

  @override
  bool shouldRepaint(TrianglePainter oldDelegate) {
    return oldDelegate.strokeColor != strokeColor ||
        oldDelegate.paintingStyle != paintingStyle ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
