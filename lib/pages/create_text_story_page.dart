import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import '/pages/uploadstorydata.dart';
import '/utils/color.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';

// Background preset
class _BgOption {
  final LinearGradient? gradient;
  final Color? solidColor;
  const _BgOption({this.gradient, this.solidColor});
}

// Font preset
class _FontOption {
  final String name;
  final String displayName;
  const _FontOption({required this.name, required this.displayName});
}

class CreateTextStoryPage extends StatefulWidget {
  const CreateTextStoryPage({super.key});

  @override
  State<CreateTextStoryPage> createState() => _CreateTextStoryPageState();
}

class _CreateTextStoryPageState extends State<CreateTextStoryPage> {
  final GlobalKey _repaintKey = GlobalKey();
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  // Background presets using app color constants
  static const List<_BgOption> _backgrounds = [
    _BgOption(
      gradient: LinearGradient(
        colors: [gradient1, gradient3],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    _BgOption(
      gradient: LinearGradient(
        colors: [gradient3, gradient4],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    _BgOption(
      gradient: LinearGradient(
        colors: [gradient4, gradient5],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    _BgOption(
      gradient: LinearGradient(
        colors: [colorAccent, gradient1],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    _BgOption(
      gradient: LinearGradient(
        colors: [gradient2, colorPrimary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    _BgOption(solidColor: appbgcolor),
    _BgOption(solidColor: colorPrimary),
    _BgOption(
      gradient: LinearGradient(
        colors: [gradient1, gradient2, gradient3],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: [0.0, 0.5, 1.0],
      ),
    ),
  ];

  // Font presets (all available via google_fonts)
  static const List<_FontOption> _fonts = [
    _FontOption(name: 'Inter', displayName: 'Inter'),
    _FontOption(name: 'Poppins', displayName: 'Poppins'),
    _FontOption(name: 'Oswald', displayName: 'Oswald'),
    _FontOption(name: 'Roboto', displayName: 'Roboto'),
    _FontOption(name: 'Dancing Script', displayName: 'Cursive'),
    _FontOption(name: 'Pacifico', displayName: 'Pacifico'),
    _FontOption(name: 'Raleway', displayName: 'Raleway'),
    _FontOption(name: 'Montserrat', displayName: 'Montser.'),
  ];

  // Text color presets
  static const List<Color> _textColors = [
    white,
    appbgcolor,
    colorPrimary,
    colorAccent,
    gradient4,
    gradient5,
    green,
    gradient1,
  ];

  int _selectedBgIndex = 0;
  int _selectedFontIndex = 0;
  int _selectedTextColorIndex = 0;
  double _fontSize = 28;
  TextAlign _textAlign = TextAlign.center;
  bool _isCapturing = false;

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  TextStyle get _currentTextStyle {
    final color = _textColors[_selectedTextColorIndex];
    return _buildFontStyle(_fonts[_selectedFontIndex].name, color, _fontSize);
  }

  TextStyle _buildFontStyle(String fontName, Color color, double size) {
    switch (fontName) {
      case 'Poppins':
        return GoogleFonts.poppins(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.w700,
        );
      case 'Oswald':
        return GoogleFonts.oswald(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.w700,
        );
      case 'Roboto':
        return GoogleFonts.roboto(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.w700,
        );
      case 'Dancing Script':
        return GoogleFonts.dancingScript(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.w700,
        );
      case 'Pacifico':
        return GoogleFonts.pacifico(fontSize: size, color: color);
      case 'Raleway':
        return GoogleFonts.raleway(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.w700,
        );
      case 'Montserrat':
        return GoogleFonts.montserrat(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.w700,
        );
      default:
        return GoogleFonts.inter(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.w700,
        );
    }
  }

  BoxDecoration get _canvasDecoration {
    final bg = _backgrounds[_selectedBgIndex];
    if (bg.gradient != null) {
      return BoxDecoration(gradient: bg.gradient);
    }
    return BoxDecoration(color: bg.solidColor ?? appbgcolor);
  }

  Future<void> _captureAndNavigate() async {
    if (_textController.text.trim().isEmpty) {
      Utils.displaySuccessMotionToast(
        context,
        "info",
        "Please enter some text for your story",
        false,
      );
      return;
    }

    _focusNode.unfocus();
    setState(() => _isCapturing = true);

    // Wait for keyboard to dismiss and widget to rebuild without the TextField cursor
    await Future.delayed(const Duration(milliseconds: 350));

    try {
      final boundary =
          _repaintKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();

      final dir = await getTemporaryDirectory();
      final filePath =
          '${dir.path}/text_story_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(filePath);
      await file.writeAsBytes(bytes);

      if (!mounted) return;

      Utils.navigatePage(
        context,
        UploadStoryData(
          imageVideoPath: filePath,
          imageVideoType: "1",
          videoThum: Uint8List(0),
        ),
        "2",
      );
    } catch (e) {
      printLog("Text story capture error: $e");
      if (!mounted) return;
      Utils.displaySuccessMotionToast(
        context,
        "error",
        "Failed to create story image",
        false,
      );
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          /* Story canvas — wrapped in RepaintBoundary for widget-to-image capture */
          RepaintBoundary(
            key: _repaintKey,
            child: GestureDetector(
              onTap: () => _focusNode.requestFocus(),
              child: Container(
                width: MediaQuery.sizeOf(context).width,
                height: MediaQuery.sizeOf(context).height,
                decoration: _canvasDecoration,
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _isCapturing
                      ? Text(
                          _textController.text,
                          style: _currentTextStyle,
                          textAlign: _textAlign,
                        )
                      : TextField(
                          controller: _textController,
                          focusNode: _focusNode,
                          textAlign: _textAlign,
                          maxLines: null,
                          keyboardType: TextInputType.multiline,
                          style: _currentTextStyle,
                          cursorColor: white,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: "Type something...",
                            hintStyle: GoogleFonts.inter(
                              color: white.withValues(alpha: 0.5),
                              fontSize: _fontSize,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                ),
              ),
            ),
          ),

          /* Top bar */
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: .spaceBetween,
                  spacing: 20,
                  children: [
                    /* Back button */
                    InkWell(
                      onTap: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: appbgcolor.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: white, size: 22),
                      ),
                    ),

                    /* Next button */
                    Column(
                      crossAxisAlignment: .end,
                      mainAxisAlignment: .start,
                      spacing: 10,
                      children: [
                        InkWell(
                          onTap: _isCapturing ? null : _captureAndNavigate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: colorPrimary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: _isCapturing
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      color: white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : MyText(
                                    text: "next",
                                    multilanguage: true,
                                    color: white,
                                    fontsizeNormal: Dimens.textTitle,
                                    fontwaight: FontWeight.w700,
                                    fontstyle: FontStyle.normal,
                                  ),
                          ),
                        ),
                        /* other widgets */
                        InkWell(
                          onTap: showMenu,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.menu,
                              size: 20,
                              color: black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void showMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: appbgcolor.withValues(alpha: 0.8),
      showDragHandle: true,
      isDismissible: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxHeight: 600),
      enableDrag: true,

      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                _backgroundPicker(),
                _toolsRow(),
                _fontPicker(),
                _textColorPicker(),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  /* Background color/gradient picker row */
  Widget _backgroundPicker() {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _backgrounds.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = _selectedBgIndex == index;
          final bg = _backgrounds[index];
          return GestureDetector(
            onTap: () => setState(() => _selectedBgIndex = index),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: bg.gradient,
                color: bg.solidColor ?? transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? white : white.withValues(alpha: 0.3),
                  width: isSelected ? 2.5 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: white.withValues(alpha: 0.3),
                          blurRadius: 6,
                        ),
                      ]
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }

  /* Tools row: Music, Filter, AR, Align, Size+/- */
  Widget _toolsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _toolButton(
            _textAlign == TextAlign.left
                ? Icons.format_align_left
                : _textAlign == TextAlign.right
                ? Icons.format_align_right
                : Icons.format_align_center,
            "Align",
            () {
              setState(() {
                if (_textAlign == TextAlign.left) {
                  _textAlign = TextAlign.center;
                } else if (_textAlign == TextAlign.center) {
                  _textAlign = TextAlign.right;
                } else {
                  _textAlign = TextAlign.left;
                }
              });
            },
          ),
          _toolButton(Icons.text_increase, "A+", () {
            setState(() => _fontSize = (_fontSize + 2).clamp(12.0, 60.0));
          }),
          _toolButton(Icons.text_decrease, "A-", () {
            setState(() => _fontSize = (_fontSize - 2).clamp(12.0, 60.0));
          }),
        ],
      ),
    );
  }

  Widget _toolButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            Icon(icon, color: white, size: 20),
            MyText(
              text: label,
              multilanguage: false,
              color: white.withValues(alpha: 0.8),
              fontsizeNormal: Dimens.textExtraSmall,
              fontwaight: FontWeight.w500,
              fontstyle: FontStyle.normal,
            ),
          ],
        ),
      ),
    );
  }

  /* Font family picker row */
  Widget _fontPicker() {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: _fonts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = _selectedFontIndex == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedFontIndex = index),
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
              decoration: BoxDecoration(
                color: isSelected ? colorPrimary : lightBlack,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? colorPrimary : secondGray,
                ),
              ),
              child: Text(
                _fonts[index].displayName,
                style: _buildFontStyle(
                  _fonts[index].name,
                  isSelected ? white : gray,
                  14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /* Text color picker row */
  Widget _textColorPicker() {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _textColors.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = _selectedTextColorIndex == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedTextColorIndex = index),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: _textColors[index],
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? colorPrimary
                      : white.withValues(alpha: 0.4),
                  width: isSelected ? 2.5 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: colorPrimary.withValues(alpha: 0.5),
                          blurRadius: 6,
                        ),
                      ]
                    : null,
              ),
              /* "A" label to preview text color */
              child: Center(
                child: Text(
                  "A",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _textColors[index] == white ? appbgcolor : white,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
