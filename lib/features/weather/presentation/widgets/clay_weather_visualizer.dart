import 'package:flutter/material.dart';

/// 3D Claymorphic Weather Visualizer
/// Generates realistic 3D soft clay puffy clouds, sun sphere, lightning bolt,
/// and raindrops matching the tactile aesthetic in the reference design.
class ClayWeatherVisualizer extends StatefulWidget {
  final int weatherCode;
  final bool isDay;
  final double size;

  const ClayWeatherVisualizer({
    super.key,
    required this.weatherCode,
    this.isDay = true,
    this.size = 220,
  });

  @override
  State<ClayWeatherVisualizer> createState() => _ClayWeatherVisualizerState();
}

class _ClayWeatherVisualizerState extends State<ClayWeatherVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;
  late final Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -6.0, end: 6.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _floatAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value),
          child: CustomPaint(
            size: Size(widget.size, widget.size * 0.72),
            painter: _ClayWeatherPainter(
              weatherCode: widget.weatherCode,
              isDay: widget.isDay,
              floatValue: _floatAnimation.value,
            ),
          ),
        );
      },
    );
  }
}

class _ClayWeatherPainter extends CustomPainter {
  final int weatherCode;
  final bool isDay;
  final double floatValue;

  _ClayWeatherPainter({
    required this.weatherCode,
    required this.isDay,
    required this.floatValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.52);

    // Weather classification:
    // 1: Thunderstorm
    final isThunder = weatherCode >= 95;
    // 2: Rain / Drizzle
    final isRain = weatherCode >= 51 && weatherCode <= 82;
    // 3: Overcast / Fog
    final isOvercast = weatherCode == 3 || weatherCode == 45 || weatherCode == 48;
    // 4: Clear / Mostly Clear
    final isClear = weatherCode == 0 || weatherCode == 1;

    if (!isDay && isClear) {
      _drawNightMoon(canvas, size, center);
    } else if (isThunder) {
      _drawThunderstorm(canvas, size, center);
    } else if (isRain) {
      _drawRainyScene(canvas, size, center);
    } else if (isOvercast) {
      _drawOvercastScene(canvas, size, center);
    } else {
      // Sunny / Clear with Clouds
      _drawSunnyScene(canvas, size, center);
    }
  }

