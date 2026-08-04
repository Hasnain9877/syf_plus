import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';

class SyfVideoDownloadProcessor {
  static const String _logoAsset = 'assets/appicon/appicon.png';

  static String _quote(String value) => '"${value.replaceAll('"', '\\"')}"';

  static Future<File> _copyLogo(Directory directory) async {
    final data = await rootBundle.load(_logoAsset);
    final file = File(p.join(directory.path, 'syf_plus_logo.png'));
    await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
    return file;
  }

  static Future<ui.Image?> _loadImage(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      return frame.image;
    } catch (_) {
      return null;
    }
  }

  static void _paintCoverImage(
    Canvas canvas,
    ui.Image image,
    Rect destination,
  ) {
    final sourceAspect = image.width / image.height;
    final targetAspect = destination.width / destination.height;
    late Rect source;
    if (sourceAspect > targetAspect) {
      final width = image.height * targetAspect;
      source = Rect.fromLTWH((image.width - width) / 2, 0, width, image.height.toDouble());
    } else {
      final height = image.width / targetAspect;
      source = Rect.fromLTWH(0, (image.height - height) / 2, image.width.toDouble(), height);
    }
    canvas.drawImageRect(image, source, destination, Paint());
  }

  static void _drawText(
    Canvas canvas,
    String text,
    Offset offset, {
    double fontSize = 48,
    FontWeight weight = FontWeight.w500,
    Color color = Colors.white,
    double maxWidth = 900,
    TextAlign align = TextAlign.center,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: weight,
          fontFamily: 'Roboto',
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: align,
      maxLines: 2,
    )..layout(maxWidth: maxWidth);
    painter.paint(canvas, Offset(offset.dx - painter.width / 2, offset.dy));
  }

  static Future<File> _createOutroCard({
    required Directory directory,
    required File logo,
    required String userName,
    String? userImagePath,
  }) async {
    const width = 1080.0;
    const height = 1920.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, height),
      Paint()..color = const Color(0xFF080910),
    );

    final logoImage = await _loadImage(await logo.readAsBytes());
    ui.Image? avatar;
    if (userImagePath != null && userImagePath.isNotEmpty) {
      final avatarFile = File(userImagePath);
      if (await avatarFile.exists()) {
        avatar = await _loadImage(await avatarFile.readAsBytes());
      }
    }

    const avatarRect = Rect.fromLTWH(420, 390, 240, 240);
    canvas.save();
    canvas.clipPath(Path()..addOval(avatarRect));
    if (avatar != null) {
      _paintCoverImage(canvas, avatar, avatarRect);
    } else if (logoImage != null) {
      _paintCoverImage(canvas, logoImage, avatarRect);
    }
    canvas.restore();
    canvas.drawOval(
      avatarRect.inflate(8),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = Colors.white,
    );

    _drawText(
      canvas,
      'Discover more creators\non SYF Plus',
      const Offset(width / 2, 710),
      fontSize: 58,
      weight: FontWeight.w600,
    );

    final handle = userName.trim().isEmpty
        ? '@syfplus'
        : '@${userName.trim().replaceAll(' ', '_')}';
    final searchRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(145, 990, 790, 120),
      const Radius.circular(20),
    );
    canvas.drawRRect(searchRect, Paint()..color = Colors.white);
    _drawText(
      canvas,
      '⌕   $handle',
      const Offset(width / 2, 1017),
      fontSize: 42,
      weight: FontWeight.w600,
      color: const Color(0xFF15161D),
      maxWidth: 700,
    );

    if (logoImage != null) {
      const logoRect = Rect.fromLTWH(430, 1450, 220, 220);
      _paintCoverImage(canvas, logoImage, logoRect);
    }
    _drawText(
      canvas,
      'SYF PLUS',
      const Offset(width / 2, 1690),
      fontSize: 54,
      weight: FontWeight.w800,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final output = File(p.join(directory.path, 'syf_outro.png'));
    await output.writeAsBytes(bytes!.buffer.asUint8List(), flush: true);
    return output;
  }

  static Future<File> process({
    required File source,
    required File output,
    required String userName,
    String? userImagePath,
  }) async {
    final workDir = await getTemporaryDirectory();
    final jobDir = Directory(
      p.join(workDir.path, 'syf_download_${DateTime.now().millisecondsSinceEpoch}'),
    );
    await jobDir.create(recursive: true);

    try {
      final logo = await _copyLogo(jobDir);
      final outro = await _createOutroCard(
        directory: jobDir,
        logo: logo,
        userName: userName,
        userImagePath: userImagePath,
      );

      final filter = <String>[
        '[1:v]scale=140:-1,format=rgba,colorchannelmixer=aa=0.88[wm]',
        "[0:v][wm]overlay=x='if(lt(mod(t,8),4),24,W-w-24)':y='if(lt(mod(t,8),4),H-h-24,24)',enable='between(t,0,1e9)',fps=30,format=yuv420p[mainv]",
        '[2:v][mainv]scale2ref=w=main_w:h=main_h[outscaled][mainref]',
        '[outscaled]trim=duration=2.7,setpts=PTS-STARTPTS,fps=30,fade=t=in:st=0:d=0.35,fade=t=out:st=2.35:d=0.35,format=yuv420p[outv]',
        '[mainref][outv]concat=n=2:v=1:a=0[v]',
      ].join(';');

      final command = '-y -i ${_quote(source.path)} '
          '-loop 1 -i ${_quote(logo.path)} '
          '-loop 1 -t 2.7 -i ${_quote(outro.path)} '
          '-filter_complex ${_quote(filter)} '
          '-map "[v]" -map 0:a? -c:v libx264 -preset veryfast -crf 22 '
          '-af apad=pad_dur=2.7 -c:a aac -b:a 128k -movflags +faststart -shortest ${_quote(output.path)}';

      final session = await FFmpegKit.execute(command);
      final code = await session.getReturnCode();
      if (!ReturnCode.isSuccess(code) || !await output.exists()) {
        final logs = await session.getAllLogsAsString();
        throw StateError('Unable to brand downloaded video: $logs');
      }
      return output;
    } finally {
      try {
        await jobDir.delete(recursive: true);
      } catch (_) {}
    }
  }

  static Future<bool> saveToDeviceGallery(File video) async {
    final permission = await PhotoManager.requestPermissionExtend();
    if (!permission.hasAccess) return false;
    final asset = await PhotoManager.editor.saveVideo(
      video,
      title: p.basenameWithoutExtension(video.path),
    );
    return asset != null;
  }
}
