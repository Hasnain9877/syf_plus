import '../utils/utils.dart';
import '/pages/bottombar.dart';
import '/pages/bottombarpages/profile.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScanner extends StatefulWidget {
  const QrScanner({super.key});

  @override
  State<QrScanner> createState() => _QrScannerState();
}

class _QrScannerState extends State<QrScanner> {
  // mobile_scanner 6.x controller
  final MobileScannerController _controller = MobileScannerController(
    facing: CameraFacing.back,
    torchEnabled: false,
    formats: [BarcodeFormat.qrCode],
  );

  bool _scanned = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /* ── Handle detected barcodes ── */
  void _onDetect(BarcodeCapture capture) {
    if (_scanned) return;

    for (final Barcode barcode in capture.barcodes) {
      final String? value = barcode.rawValue;
      if (value == null || !value.startsWith('dttrends://profile/')) continue;

      final String userId = value
          .replaceFirst('dttrends://profile/', '')
          .trim();
      if (userId.isEmpty) continue;

      _scanned = true;
      _controller.stop();
      if (!mounted) return;

      // Replace scanner with the profile page
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => userId == Constant.userID
              ? Bottombar(bottomIndex: 4, userId: Constant.userID, isAd: "0")
              : Profile(toUserId: userId, isAd: 0),
        ),
      );
      return;
    }
  }

  /* ── Toggle torch ── */
  void _toggleTorch() {
    _controller.toggleTorch();
    setState(() => _torchOn = !_torchOn);
  }

  @override
  Widget build(BuildContext context) {
    final double scanSize = MediaQuery.of(context).size.width * 0.7;
    final double centerY = MediaQuery.of(context).size.height * 0.42;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                /* ── Camera preview ── */
                MobileScanner(controller: _controller, onDetect: _onDetect),

                /* ── Dark overlay with transparent scan window ── */
                CustomPaint(
                  size: Size.infinite,
                  painter: _ScanOverlayPainter(
                    scanSize: scanSize,
                    centerY: centerY,
                  ),
                ),

                /* ── Scan frame corners ── */
                Positioned(
                  top: centerY - scanSize / 2,
                  left: MediaQuery.of(context).size.width / 2 - scanSize / 2,
                  child: _ScanFrame(size: scanSize),
                ),

                /* ── Top bar ── */
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: white,
                            size: 22,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: MyText(
                            color: white,
                            text: "scan_qr_code",
                            multilanguage: true,
                            textalign: TextAlign.center,
                            fontsizeNormal: Dimens.textBig,
                            maxline: 1,
                            fontwaight: FontWeight.w600,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ),
                        /* Torch button */
                        IconButton(
                          icon: Icon(
                            _torchOn
                                ? Icons.flash_on_rounded
                                : Icons.flash_off_rounded,
                            color: _torchOn ? Colors.yellow : white,
                            size: 24,
                          ),
                          onPressed: _toggleTorch,
                        ),
                      ],
                    ),
                  ),
                ),

                /* ── Bottom instructions ── */
                Positioned(
                  bottom: 60,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      MyText(
                        color: white,
                        text: "point_camera_at_qr",
                        multilanguage: true,
                        textalign: TextAlign.center,
                        fontsizeNormal: Dimens.textMedium,
                        maxline: 2,
                        fontwaight: FontWeight.w400,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Utils.showBannerAd(context),
        ],
      ),
    );
  }
}

/* ── Dark overlay with hole ── */
class _ScanOverlayPainter extends CustomPainter {
  final double scanSize;
  final double centerY;

  const _ScanOverlayPainter({required this.scanSize, required this.centerY});

  @override
  void paint(Canvas canvas, Size size) {
    final Rect scanRect = Rect.fromCenter(
      center: Offset(size.width / 2, centerY),
      width: scanSize,
      height: scanSize,
    );

    final Paint overlayPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.65);

    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        Path()..addRRect(
          RRect.fromRectAndRadius(scanRect, const Radius.circular(16)),
        ),
      ),
      overlayPaint,
    );
  }

  @override
  bool shouldRepaint(_ScanOverlayPainter old) =>
      old.scanSize != scanSize || old.centerY != centerY;
}

/* ── Gradient corner brackets ── */
class _ScanFrame extends StatelessWidget {
  final double size;
  const _ScanFrame({required this.size});

  @override
  Widget build(BuildContext context) {
    const double cLen = 28.0; // corner arm length
    const double cThick = 4.0; // corner thickness
    const Radius cRadius = Radius.circular(4);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Top-left
          Positioned(
            top: 0,
            left: 0,
            child: _Corner(
              cLen: cLen,
              cThick: cThick,
              cRadius: cRadius,
              top: true,
              left: true,
            ),
          ),
          // Top-right
          Positioned(
            top: 0,
            right: 0,
            child: _Corner(
              cLen: cLen,
              cThick: cThick,
              cRadius: cRadius,
              top: true,
              left: false,
            ),
          ),
          // Bottom-left
          Positioned(
            bottom: 0,
            left: 0,
            child: _Corner(
              cLen: cLen,
              cThick: cThick,
              cRadius: cRadius,
              top: false,
              left: true,
            ),
          ),
          // Bottom-right
          Positioned(
            bottom: 0,
            right: 0,
            child: _Corner(
              cLen: cLen,
              cThick: cThick,
              cRadius: cRadius,
              top: false,
              left: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  final double cLen;
  final double cThick;
  final Radius cRadius;
  final bool top;
  final bool left;

  const _Corner({
    required this.cLen,
    required this.cThick,
    required this.cRadius,
    required this.top,
    required this.left,
  });

  @override
  Widget build(BuildContext context) {
    final BorderRadius br = BorderRadius.only(
      topLeft: top && left ? cRadius : Radius.zero,
      topRight: top && !left ? cRadius : Radius.zero,
      bottomLeft: !top && left ? cRadius : Radius.zero,
      bottomRight: !top && !left ? cRadius : Radius.zero,
    );

    return SizedBox(
      width: cLen,
      height: cLen,
      child: Stack(
        children: [
          // Horizontal arm
          Positioned(
            top: top ? 0 : null,
            bottom: top ? null : 0,
            left: 0,
            right: 0,
            child: Container(
              height: cThick,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [gradient1, gradient3],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: br,
              ),
            ),
          ),
          // Vertical arm
          Positioned(
            left: left ? 0 : null,
            right: left ? null : 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: cThick,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [gradient1, gradient3],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: br,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
