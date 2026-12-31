import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kampustrade/widgets/kampustrade_logo.dart';

/// Run once to export crisp Android mipmap, Web favicon/PWA, and report PNG icons
/// directly from KampusTradeLogoPainter (zero extra packages needed):
///   flutter test tool/generate_icons_test.dart
Future<void> _renderLogoPng({
  required String relativePath,
  required int size,
  double paddingRatio = 0.08,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final s = size.toDouble();

  // Solid pure white square backdrop (adapts cleanly to Android masks & favicons)
  canvas.drawRect(
    Rect.fromLTWH(0, 0, s, s),
    Paint()..color = Colors.white,
  );

  final pad = s * paddingRatio;
  final inner = s - (pad * 2);
  canvas.save();
  canvas.translate(pad, pad);
  const KampusTradeLogoPainter(
    surfaceCutoutColor: Colors.white,
    paintBackdrop: false,
  ).paint(canvas, Size(inner, inner));
  canvas.restore();

  final picture = recorder.endRecording();
  final image = await picture.toImage(size, size);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  if (byteData == null) {
    throw StateError('Failed to encode PNG for $relativePath');
  }

  final file = File(relativePath);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(byteData.buffer.asUint8List());
}

void main() {
  testWidgets('Generate Android, Web, and Report KampusTrade PNG icons',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      // Android Launcher Icons
      await _renderLogoPng(
        relativePath: 'android/app/src/main/res/mipmap-mdpi/ic_launcher.png',
        size: 48,
      );
      await _renderLogoPng(
        relativePath: 'android/app/src/main/res/mipmap-hdpi/ic_launcher.png',
        size: 72,
      );
      await _renderLogoPng(
        relativePath: 'android/app/src/main/res/mipmap-xhdpi/ic_launcher.png',
        size: 96,
      );
      await _renderLogoPng(
        relativePath: 'android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png',
        size: 144,
      );
      await _renderLogoPng(
        relativePath: 'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png',
        size: 192,
      );

      // Web Favicon & PWA Icons
      await _renderLogoPng(
        relativePath: 'web/favicon.png',
        size: 64,
        paddingRatio: 0.04,
      );
      await _renderLogoPng(
        relativePath: 'web/icons/Icon-192.png',
        size: 192,
      );
      await _renderLogoPng(
        relativePath: 'web/icons/Icon-512.png',
        size: 512,
      );
      await _renderLogoPng(
        relativePath: 'web/icons/Icon-maskable-192.png',
        size: 192,
        paddingRatio: 0.16,
      );
      await _renderLogoPng(
        relativePath: 'web/icons/Icon-maskable-512.png',
        size: 512,
        paddingRatio: 0.16,
      );

      // Standalone High-Res PNG for Report / Slides
      await _renderLogoPng(
        relativePath: 'assets/images/kampustrade_logo.png',
        size: 512,
      );
    });

    expect(File('assets/images/kampustrade_logo.png').existsSync(), isTrue);
    expect(
      File('android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png')
          .existsSync(),
      isTrue,
    );
    expect(File('web/favicon.png').existsSync(), isTrue);
  });
}
