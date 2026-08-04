import '/pages/login.dart';
import '/provider/report_reason_provider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ReportReasonWidget extends StatefulWidget {
  final String? reportUserId, reelId, contentType;

  const ReportReasonWidget({
    super.key,
    required this.contentType,
    this.reelId,
    this.reportUserId,
  });

  @override
  State<ReportReasonWidget> createState() => _ReportReasonWidgetState();
}

class _ReportReasonWidgetState extends State<ReportReasonWidget> {
  late ReportReasonProvider reportReasonProvider;
  final TextEditingController messageController = TextEditingController();
  @override
  void initState() {
    super.initState();
    reportReasonProvider = Provider.of<ReportReasonProvider>(
      context,
      listen: false,
    );
    reportReasonProvider.reportUserId = widget.reportUserId ?? "";
    reportReasonProvider.contentId = widget.reelId ?? "";
  }

  @override
  void dispose() {
    reportReasonProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReportReasonProvider>(
      builder: (context, reportReasonProvider, child) {
        if (widget.contentType == "feed") {
          return _buildDialog();
        } else {
          if (Constant.userID == (reportReasonProvider.reportUserId ?? "")) {
            return const SizedBox.shrink();
          } else {
            return InkWell(
              splashColor: transparent,
              focusColor: transparent,
              hoverColor: transparent,
              highlightColor: transparent,
              onTap: () {
                showReportDialog();
              },
              child: const Icon(Icons.report_outlined, size: 30, color: white),
            );
          }
        }
      },
    );
  }

  void showReportDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Consumer<ReportReasonProvider>(
          builder: (context, reportReasonProvider, child) {
            return _buildDialog();
          },
        );
      },
    );
  }

  AlertDialog _buildDialog() {
    return AlertDialog(
      backgroundColor: appbgcolor,
      icon: Align(
        alignment: Alignment.topRight,
        child: InkWell(
          onTap: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }

            messageController.clear();
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: const Icon(Icons.close, size: 25, color: white),
        ),
      ),
      title: Align(
        alignment: Alignment.topLeft,
        child: MyText(
          text: "add_reel_report",
          multilanguage: true,
          fontsizeNormal: Dimens.textBig,
          fontwaight: FontWeight.w500,
          color: white,
        ),
      ),
      content: SizedBox(
        width: MediaQuery.sizeOf(context).width,
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            MyText(
              text: "message",
              multilanguage: true,
              fontsizeNormal: Dimens.textTitle,
              fontwaight: FontWeight.w500,
              color: white,
            ),
            TextFormField(
              obscureText: false,
              keyboardType: TextInputType.multiline,
              controller: messageController,
              textInputAction: TextInputAction.newline,
              maxLines: 5,
              minLines: 3,
              cursorColor: white,
              style: GoogleFonts.inter(
                fontSize: Dimens.textMedium,
                fontStyle: FontStyle.normal,
                color: white,
                letterSpacing: 1,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                prefixIcon: const Icon(
                  Icons.description,
                  size: 25,
                  color: white,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                hintStyle: Utils.googleFontStyle(
                  4,
                  Dimens.textMedium,
                  FontStyle.normal,
                  white,
                  FontWeight.w500,
                ),
                fillColor: black,
                filled: true,
                hintText: "Enter the message",
              ),
            ),
          ],
        ),
      ),
      actions: [
        Row(
          crossAxisAlignment: .start,
          mainAxisAlignment: .spaceBetween,
          spacing: 20,
          children: [
            Expanded(
              child: _buildDialogBtn(
                title: "cancel",
                isPositive: true,
                isMultilang: true,
                onClick: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                  messageController.clear();
                  FocusManager.instance.primaryFocus?.unfocus();
                },
              ),
            ),
            Expanded(
              child: reportReasonProvider.isReportAdd
                  ? Container(
                      height: 50,
                      padding: const EdgeInsets.only(left: 10, right: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: transparent,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(width: 1, color: white),
                      ),
                      child: Utils.pageLoader(context),
                    )
                  : _buildDialogBtn(
                      title: "save",
                      isPositive: false,
                      isMultilang: true,
                      onClick: () async {
                        if (Constant.userID == null) {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                          Utils.navigatePage(context, Login(), "2");
                        } else {
                          if (messageController.text.isEmpty) {
                            Utils.displaySuccessMotionToast(
                              context,
                              "info",
                              "Please enter the message",
                              false,
                            );
                          } else {
                            reportReasonProvider.setReportAdd(true);
                            try {
                              await reportReasonProvider.getAddReportAdd(
                                reportReasonProvider.reportUserId,
                                reportReasonProvider.contentId,
                                messageController.text,
                                widget.contentType,
                              );
                              if (!mounted) return;
                              if (reportReasonProvider.successModel.status ==
                                  200) {
                                reportReasonProvider.setReportAdd(false);
                                if (Navigator.canPop(context)) {
                                  Navigator.pop(context);
                                }
                                Utils.displaySuccessMotionToast(
                                  context,
                                  "success",
                                  reportReasonProvider.successModel.message ??
                                      "",
                                  false,
                                );
                                messageController.clear();
                                FocusManager.instance.primaryFocus?.unfocus();
                              } else {
                                reportReasonProvider.setReportAdd(false);
                                Utils.displaySuccessMotionToast(
                                  context,
                                  "error",
                                  reportReasonProvider.successModel.message ??
                                      "",
                                  false,
                                );
                              }
                            } catch (e) {
                              printLog(e.toString());
                              reportReasonProvider.setReportAdd(false);
                              Utils.displaySuccessMotionToast(
                                context,
                                "error",
                                reportReasonProvider.successModel.message ?? "",
                                false,
                              );
                            }
                          }
                        }
                      },
                    ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDialogBtn({
    required String title,
    required bool isPositive,
    required bool isMultilang,
    required Function() onClick,
  }) {
    return InkWell(
      onTap: onClick,
      child: Container(
        height: 50,
        padding: const EdgeInsets.only(left: 10, right: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isPositive ? colorPrimary : transparent,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(width: 1, color: isPositive ? transparent : white),
        ),
        child: MyText(
          color: isPositive ? white : white,
          text: title,
          multilanguage: isMultilang,
          textalign: TextAlign.center,
          fontsizeNormal: Dimens.textTitle,
          maxline: 1,
          overflow: TextOverflow.ellipsis,
          fontwaight: FontWeight.w500,
          fontstyle: FontStyle.normal,
        ),
      ),
    );
  }
}
