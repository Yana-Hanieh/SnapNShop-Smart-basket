import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'auth_screen.dart';

/// Screen 01 - Splash ("Spot the snap").
///
/// Animation (about 3.6 seconds):
///   1. ZOOM IN  - the whole scene zooms into the camera icon in the middle,
///                 the viewfinder tightens, then a small "flash" happens.
///   2. ZOOM OUT - the scene zooms back out, the "Got it!" chip pops up and the
///                 SnapNShop name card slides in from the bottom.
///   3. After a short pause the app fades to the login screen.
/// Tap anywhere to skip.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Where the camera icon sits on the screen (fraction of the height).
  static const double _cameraY = 0.44;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  // --- the zoom: in (32%), hold (8%), out (40%), rest (20%) ---
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: 3.6)
          .chain(CurveTween(curve: Curves.easeInOutCubic)),
      weight: 32,
    ),
    TweenSequenceItem(tween: ConstantTween(3.6), weight: 8),
    TweenSequenceItem(
      tween: Tween(begin: 3.6, end: 1.0)
          .chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 40,
    ),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 20),
  ]).animate(_c);

  // viewfinder size: starts wide, closes in while zooming, opens again
  late final Animation<double> _bracketSize = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 190.0, end: 134.0)
          .chain(CurveTween(curve: Curves.easeInOutCubic)),
      weight: 32,
    ),
    TweenSequenceItem(tween: ConstantTween(134.0), weight: 8),
    TweenSequenceItem(
      tween: Tween(begin: 134.0, end: 176.0)
          .chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 40,
    ),
    TweenSequenceItem(tween: ConstantTween(176.0), weight: 20),
  ]).animate(_c);

  // the product tiles fade back while we are zoomed in
  late final Animation<double> _tilesOpacity = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.15), weight: 32),
    TweenSequenceItem(tween: ConstantTween(0.15), weight: 8),
    TweenSequenceItem(tween: Tween(begin: 0.15, end: 1.0), weight: 40),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 20),
  ]).animate(_c);

  // white camera flash at the moment of the "snap"
  late final Animation<double> _flash = TweenSequence<double>([
    TweenSequenceItem(tween: ConstantTween(0.0), weight: 29),
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.85), weight: 5),
    TweenSequenceItem(tween: Tween(begin: 0.85, end: 0.0), weight: 12),
    TweenSequenceItem(tween: ConstantTween(0.0), weight: 54),
  ]).animate(_c);

  // "Got it!" chip pops
  late final Animation<double> _chip = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.42, 0.60, curve: Curves.elasticOut),
  );

  // name card slides up
  late final Animation<double> _card = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.60, 0.85, curve: Curves.easeOutCubic),
  );

  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(() async {
      await Future.delayed(const Duration(milliseconds: 500));
      _goNext();
    });
  }

  void _goNext() {
    if (_leaving || !mounted) return;
    _leaving = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, _, _) => const AuthScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SnColors.background,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _goNext,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final h = box.maxHeight;
            return AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final double chipScale = _chip.value.clamp(0.0, 1.3).toDouble();
                return Stack(
                  children: [
                    // ---- the zooming scene ----
                    ClipRect(
                      child: Transform.scale(
                        scale: _scale.value,
                        alignment: const FractionalOffset(0.5, _cameraY),
                        child: SizedBox(
                          width: w,
                          height: h,
                          child: Stack(
                            children: [
                              Opacity(
                                opacity: _tilesOpacity.value,
                                child: _TileGrid(width: w, height: h),
                              ),
                              Positioned(
                                left: w / 2 - 120,
                                top: h * _cameraY - 120,
                                width: 240,
                                height: 240,
                                child: Stack(
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.none,
                                  children: [
                                    SizedBox(
                                      width: _bracketSize.value,
                                      height: _bracketSize.value,
                                      child: CustomPaint(
                                        painter: _BracketPainter(SnColors.green),
                                      ),
                                    ),
                                    const _AppIcon(size: 92),
                                    Transform.translate(
                                      offset: Offset(
                                        _bracketSize.value / 2 - 14,
                                        -_bracketSize.value / 2 + 22,
                                      ),
                                      child: Transform.scale(
                                        scale: chipScale,
                                        child: Opacity(
                                          opacity: chipScale.clamp(0.0, 1.0).toDouble(),
                                          child: const _GotItChip(),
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
                    ),
                    // ---- name card (not zoomed) ----
                    Positioned(
                      left: w * 0.05,
                      right: w * 0.05,
                      top: h * 0.775 + (1 - _card.value) * 50,
                      child: Opacity(
                        opacity: _card.value,
                        child: const _NameCard(),
                      ),
                    ),
                    // ---- camera flash ----
                    IgnorePointer(
                      child: Container(
                        color: Colors.white.withValues(alpha: _flash.value),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Background grid of pastel product tiles
// ---------------------------------------------------------------------------

enum _Glyph { leaf, egg, fish, apple, milk, cheese, bread }

class _TileSpec {
  final double x; // fraction of width (centre)
  final double y; // fraction of height (centre)
  final Color color;
  final _Glyph glyph;
  final double angle; // degrees

  const _TileSpec(this.x, this.y, this.color, this.glyph, this.angle);
}

const _green = Color(0xFFE3EBD6);
const _peach = Color(0xFFF9E8C8);
const _blue = Color(0xFFE2EAF4);
const _lilac = Color(0xFFE9E2F1);
const _rose = Color(0xFFF1E1D6);

// cols at 0.13 / 0.375 / 0.61 / 0.86 ; rows at 0.12 ... 0.72
const List<_TileSpec> _tiles = [
  // row 1
  _TileSpec(0.13, 0.12, _green, _Glyph.leaf, -6),
  _TileSpec(0.375, 0.11, _peach, _Glyph.egg, 3),
  _TileSpec(0.61, 0.13, _blue, _Glyph.fish, -3),
  _TileSpec(0.86, 0.12, _green, _Glyph.apple, 6),
  // row 2
  _TileSpec(0.13, 0.235, _peach, _Glyph.milk, 4),
  _TileSpec(0.375, 0.245, _peach, _Glyph.cheese, -5),
  _TileSpec(0.61, 0.23, _lilac, _Glyph.egg, 5),
  _TileSpec(0.86, 0.24, _blue, _Glyph.fish, -4),
  // row 3 (sides only, the camera sits in the middle)
  _TileSpec(0.13, 0.35, _blue, _Glyph.egg, 5),
  _TileSpec(0.86, 0.35, _peach, _Glyph.egg, -4),
  // row 4
  _TileSpec(0.13, 0.475, _peach, _Glyph.apple, -3),
  _TileSpec(0.86, 0.475, _rose, _Glyph.egg, 4),
  // row 5
  _TileSpec(0.13, 0.595, _lilac, _Glyph.apple, 5),
  _TileSpec(0.375, 0.595, _green, _Glyph.apple, -5),
  _TileSpec(0.61, 0.595, _blue, _Glyph.fish, 3),
  _TileSpec(0.86, 0.595, _rose, _Glyph.egg, -6),
  // row 6
  _TileSpec(0.14, 0.715, _lilac, _Glyph.egg, 6),
  _TileSpec(0.38, 0.72, _peach, _Glyph.bread, -4),
  _TileSpec(0.615, 0.715, _green, _Glyph.milk, 5),
  _TileSpec(0.86, 0.72, _green, _Glyph.cheese, -5),
];

class _TileGrid extends StatelessWidget {
  final double width;
  final double height;

  const _TileGrid({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final size = width * 0.2;
    return Stack(
      children: [
        for (final t in _tiles)
          Positioned(
            left: width * t.x - size / 2,
            top: height * t.y - size / 2,
            width: size,
            height: size,
            child: Transform.rotate(
              angle: t.angle * math.pi / 180,
              child: Container(
                decoration: BoxDecoration(
                  color: t.color,
                  borderRadius: BorderRadius.circular(size * 0.28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(child: _glyphWidget(t.glyph, size * 0.46)),
              ),
            ),
          ),
      ],
    );
  }
}

Widget _glyphWidget(_Glyph g, double size) {
  const c = SnColors.charcoal;
  switch (g) {
    case _Glyph.leaf:
      return Icon(Icons.eco_outlined, size: size, color: c);
    case _Glyph.egg:
      return Icon(Icons.egg_outlined, size: size, color: c);
    case _Glyph.fish:
      return Icon(Icons.set_meal_outlined, size: size, color: c);
    case _Glyph.milk:
      return Icon(Icons.local_drink_outlined, size: size, color: c);
    case _Glyph.bread:
      return Icon(Icons.bakery_dining_outlined, size: size, color: c);
    case _Glyph.apple:
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _LinePainter(_applePath)),
      );
    case _Glyph.cheese:
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _LinePainter(_cheesePath)),
      );
  }
}

/// Small outline drawings for the two glyphs Material Icons does not have.
typedef _PathBuilder = Path Function(Size s);

Path _applePath(Size s) {
  final w = s.width, h = s.height;
  return Path()
    ..moveTo(w * .5, h * .30)
    ..cubicTo(w * .20, h * .15, w * .05, h * .50, w * .25, h * .80)
    ..cubicTo(w * .35, h * .95, w * .45, h * .90, w * .5, h * .88)
    ..cubicTo(w * .55, h * .90, w * .65, h * .95, w * .75, h * .80)
    ..cubicTo(w * .95, h * .50, w * .80, h * .15, w * .5, h * .30)
    ..moveTo(w * .5, h * .30)
    ..quadraticBezierTo(w * .5, h * .15, w * .6, h * .06);
}

Path _cheesePath(Size s) {
  final w = s.width, h = s.height;
  return Path()
    ..moveTo(w * .08, h * .72)
    ..lineTo(w * .20, h * .32)
    ..lineTo(w * .92, h * .50)
    ..lineTo(w * .92, h * .72)
    ..close()
    ..moveTo(w * .08, h * .72)
    ..lineTo(w * .92, h * .50)
    ..addOval(Rect.fromCircle(center: Offset(w * .62, h * .62), radius: w * .045))
    ..addOval(Rect.fromCircle(center: Offset(w * .38, h * .66), radius: w * .035));
}

class _LinePainter extends CustomPainter {
  final _PathBuilder builder;

  _LinePainter(this.builder);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SnColors.charcoal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(builder(size), paint);
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => false;
}

// ---------------------------------------------------------------------------
// Centre: app icon + viewfinder + "Got it!" chip
// ---------------------------------------------------------------------------

class _AppIcon extends StatelessWidget {
  final double size;

  const _AppIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFF1E7D6),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.66,
            height: size * 0.66,
            decoration: BoxDecoration(
              color: SnColors.charcoal,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF8E7CB0), width: 3),
            ),
            child: Icon(
              Icons.shopping_basket_outlined,
              size: size * 0.36,
              color: Colors.white,
            ),
          ),
          // little "lens" dot, top right
          Positioned(
            top: size * 0.14,
            right: size * 0.14,
            child: Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: SnColors.charcoal,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GotItChip extends StatelessWidget {
  const _GotItChip();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.07,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFFFD67E),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Got it!', style: snText(11, weight: FontWeight.w800)),
            const SizedBox(width: 3),
            const Icon(Icons.check, size: 12, color: SnColors.charcoal),
          ],
        ),
      ),
    );
  }
}

class _BracketPainter extends CustomPainter {
  final Color color;

  _BracketPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    final w = size.width, h = size.height;
    final len = w * 0.22;
    final r = w * 0.10;
    final path = Path()
      ..moveTo(0, len)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(len, 0)
      ..moveTo(w - len, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, len)
      ..moveTo(w, h - len)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(w - len, h)
      ..moveTo(len, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..lineTo(0, h - len);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BracketPainter old) => old.color != color;
}

// ---------------------------------------------------------------------------
// Name card: Snap [N] Shop
// ---------------------------------------------------------------------------

class _NameCard extends StatelessWidget {
  const _NameCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('Snap', style: snText(32, weight: FontWeight.w800)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD67E),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('N', style: snText(30, weight: FontWeight.w800)),
              ),
              const SizedBox(width: 8),
              Text(
                'Shop',
                style: snText(32, weight: FontWeight.w800, color: SnColors.green),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Shopping at the speed of a snap.',
            style: snText(14, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