  // -------------------------------------------------------------
  // SUNNY SCENE: 3D Sun + Fluffy Clay Clouds
  // -------------------------------------------------------------
  void _drawSunnyScene(Canvas canvas, Size size, Offset center) {
    final w = size.width;
    final h = size.height;

    // 1. Glowing 3D Golden Sun sphere (peeking from top-right of main cloud)
    final sunCenter = Offset(w * 0.62, h * 0.36);
    final sunRadius = w * 0.16;

    // Sun drop shadow
    final sunShadowPaint = Paint()
      ..color = const Color(0x30E68A00)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
    canvas.drawCircle(sunCenter + const Offset(0, 6), sunRadius, sunShadowPaint);

    // Sun 3D gradient
    final sunPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.4),
        radius: 0.9,
        colors: const [
          Color(0xFFFFEE66),
          Color(0xFFFFC61A),
          Color(0xFFFF9E00),
          Color(0xFFF28200),
        ],
        stops: const [0.0, 0.45, 0.85, 1.0],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: sunRadius));
    canvas.drawCircle(sunCenter, sunRadius, sunPaint);

    // Sun specular highlight
    final sunHighlightPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.45),
        radius: 0.5,
        colors: [
          Colors.white.withValues(alpha: 0.65),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: sunRadius * 0.6));
    canvas.drawCircle(sunCenter + Offset(-sunRadius * 0.25, -sunRadius * 0.25), sunRadius * 0.55, sunHighlightPaint);

    // 2. Satellite small floating cloud puff on the right
    final satCenter = Offset(w * 0.86, h * 0.52);
    final satRadius = w * 0.09;
    _drawClaySphere(canvas, satCenter, satRadius, baseColor: const Color(0xFFF4F7FB), shadowColor: const Color(0x24204B7A));

    // 3. Main 3D Puffy Clay Cloud cluster
    _drawClayCloudCluster(
      canvas,
      baseCenter: center + const Offset(-10, 8),
      scale: w * 0.34,
      cloudColor: const Color(0xFFFBFDFF),
      shadowColor: const Color(0x28205080),
    );
  }

  // -------------------------------------------------------------
  // THUNDERSTORM SCENE: Lavender/Slate Clouds + 3D Lightning Bolt
  // -------------------------------------------------------------
  void _drawThunderstorm(Canvas canvas, Size size, Offset center) {
    final w = size.width;
    final h = size.height;

    // Satellite cloud puffs
    _drawClaySphere(canvas, Offset(w * 0.16, h * 0.48), w * 0.075,
        baseColor: const Color(0xFFCECCEB), shadowColor: const Color(0x303E3870));
    _drawClaySphere(canvas, Offset(w * 0.84, h * 0.52), w * 0.08,
        baseColor: const Color(0xFFC7C5EA), shadowColor: const Color(0x303E3870));

    // 3D Lightning Bolt striking down
    _draw3DLightningBolt(canvas, Offset(w * 0.52, h * 0.56), w * 0.22);

    // Thunder Cloud cluster (lavender/slate tones)
    _drawClayCloudCluster(
      canvas,
      baseCenter: center + const Offset(-6, -4),
      scale: w * 0.35,
      cloudColor: const Color(0xFFE2E0F5),
      shadowColor: const Color(0x38393566),
      darkPuffColor: const Color(0xFFC2C0E8),
    );
  }

  // -------------------------------------------------------------
  // RAINY SCENE: Minty Clay Clouds + 3D Translucent Raindrops
  // -------------------------------------------------------------
  void _drawRainyScene(Canvas canvas, Size size, Offset center) {
    final w = size.width;
    final h = size.height;

    // Satellite small cloud
    _drawClaySphere(canvas, Offset(w * 0.16, h * 0.48), w * 0.08,
        baseColor: const Color(0xFFD4EAE3), shadowColor: const Color(0x301D5647));
    _drawClaySphere(canvas, Offset(w * 0.84, h * 0.5), w * 0.085,
        baseColor: const Color(0xFFCEE8E0), shadowColor: const Color(0x301D5647));

    // Raindrops falling beneath
    final rainYOffset = (floatValue * 0.75);
    _drawRainDrop(canvas, Offset(w * 0.32, h * 0.78 + rainYOffset), w * 0.024, h * 0.05);
    _drawRainDrop(canvas, Offset(w * 0.44, h * 0.85 + rainYOffset), w * 0.026, h * 0.055);
    _drawRainDrop(canvas, Offset(w * 0.56, h * 0.79 + rainYOffset), w * 0.025, h * 0.052);
    _drawRainDrop(canvas, Offset(w * 0.68, h * 0.86 + rainYOffset), w * 0.023, h * 0.048);
    _drawRainDrop(canvas, Offset(w * 0.78, h * 0.77 + rainYOffset), w * 0.022, h * 0.046);

    // Main Mint/Sage Cloud cluster
    _drawClayCloudCluster(
      canvas,
      baseCenter: center + const Offset(-4, -6),
      scale: w * 0.35,
      cloudColor: const Color(0xFFE8F6F2),
      shadowColor: const Color(0x30185949),
      darkPuffColor: const Color(0xFFCEEDE4),
    );
  }

  // -------------------------------------------------------------
  // OVERCAST SCENE: Puffy Multi-Tone Clay Clouds
  // -------------------------------------------------------------
  void _drawOvercastScene(Canvas canvas, Size size, Offset center) {
    final w = size.width;

    // Background cloud
    _drawClayCloudCluster(
      canvas,
      baseCenter: center + const Offset(20, -12),
      scale: w * 0.30,
      cloudColor: const Color(0xFFD3D8E2),
      shadowColor: const Color(0x28203050),
    );

    // Foreground cloud
    _drawClayCloudCluster(
      canvas,
      baseCenter: center + const Offset(-12, 10),
      scale: w * 0.34,
      cloudColor: const Color(0xFFF2F5FA),
      shadowColor: const Color(0x3025385C),
    );
  }

  // -------------------------------------------------------------
  // NIGHT SCENE: 3D Crescent Moon + Star Spangles
  // -------------------------------------------------------------
  void _drawNightMoon(Canvas canvas, Size size, Offset center) {
    final w = size.width;
    final h = size.height;

    final moonCenter = Offset(w * 0.58, h * 0.38);
    final moonRadius = w * 0.18;

    // Glowing moon shadow
    final moonShadowPaint = Paint()
      ..color = const Color(0x409AA7F5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(moonCenter, moonRadius * 1.1, moonShadowPaint);

    // 3D Crescent Moon using Path clip
    final moonPath = Path()
      ..addOval(Rect.fromCircle(center: moonCenter, radius: moonRadius));
    final cutPath = Path()
      ..addOval(Rect.fromCircle(
        center: moonCenter + Offset(-moonRadius * 0.45, -moonRadius * 0.15),
        radius: moonRadius * 0.88,
      ));
    final crescentPath = Path.combine(PathOperation.difference, moonPath, cutPath);

    final moonPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.4),
        radius: 0.9,
        colors: const [
          Color(0xFFFFFDD6),
          Color(0xFFE8E59A),
          Color(0xFFC4C072),
        ],
      ).createShader(Rect.fromCircle(center: moonCenter, radius: moonRadius));
    canvas.drawPath(crescentPath, moonPaint);

    // Night clouds
    _drawClayCloudCluster(
      canvas,
      baseCenter: center + const Offset(-14, 16),
      scale: w * 0.32,
      cloudColor: const Color(0xFF384370),
      shadowColor: const Color(0x400C1024),
      darkPuffColor: const Color(0xFF2B3356),
    );
  }

  // -------------------------------------------------------------
  // CLAY CLOUD CLUSTER COMPONENT (3 overlapping 3D spheres)
  // -------------------------------------------------------------
  void _drawClayCloudCluster(
    Canvas canvas, {
    required Offset baseCenter,
    required double scale,
    required Color cloudColor,
    required Color shadowColor,
    Color? darkPuffColor,
  }) {
    final c1 = baseCenter + Offset(-scale * 0.52, scale * 0.14);
    final r1 = scale * 0.46;

    final c2 = baseCenter + Offset(scale * 0.50, scale * 0.16);
    final r2 = scale * 0.44;

    final c3 = baseCenter + Offset(0, -scale * 0.18);
    final r3 = scale * 0.58;

    final puffDark = darkPuffColor ?? Color.lerp(cloudColor, const Color(0xFF8E9EB8), 0.22)!;

    // Draw bottom/side spheres first
    _drawClaySphere(canvas, c1, r1, baseColor: puffDark, shadowColor: shadowColor);
    _drawClaySphere(canvas, c2, r2, baseColor: puffDark, shadowColor: shadowColor);

    // Draw main center sphere on top
    _drawClaySphere(canvas, c3, r3, baseColor: cloudColor, shadowColor: shadowColor);

    // Smooth pill bridge at the bottom to connect the spheres naturally
    final bridgeRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: baseCenter + Offset(0, scale * 0.24),
        width: scale * 1.34,
        height: scale * 0.44,
      ),
      Radius.circular(scale * 0.22),
    );

    final bridgePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          cloudColor,
          puffDark,
        ],
      ).createShader(bridgeRect.outerRect);

    canvas.drawRRect(bridgeRect, bridgePaint);
  }

  // -------------------------------------------------------------
  // CLAY 3D SPHERE HELPER (With diffuse shading & specular light)
  // -------------------------------------------------------------
  void _drawClaySphere(
    Canvas canvas,
    Offset c,
    double r, {
    required Color baseColor,
    required Color shadowColor,
  }) {
    // 1. Ambient drop shadow under the sphere
    final shadowPaint = Paint()
      ..color = shadowColor
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.35);
    canvas.drawCircle(c + Offset(0, r * 0.18), r * 0.95, shadowPaint);

    // 2. 3D Radial shading
    final spherePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.42),
        radius: 0.9,
        colors: [
          Colors.white,
          baseColor,
          Color.lerp(baseColor, const Color(0xFF6B7E9C), 0.28)!,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, spherePaint);

    // 3. Specular highlight
    final highlightPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.45),
        radius: 0.5,
        colors: [
          Colors.white.withValues(alpha: 0.7),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: c, radius: r * 0.6));
    canvas.drawCircle(c + Offset(-r * 0.22, -r * 0.24), r * 0.52, highlightPaint);
  }

  // -------------------------------------------------------------
  // 3D LIGHTNING BOLT HELPER
  // -------------------------------------------------------------
  void _draw3DLightningBolt(Canvas canvas, Offset origin, double size) {
    final path = Path();
    // Bolt polygon points
    path.moveTo(origin.dx, origin.dy - size * 0.4);
    path.lineTo(origin.dx + size * 0.34, origin.dy - size * 0.4);
    path.lineTo(origin.dx + size * 0.05, origin.dy);
    path.lineTo(origin.dx + size * 0.32, origin.dy);
    path.lineTo(origin.dx - size * 0.28, origin.dy + size * 0.72);
    path.lineTo(origin.dx - size * 0.08, origin.dy + size * 0.14);
    path.lineTo(origin.dx - size * 0.30, origin.dy + size * 0.14);
    path.close();

    // Shadow
    final shadowPaint = Paint()
      ..color = const Color(0x50F5B800)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawPath(path.shift(const Offset(0, 4)), shadowPaint);

    // 3D Gradient
    final boltPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFF766),
          Color(0xFFFFDF00),
          Color(0xFFFFB700),
        ],
      ).createShader(path.getBounds());

    canvas.drawPath(path, boltPaint);
  }

  // -------------------------------------------------------------
  // 3D TEARDROP RAINDROP HELPER
  // -------------------------------------------------------------
  void _drawRainDrop(Canvas canvas, Offset top, double w, double h) {
    final path = Path();
    path.moveTo(top.dx, top.dy);
    path.cubicTo(
      top.dx + w * 0.6,
      top.dy + h * 0.4,
      top.dx + w * 0.8,
      top.dy + h * 0.8,
      top.dx,
      top.dy + h,
    );
    path.cubicTo(
      top.dx - w * 0.8,
      top.dy + h * 0.8,
      top.dx - w * 0.6,
      top.dy + h * 0.4,
      top.dx,
      top.dy,
    );
    path.close();

    // Drop shadow
    final dropShadow = Paint()
      ..color = const Color(0x30104838)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(path.shift(const Offset(0, 2)), dropShadow);

    // Glossy gradient
    final dropPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.95),
          const Color(0xFF6BD1BA).withValues(alpha: 0.85),
          const Color(0xFF2CA888),
        ],
      ).createShader(path.getBounds());

    canvas.drawPath(path, dropPaint);
  }

  @override
  bool shouldRepaint(covariant _ClayWeatherPainter oldDelegate) {
    return oldDelegate.weatherCode != weatherCode ||
        oldDelegate.isDay != isDay ||
        oldDelegate.floatValue != floatValue;
  }
}
