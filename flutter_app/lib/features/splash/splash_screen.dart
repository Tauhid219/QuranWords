import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../state/providers.dart';
import '../home/home_screen.dart';

/// How long the splash stays at least (tests override this with zero).
final splashDurationProvider =
    Provider<Duration>((ref) => const Duration(milliseconds: 4000));

/// Animated welcome screen. Content loads in the background meanwhile;
/// then it fades into the home screen.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..forward();

  // Staggered parts of the animation.
  late final _ring = CurvedAnimation(
      parent: _c, curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack));
  late final _word = CurvedAnimation(
      parent: _c, curve: const Interval(0.2, 0.55, curve: Curves.easeOut));
  late final _title = CurvedAnimation(
      parent: _c, curve: const Interval(0.4, 0.75, curve: Curves.easeOutCubic));
  late final _ayah = CurvedAnimation(
      parent: _c, curve: const Interval(0.65, 1.0, curve: Curves.easeOut));

  @override
  void initState() {
    super.initState();
    _goHomeWhenReady();
  }

  Future<void> _goHomeWhenReady() async {
    final minimum = ref.read(splashDurationProvider);
    await Future.wait([
      Future<void>.delayed(minimum),
      // Start loading words now; don't wait longer than a few seconds.
      ref
          .read(contentProvider.future)
          .then((_) {}, onError: (_) {})
          .timeout(const Duration(seconds: 5), onTimeout: () {}),
      ref
          .read(progressProvider.future)
          .then((_) {}, onError: (_) {})
          .timeout(const Duration(seconds: 5), onTimeout: () {}),
    ]);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, _, _) => const HomeScreen(),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.25),
              radius: 1.1,
              colors: [Color(0xFF2A8A69), AppColors.green, Color(0xFF123F30)],
              stops: [0, 0.55, 1],
            ),
          ),
          child: Stack(
            fit: StackFit.expand, // fill the whole screen, not just the text width
            children: [
              // Faint eight-pointed star pattern in the background.
              Positioned.fill(
                child: FadeTransition(
                  opacity: _word,
                  child: CustomPaint(painter: _StarPatternPainter()),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    ScaleTransition(
                      scale: _ring,
                      child: _Medallion(wordOpacity: _word),
                    ),
                    const SizedBox(height: 36),
                    FadeTransition(
                      opacity: _title,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 0.4),
                          end: Offset.zero,
                        ).animate(_title),
                        child: const Column(
                          children: [
                            Text(
                              'QuranWords',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'কুরআনের শব্দ শিখি, প্রতিদিন',
                              style: TextStyle(
                                color: Color(0xFFE9DDBB),
                                fontSize: 17,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(flex: 3),
                    FadeTransition(
                      opacity: _ayah,
                      child: const Padding(
                        padding: EdgeInsets.fromLTRB(24, 0, 24, 28),
                        child: Column(
                          children: [
                            Text(
                              'وَلَقَدْ يَسَّرْنَا ٱلْقُرْءَانَ لِلذِّكْرِ',
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppFonts.arabic,
                                color: AppColors.gold,
                                fontSize: 22,
                                height: 1.8,
                              ),
                            ),
                            Text(
                              // Wording from Sabir sir's document.
                              'আমি কোরআনকে সহজ করে দিয়েছি বোঝার জন্যে',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'সূরা আল-কামার · ৫৪:১৭',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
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
          ),
        ),
      ),
    );
  }
}

/// Gold double ring with the Arabic word كَلِمَات in the middle.
class _Medallion extends StatelessWidget {
  const _Medallion({required this.wordOpacity});
  final Animation<double> wordOpacity;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      height: 190,
      child: CustomPaint(
        painter: _RingPainter(),
        child: Center(
          child: FadeTransition(
            opacity: wordOpacity,
            child: const Text(
              'كَلِمَات',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: AppFonts.arabic,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontSize: 50,
                height: 1.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;

    canvas.drawCircle(
      center,
      r - 4,
      Paint()..color = Colors.white.withValues(alpha: 0.06),
    );
    final gold = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, r - 3, gold..strokeWidth = 3);
    canvas.drawCircle(center, r - 13, gold..strokeWidth = 1);

    // Small gold dots around the ring.
    final dot = Paint()..color = AppColors.gold;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawCircle(
        center + Offset(math.cos(a), math.sin(a)) * (r - 8),
        2,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Very faint repeating eight-pointed stars (Islamic geometric feel).
class _StarPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const step = 72.0;
    const s = 16.0;

    for (var y = -step / 2; y < size.height + step; y += step) {
      for (var x = -step / 2; x < size.width + step; x += step) {
        final c = Offset(x, y);
        // Two overlapping squares = eight-pointed star.
        canvas.drawRect(Rect.fromCenter(center: c, width: s * 2, height: s * 2), paint);
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(math.pi / 4);
        canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: s * 2, height: s * 2), paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
