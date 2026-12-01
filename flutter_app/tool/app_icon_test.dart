// Renders the app icon source images into assets/icon/.
//
// Regenerate the icon after changing the design:
//   flutter test tool/app_icon_test.dart --update-goldens
//   <flutter>/bin/cache/dart-sdk/bin/dart run flutter_launcher_icons
//
// (Lives in tool/, so the normal `flutter test` does not run it.)
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_words/core/theme.dart';

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await loader.load();
}

/// Gold double ring + white كَلِمَات (same motif as the splash screen).
class Medallion extends StatelessWidget {
  const Medallion({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _Ring(),
        child: Center(
          child: Text(
            'كَلِمَات',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: AppFonts.arabic,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontSize: size * 0.27,
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}

class _Ring extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = s.shortestSide / 2;
    final p = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(c, r - r * 0.04, p..strokeWidth = r * 0.06);
    canvas.drawCircle(c, r - r * 0.15, p..strokeWidth = r * 0.02);
    final dot = Paint()..color = AppColors.gold;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * (r * 0.905), r * 0.03, dot);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void main() {
  setUp(() => _font('Amiri', ['assets/fonts/Amiri-Regular.ttf', 'assets/fonts/Amiri-Bold.ttf']));

  Future<void> render(WidgetTester tester, Widget w, String file) async {
    tester.view.physicalSize = const Size(1024, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(child: SizedBox(width: 1024, height: 1024, child: w)),
    ));
    await expectLater(find.byType(RepaintBoundary).first, matchesGoldenFile(file));
  }

  testWidgets('full icon (legacy Android + iOS)', (tester) async {
    await render(
      tester,
      Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.2),
            radius: 0.9,
            colors: [Color(0xFF2A8A69), AppColors.green, Color(0xFF16503D)],
            stops: [0, 0.6, 1],
          ),
        ),
        alignment: Alignment.center,
        child: const Medallion(size: 760),
      ),
      '../assets/icon/app_icon.png',
    );
  });

  // flutter_launcher_icons adds a 16% inset on every side, so the medallion
  // fills almost the whole image here and ends up ~62% wide (Android's safe zone is 66%).
  testWidgets('adaptive foreground (transparent)', (tester) async {
    await render(
      tester,
      const Center(child: Medallion(size: 930)),
      '../assets/icon/app_icon_foreground.png',
    );
  });
}
