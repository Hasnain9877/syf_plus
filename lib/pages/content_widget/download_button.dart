import 'package:flutter/material.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/carbon.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:provider/provider.dart';
import '../../utils/dimens.dart';
import '../../utils/utils.dart';
import '../../webservice/apiservice.dart';
import '../../widget/mytext.dart';
import '../mydownloads.dart';

import '../../model/download_item.dart';
import '../../provider/connectivity_provider.dart';
import '../../provider/showdownloadprovider.dart';
import '../../utils/constant.dart';
import '/utils/color.dart';

class DownloadButton extends StatefulWidget {
  final List? result;
  final int? index;
  const DownloadButton({super.key, required this.result, required this.index});

  @override
  State<DownloadButton> createState() => _DownloadButtonState();
}

class _DownloadButtonState extends State<DownloadButton> {
  late ShowDownloadProvider downloadProvider;
  late ConnectivityProvider connectivityProvider;
  late Box<DownloadItem> downloadBox;
  bool _isBoxInitialized = false;

  @override
  void initState() {
    super.initState();

    /* Initilize Hive */

    downloadProvider = Provider.of<ShowDownloadProvider>(
      context,
      listen: false,
    );

    connectivityProvider = Provider.of<ConnectivityProvider>(
      context,
      listen: false,
    );
    initializeHiveBoxes();
  }

  Future<void> initializeHiveBoxes() async {
    if (Constant.userID != null) {
      downloadBox = await Hive.openBox<DownloadItem>(
        '${Constant.hiveDownloadBox}_${Constant.userID}',
      );
    } else {
      downloadBox = await Hive.openBox<DownloadItem>(Constant.hiveDownloadBox);
    }
    if (mounted) {
      setState(() {
        _isBoxInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _buildDownloadBtn();
  }

  Future<void> _checkAndDownload() async {
    final certi = widget.result?[widget.index ?? 0];
    if (!connectivityProvider.isOnline) {
      Utils.displaySuccessMotionToast(context, "fail", "no_internet", true);
      return;
    }
    if ((certi?.content ?? "").isNotEmpty) {
      reelDownload(context, reelListData: certi);
    } else {
      if (!mounted) return;
      Utils.displaySuccessMotionToast(context, "fail", "invalid_url", true);
    }
  }

  Widget _buildDownloadBtn() {
    final detailsList = widget.result?[widget.index ?? 0];

    return Consumer<ShowDownloadProvider>(
      builder: (context, downloadProvider, child) {
        bool isInDownload = false;
        if (_isBoxInitialized &&
            (downloadBox.isOpen) &&
            (downloadBox.values).toList().isNotEmpty) {
          // ✅ Check if this certificate already downloaded in Hive
          final existingItems = downloadBox.values.where((ce) {
            return ce.id == detailsList?.id;
          }).toList();

          if ((existingItems).isNotEmpty) {
            // If we have that certificate saved, check its download flag
            isInDownload = (existingItems.first.isDownload == "1");
          }
        }

        return InkWell(
          borderRadius: BorderRadius.circular(5),
          focusColor: gray.withValues(alpha: 0.5),
          splashColor: transparent,
          highlightColor: transparent,
          hoverColor: transparent,
          onTap: () async {
            // Extract file extension

            if (Utils.checkLoginUser(context)) {
              if (!isInDownload) {
                if ((downloadProvider.dProgress == 0 ||
                        downloadProvider.dProgress == -1) &&
                    !downloadProvider.loading &&
                    (downloadProvider.itemId == null ||
                        downloadProvider.itemId == 0)) {
                  _checkAndDownload();
                } else {
                  Utils.displaySuccessMotionToast(
                    context,
                    "info",
                    "Please Wait",
                    false,
                  );
                }
              } else {
                buildDownloadCompleteDialog(position: widget.index ?? 0);
              }
            }
          },
          child:
              (downloadProvider.dProgress != 0 &&
                  downloadProvider.dProgress > 0 &&
                  downloadProvider.dProgress < 100 &&
                  !isInDownload &&
                  (downloadProvider.itemId == detailsList?.id))
              ? CircularPercentIndicator(
                  radius: (Dimens.featureIconSize / 2),
                  lineWidth: 2.0,
                  percent: (downloadProvider.dProgress / 100).toDouble(),
                  progressColor: colorPrimaryDark,
                )
              : Iconify(
                  isInDownload ? Carbon.checkmark : Carbon.download,
                  size: 25,
                  color: white,
                ),
        );
      },
    );
  }

  void buildDownloadCompleteDialog({required int position}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      elevation: 5,
      enableDrag: true,
      isDismissible: true,
      backgroundColor: white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(0)),
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      builder: (BuildContext context) {
        return Wrap(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(23),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  MyText(
                    text: "download_options",
                    multilanguage: true,
                    fontsizeNormal: Dimens.textTitle,
                    color: black,
                    fontstyle: FontStyle.normal,
                    fontwaight: FontWeight.w700,
                    maxline: 2,
                    overflow: TextOverflow.ellipsis,
                    textalign: TextAlign.start,
                  ),
                  const SizedBox(height: 5),
                  MyText(
                    text: "download_options_note_cer",
                    multilanguage: true,
                    fontsizeNormal: Dimens.textSmall,
                    color: black,
                    fontstyle: FontStyle.normal,
                    fontwaight: FontWeight.w500,
                    maxline: 5,
                    overflow: TextOverflow.ellipsis,
                    textalign: TextAlign.start,
                  ),
                  const SizedBox(height: 12),

                  /* To Download */
                  InkWell(
                    borderRadius: BorderRadius.circular(5),
                    focusColor: white,
                    onTap: () async {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                      if (Utils.checkLoginUser(context)) {
                        Utils.navigatePage(context, MyDownloads(), "2");
                      }
                    },
                    child: Container(
                      height: Dimens.minHtDialogContent,
                      padding: const EdgeInsets.fromLTRB(5, 5, 5, 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Icon(
                            size: Dimens.dialogIconSize,
                            Icons.settings_outlined,
                            color: gray,
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: MyText(
                              text: "take_me_to_the_downloads_page",
                              multilanguage: true,
                              fontsizeNormal: 14,
                              color: black,
                              fontstyle: FontStyle.normal,
                              fontwaight: FontWeight.w600,
                              maxline: 1,
                              overflow: TextOverflow.ellipsis,
                              textalign: TextAlign.start,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  /* Delete */
                  InkWell(
                    borderRadius: BorderRadius.circular(5),
                    focusColor: white,
                    onTap: () async {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                      deleteCertificateAtIndex(position);
                    },
                    child: Container(
                      height: Dimens.minHtDialogContent,
                      padding: const EdgeInsets.fromLTRB(5, 5, 5, 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.delete,
                            size: Dimens.dialogIconSize,
                            color: gray,
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: MyText(
                              text: "delete_download",
                              multilanguage: true,
                              fontsizeNormal: 14,
                              color: black,
                              fontstyle: FontStyle.normal,
                              fontwaight: FontWeight.w600,
                              maxline: 1,
                              overflow: TextOverflow.ellipsis,
                              textalign: TextAlign.start,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteCertificateAtIndex(int index) async {
    if (downloadBox.isOpen && (downloadBox.length) > index) {
      await downloadBox.deleteAt(index);
      printLog("Deleted certificate at index $index");
      if (mounted) setState(() {});
    } else {
      printLog("Index out of range or box not open");
    }
  }
}
