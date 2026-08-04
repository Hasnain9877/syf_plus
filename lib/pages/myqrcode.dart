import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

class MyQrCode extends StatefulWidget {
  final String? userId, userName;
  const MyQrCode({super.key, required this.userId, required this.userName});

  @override
  State<MyQrCode> createState() => _MyQrCodeState();
}

class _MyQrCodeState extends State<MyQrCode> {
  final GlobalKey _qrKey = GlobalKey();
  bool _saving = false;
  bool _sharing = false;

  /* ─── Capture QR widget as PNG bytes ─── */
  Future<Uint8List?> _captureQr() async {
    try {
      final boundary =
          _qrKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      image.dispose();
      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  /* ─── Save to gallery via photo_manager 3.9.0 ─── */
  Future<void> _saveQr() async {
    if (_saving) return;
    setState(() => _saving = true);

    final Uint8List? bytes = await _captureQr();
    if (bytes == null) {
      setState(() => _saving = false);
      return;
    }

    // photo_manager 3.9.0: requestPermissionExtend()
    final PermissionState ps = await PhotoManager.requestPermissionExtend();
    if (!ps.isAuth) {
      setState(() => _saving = false);
      return;
    }

    final String fileName =
        'qr_${widget.userName ?? "profile"}_${DateTime.now().millisecondsSinceEpoch}.png';

    // photo_manager 3.9.0: saveImage — `filename` is required, `title` is optional
    final AssetEntity entity = await PhotoManager.editor.saveImage(
      bytes,
      filename: fileName,
      title: fileName,
    );

    if (!mounted) return;
    setState(() => _saving = false);
    Utils.displaySuccessMotionToast(
      context,
      "success",
      entity.title ?? "",
      false,
    );
  }

  /* ─── Share via share_plus 10.1.4 ─── */
  Future<void> _shareQr() async {
    if (_sharing) return;
    setState(() => _sharing = true);

    final Uint8List? bytes = await _captureQr();
    if (bytes == null) {
      setState(() => _sharing = false);
      return;
    }

    final Directory dir = await getTemporaryDirectory();
    final File file = File(
      '${dir.path}/qr_${widget.userName ?? "profile"}.png',
    );
    await file.writeAsBytes(bytes);

    // share_plus 10.1.4: Share.shareXFiles — static method
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text: widget.userName ?? '',
      ),
    );

    if (!mounted) return;
    setState(() => _sharing = false);
  }

  @override
  Widget build(BuildContext context) {
    /* Profile page redirect use 
      So it's a deep-link scheme (dttrends://profile/{userId}) */
    final String qrData = 'dttrends://profile/${widget.userId ?? ""}';

    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(context, "my_qr_code", true),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  mainAxisAlignment: .center,
                  children: [
                    /* ── Header text ── */
                    MyText(
                      color: white,
                      text: "scan_this_code",
                      multilanguage: true,
                      textalign: TextAlign.center,
                      fontsizeNormal: Dimens.textBig,
                      maxline: 1,
                      fontwaight: FontWeight.w500,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                    const SizedBox(height: 4),
                    MyText(
                      color: gray,
                      text: "to_check_profile",
                      multilanguage: true,
                      textalign: TextAlign.center,
                      fontsizeNormal: Dimens.textMedium,
                      maxline: 1,
                      fontwaight: FontWeight.w400,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                    const SizedBox(height: 40),

                    /* ── QR Code with gradient border ── */
                    RepaintBoundary(
                      key: _qrKey,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [gradient1, gradient2, gradient3],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: white,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          // qr_flutter 4.1.0: QrImageView widget
                          child: QrImageView(
                            data: qrData,
                            version: QrVersions.auto,
                            size: 220,
                            backgroundColor: white,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: Colors.black,
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    /* ── Username ── */
                    MyText(
                      color: white,
                      text: widget.userName ?? "",
                      multilanguage: false,
                      textalign: TextAlign.center,
                      fontsizeNormal: Dimens.textBig,
                      maxline: 1,
                      fontwaight: FontWeight.w700,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                    const SizedBox(height: 4),

                    /* ── Full name ── */
                    MyText(
                      color: gray,
                      text: Constant.fullName ?? "",
                      multilanguage: false,
                      textalign: TextAlign.center,
                      fontsizeNormal: Dimens.textMedium,
                      maxline: 1,
                      fontwaight: FontWeight.w400,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),

                    const SizedBox(height: 56),

                    /* ── Save & Share buttons ── */
                    Row(
                      mainAxisAlignment: .center,
                      children: [
                        _actionButton(
                          icon: Icons.download_rounded,
                          label: "save",
                          loading: _saving,
                          onTap: _saveQr,
                        ),
                        const SizedBox(width: 20),
                        _actionButton(
                          icon: Icons.share_outlined,
                          label: "share",
                          loading: _sharing,
                          onTap: _shareQr,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Utils.showBannerAd(context),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required bool loading,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 90,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: secondGray,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            loading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: white,
                    ),
                  )
                : Icon(icon, color: white, size: 26),
            const SizedBox(height: 8),
            MyText(
              color: gray,
              text: label,
              multilanguage: true,
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textSmall,
              maxline: 1,
              fontwaight: FontWeight.w400,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ],
        ),
      ),
    );
  }
}
