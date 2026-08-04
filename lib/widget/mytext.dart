import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:google_fonts/google_fonts.dart';

class MyText extends StatelessWidget {
  final String text;
  final double? fontsizeNormal;
  final int? maxline;
  final FontStyle? fontstyle;
  final FontWeight? fontwaight;
  final TextAlign? textalign;
  final bool multilanguage;
  final Color? color;
  final TextOverflow overflow;
  final TextStyle? style;
  final bool isStyle;

  const MyText({
    super.key,
    required this.text,
    this.style,
    this.color,
    this.fontsizeNormal,
    this.maxline,
    this.textalign,
    this.fontwaight,
    this.fontstyle,
    this.overflow = TextOverflow.ellipsis,
    this.multilanguage = false,
    this.isStyle = false,
  });

  @override
  Widget build(BuildContext context) {
    final appliedStyle = isStyle
        ? style
        : GoogleFonts.inter(
            fontSize: fontsizeNormal,
            fontStyle: fontstyle,
            color: color,
            fontWeight: fontwaight,
          );

    return multilanguage
        ? LocaleText(
            text,
            maxLines: maxline,
            textAlign: textalign,
            overflow: overflow,
            style: appliedStyle,
          )
        : Text(
            text,
            maxLines: maxline,
            textAlign: textalign,
            overflow: overflow,
            style: appliedStyle,
          );
  }
}

String sanitizeText(String input) {
  try {
    // Decode UTF-8 safely
    final decoded = utf8.decode(input.codeUnits, allowMalformed: true);

    // Remove replacement characters �
    return decoded.replaceAll('\uFFFD', '');
  } catch (_) {
    return input;
  }
}
