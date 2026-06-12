import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Helper method to draw a flat 3D isometric box at a given offset
void _drawFlat3DBox(Canvas canvas, Offset center, double sizeX, double sizeY, double height3D, Color baseColor, {bool hasTape = false, double tapeWidth = 3.0}) {
  final shadowPaint = Paint()
    ..color = Colors.black.withOpacity(0.08)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
  canvas.drawOval(
    Rect.fromCenter(center: Offset(center.dx, center.dy + sizeY/2 + height3D), width: sizeX * 1.2, height: sizeY * 0.4),
    shadowPaint,
  );

  final topRect = Rect.fromCenter(center: center, width: sizeX, height: sizeY);
  final topPaint = Paint()
    ..shader = LinearGradient(
      colors: [baseColor.withOpacity(0.95), baseColor.withOpacity(0.8)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(topRect);
  
  final frontRect = Rect.fromLTRB(center.dx - sizeX/2, center.dy, center.dx + sizeX/2, center.dy + height3D);
  final frontPaint = Paint()
    ..shader = LinearGradient(
      colors: [baseColor.withOpacity(0.7), baseColor.withOpacity(0.5)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(frontRect);

  final sidePath = Path()
    ..moveTo(center.dx + sizeX/2, center.dy)
    ..lineTo(center.dx + sizeX/2, center.dy + height3D)
    ..lineTo(center.dx + sizeX/2 + sizeX*0.1, center.dy + height3D - sizeY*0.1)
    ..lineTo(center.dx + sizeX/2 + sizeX*0.1, center.dy - sizeY*0.1)
    ..close();
  final sidePaint = Paint()
    ..shader = LinearGradient(
      colors: [baseColor.withOpacity(0.85), baseColor.withOpacity(0.65)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(sidePath.getBounds());

  // Top Face
  canvas.drawRRect(RRect.fromRectAndRadius(topRect, const Radius.circular(1.5)), topPaint);
  
  // Front Face
  canvas.drawRect(frontRect, frontPaint);
  
  // Side/Depth Face
  canvas.drawPath(sidePath, sidePaint);

  // Box border highlights
  final borderPaint = Paint()
    ..color = Colors.white.withOpacity(0.12)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;
  canvas.drawRect(topRect, borderPaint);
  canvas.drawRect(frontRect, borderPaint);

  // Cardboard Sealing Tape Detail
  if (hasTape) {
    final tapeColor = AppTheme.primaryColor.withOpacity(0.8);
    final tapeTopRect = Rect.fromCenter(center: center, width: tapeWidth, height: sizeY);
    canvas.drawRect(tapeTopRect, Paint()..color = tapeColor);
    final tapeFrontRect = Rect.fromLTRB(center.dx - tapeWidth/2, center.dy, center.dx + tapeWidth/2, center.dy + height3D * 0.7);
    canvas.drawRect(tapeFrontRect, Paint()..color = tapeColor.withOpacity(0.75));
  }
}

// 1. Trucks: Electric Cargo Truck + Floating/Loading Packages (Flat 3D Style)
class TruckAnimationWidget extends StatefulWidget {
  final double height;
  const TruckAnimationWidget({Key? key, this.height = 75.0}) : super(key: key);

  @override
  State<TruckAnimationWidget> createState() => _TruckAnimationWidgetState();
}

class _TruckAnimationWidgetState extends State<TruckAnimationWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final bounce = math.sin(_controller.value * math.pi * 6) * 1.0;
        final rotation = _controller.value * 2 * math.pi;

        return CustomPaint(
          size: Size(130, widget.height),
          painter: _TruckLoaderPainter(
            bounceY: bounce,
            wheelRotation: rotation,
            animValue: _controller.value,
            isDark: isDark,
          ),
        );
      },
    );
  }
}

class _TruckLoaderPainter extends CustomPainter {
  final double bounceY;
  final double wheelRotation;
  final double animValue;
  final bool isDark;

  _TruckLoaderPainter({
    required this.bounceY,
    required this.wheelRotation,
    required this.animValue,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 10 + bounceY;

    // Helper: project 3D isometric coordinates
    Offset isoProject(double x, double y, double z) {
      const double cos30 = 0.866;
      const double sin30 = 0.5;
      double sx = cx + (x - y) * cos30;
      double sy = cy + (x + y) * sin30 - z;
      return Offset(sx, sy);
    }

    // Helper: draw face with shader/solid color and borders
    void drawIsoFace(List<Offset> points, Color color, {Color? borderColor, double borderWidth = 1.0, Shader? shader}) {
      final path = Path()..moveTo(points[0].dx, points[0].dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      path.close();

      final paint = Paint()..style = PaintingStyle.fill;
      if (shader != null) {
        paint.shader = shader;
      } else {
        paint.color = color;
      }
      canvas.drawPath(path, paint);

      if (borderColor != null) {
        final borderPaint = Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth;
        canvas.drawPath(path, borderPaint);
      }
    }

    // 1. Realistic blurred shadow on the ground z = 0
    final shadowPaint = Paint()
      ..color = isDark ? Colors.black.withOpacity(0.55) : Colors.black.withOpacity(0.09)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);
    final shadowPath = Path()
      ..moveTo(isoProject(-28, -12, 0).dx, isoProject(-28, -12, 0).dy)
      ..lineTo(isoProject(32, -12, 0).dx, isoProject(32, -12, 0).dy)
      ..lineTo(isoProject(32, 12, 0).dx, isoProject(32, 12, 0).dy)
      ..lineTo(isoProject(-28, 12, 0).dx, isoProject(-28, 12, 0).dy)
      ..close();
    canvas.drawPath(shadowPath, shadowPaint);

    // 2. Headlight glow beam (yellow-transparent gradient projected on road)
    final lightStart = isoProject(28, 0, 9);
    final lightEnd = isoProject(58, 0, 0);
    final lightRect = Rect.fromPoints(lightStart, lightEnd);
    final lightPaint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.yellow.withOpacity(0.35), Colors.transparent],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(lightRect);
    
    final lightPath = Path()
      ..moveTo(isoProject(28, -6, 9).dx, isoProject(28, -6, 9).dy)
      ..lineTo(isoProject(28, 6, 9).dx, isoProject(28, 6, 9).dy)
      ..lineTo(isoProject(58, 18, 0).dx, isoProject(58, 18, 0).dy)
      ..lineTo(isoProject(58, -18, 0).dx, isoProject(58, -18, 0).dy)
      ..close();
    canvas.drawPath(lightPath, lightPaint);

    // 3. Draw Cargo Container
    // Back x = -24, Front x = 10, Width y = -10 to 10, Bottom z = 9, Top z = 33
    final Color containerSideBase = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final Color containerTopBase = isDark ? const Color(0xFF334155) : Colors.white;
    final Color containerBackBase = isDark ? const Color(0xFF0F172A) : const Color(0xFF94A3B8);

    // Shaders for Container faces
    final containerSideShader = LinearGradient(
      colors: [containerSideBase, containerSideBase.withOpacity(0.7)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromPoints(isoProject(-24, 10, 33), isoProject(10, 10, 9)));

    final containerTopShader = LinearGradient(
      colors: [containerTopBase, containerTopBase.withOpacity(0.85)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromPoints(isoProject(-24, -10, 33), isoProject(10, 10, 33)));

    final containerBackShader = LinearGradient(
      colors: [containerBackBase, containerBackBase.withOpacity(0.75)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromPoints(isoProject(-24, -10, 33), isoProject(-24, 10, 9)));

    // Draw Top Face
    drawIsoFace([
      isoProject(-24, -10, 33),
      isoProject(10, -10, 33),
      isoProject(10, 10, 33),
      isoProject(-24, 10, 33),
    ], Colors.grey, shader: containerTopShader, borderColor: Colors.white.withOpacity(0.12));

    // Draw Side Face (at y = 10)
    drawIsoFace([
      isoProject(-24, 10, 9),
      isoProject(10, 10, 9),
      isoProject(10, 10, 33),
      isoProject(-24, 10, 33),
    ], Colors.grey, shader: containerSideShader, borderColor: Colors.white.withOpacity(0.08));

    // Draw Back Face (at x = -24)
    drawIsoFace([
      isoProject(-24, -10, 9),
      isoProject(-24, 10, 9),
      isoProject(-24, 10, 33),
      isoProject(-24, -10, 33),
    ], Colors.grey, shader: containerBackShader, borderColor: Colors.white.withOpacity(0.08));

    // Logo brand stripe on container side
    final logoShader = const LinearGradient(
      colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    ).createShader(Rect.fromPoints(isoProject(-20, 10.1, 20), isoProject(6, 10.1, 15)));
    drawIsoFace([
      isoProject(-20, 10.1, 15),
      isoProject(6, 10.1, 15),
      isoProject(6, 10.1, 20),
      isoProject(-20, 10.1, 20),
    ], Colors.blue, shader: logoShader);

    // Corrugation ridges details on container side face
    final ridgePaint = Paint()
      ..color = isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.05)
      ..strokeWidth = 1.2;
    final ridgeHighlight = Paint()
      ..color = isDark ? Colors.black26 : Colors.white60
      ..strokeWidth = 1.0;
    
    for (double x = -20; x <= 6; x += 4.5) {
      final pBot = isoProject(x, 10.1, 9.5);
      final pTop = isoProject(x, 10.1, 32.5);
      canvas.drawLine(pBot, pTop, ridgePaint);
      canvas.drawLine(Offset(pBot.dx + 0.6, pBot.dy + 0.3), Offset(pTop.dx + 0.6, pTop.dy + 0.3), ridgeHighlight);
    }

    // 4. Draw Cabin (facing +x)
    // Back x = 10, Front x = 28, Width y = -9 to 9, Bottom z = 7, Top z = 24
    final Color cabinSideBase = const Color(0xFF2563EB);
    final Color cabinTopBase = const Color(0xFF60A5FA);
    final Color cabinFrontBase = const Color(0xFF1D4ED8);

    final cabinSideShader = LinearGradient(
      colors: [cabinSideBase, const Color(0xFF1D4ED8)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromPoints(isoProject(10, 9, 24), isoProject(28, 9, 7)));

    final cabinTopShader = LinearGradient(
      colors: [cabinTopBase, cabinSideBase],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromPoints(isoProject(10, -9, 24), isoProject(23, 9, 24)));

    final cabinFrontShader = LinearGradient(
      colors: [cabinFrontBase, const Color(0xFF1E3A8A)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromPoints(isoProject(28, -9, 15), isoProject(28, 9, 7)));

    // Cabin Side Face
    drawIsoFace([
      isoProject(10, 9, 7),
      isoProject(28, 9, 7),
      isoProject(28, 9, 15),
      isoProject(23, 9, 24),
      isoProject(10, 9, 24),
    ], Colors.blue, shader: cabinSideShader, borderColor: Colors.white.withOpacity(0.12));

    // Cabin Top Face
    drawIsoFace([
      isoProject(10, -9, 24),
      isoProject(23, -9, 24),
      isoProject(23, 9, 24),
      isoProject(10, 9, 24),
    ], Colors.blue, shader: cabinTopShader, borderColor: Colors.white.withOpacity(0.12));

    // Cabin Front Face (Grille Nose)
    drawIsoFace([
      isoProject(28, -9, 7),
      isoProject(28, 9, 7),
      isoProject(28, 9, 15),
      isoProject(28, -9, 15),
    ], Colors.blue, shader: cabinFrontShader, borderColor: Colors.white.withOpacity(0.08));

    // Windshield (glass reflection)
    final glassShader = LinearGradient(
      colors: [const Color(0xFFBAE6FD), const Color(0xFF0891B2)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromPoints(isoProject(28, -9, 15), isoProject(23, 9, 24)));
    drawIsoFace([
      isoProject(28, -8.2, 14.5),
      isoProject(28, 8.2, 14.5),
      isoProject(23, 8.2, 23.5),
      isoProject(23, -8.2, 23.5),
    ], Colors.cyan, shader: glassShader, borderColor: Colors.white.withOpacity(0.3));

    // Side Window (on Cabin Side Face)
    final windowShader = LinearGradient(
      colors: [const Color(0xFF0F172A), const Color(0xFF334155)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromPoints(isoProject(12, 9.1, 22), isoProject(21, 9.1, 14)));
    drawIsoFace([
      isoProject(12, 9.1, 14),
      isoProject(21, 9.1, 14),
      isoProject(20, 9.1, 22),
      isoProject(12, 9.1, 22),
    ], Colors.black, shader: windowShader, borderColor: Colors.white.withOpacity(0.1));

    // Grille details on front nose
    drawIsoFace([
      isoProject(28.1, -6, 8),
      isoProject(28.1, 6, 8),
      isoProject(28.1, 6, 12),
      isoProject(28.1, -6, 12),
    ], Colors.black);

    // Headlights (LED Glow Bulbs)
    canvas.drawCircle(isoProject(28.1, -7, 10.5), 1.8, Paint()..color = const Color(0xFFFDE047));
    canvas.drawCircle(isoProject(28.1, 7, 10.5), 1.8, Paint()..color = const Color(0xFFFDE047));

    // Front Bumper (dark charcoal)
    drawIsoFace([
      isoProject(29, -9.5, 4),
      isoProject(29, 9.5, 4),
      isoProject(29, 9.5, 7),
      isoProject(29, -9.5, 7),
    ], const Color(0xFF1E293B), borderColor: Colors.white.withOpacity(0.06));

    // Chassis bar (metal grey)
    final chassisPaint = Paint()
      ..color = const Color(0xFF334155)
      ..strokeWidth = 3.5;
    canvas.drawLine(isoProject(-22, 9, 6.5), isoProject(24, 9, 6.5), chassisPaint);

    // 5. Draw Wheels (perfect 3D projection shearing)
    _drawIsometricWheel(canvas, isoProject(-15, 10, 5), wheelRotation, 7.5, isDark);
    _drawIsometricWheel(canvas, isoProject(-3, 10, 5), wheelRotation, 7.5, isDark);
    _drawIsometricWheel(canvas, isoProject(21, 10, 5), wheelRotation, 7.5, isDark);
  }

  void _drawIsometricWheel(Canvas canvas, Offset center, double rotation, double radius, bool isDark) {
    canvas.save();
    // Shearing Matrix for the X-Z side plane
    final matrix = Float64List.fromList([
      0.866, 0.5, 0.0, 0.0,
      0.0, -1.0, 0.0, 0.0,
      0.0, 0.0, 1.0, 0.0,
      center.dx, center.dy, 0.0, 1.0,
    ]);
    canvas.transform(matrix);

    // Tire
    canvas.drawCircle(Offset.zero, radius, Paint()..color = const Color(0xFF1E293B));

    // Tread lines
    final treadPaint = Paint()
      ..color = isDark ? Colors.white24 : Colors.black12
      ..strokeWidth = 1.0;
    canvas.save();
    canvas.rotate(rotation);
    for (int i = 0; i < 8; i++) {
      canvas.rotate(math.pi / 4);
      canvas.drawLine(Offset(radius - 2.5, 0), Offset(radius, 0), treadPaint);
    }
    canvas.restore();

    // Rim
    final rimPaint = Paint()
      ..shader = RadialGradient(
        colors: isDark
            ? [const Color(0xFF64748B), const Color(0xFF1E293B)]
            : [Colors.white, const Color(0xFF94A3B8)],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius * 0.65));
    canvas.drawCircle(Offset.zero, radius * 0.65, rimPaint);

    // Spokes
    final spokePaint = Paint()
      ..color = isDark ? Colors.white30 : Colors.black38
      ..strokeWidth = 1.5;
    canvas.save();
    canvas.rotate(rotation);
    for (int i = 0; i < 5; i++) {
      canvas.rotate(2 * math.pi / 5);
      canvas.drawLine(Offset.zero, Offset(0, -radius * 0.6), spokePaint);
    }
    canvas.restore();

    // Center hub cap
    canvas.drawCircle(Offset.zero, radius * 0.18, Paint()..color = const Color(0xFF0F172A));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 2. 2 Wheeler: Redesigned Courier Delivery Motorcycle (Modern isometric 3D)
class BikeAnimationWidget extends StatefulWidget {
  final double height;
  const BikeAnimationWidget({Key? key, this.height = 75.0}) : super(key: key);

  @override
  State<BikeAnimationWidget> createState() => _BikeAnimationWidgetState();
}

class _BikeAnimationWidgetState extends State<BikeAnimationWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final bounce = math.sin(_controller.value * math.pi * 8) * 0.8;
        final rotation = _controller.value * 2 * math.pi;

        return CustomPaint(
          size: Size(130, widget.height),
          painter: _ScooterRiderPainter(
            bounceY: bounce,
            wheelRotation: rotation,
            animValue: _controller.value,
            isDark: isDark,
          ),
        );
      },
    );
  }
}

class _ScooterRiderPainter extends CustomPainter {
  final double bounceY;
  final double wheelRotation;
  final double animValue;
  final bool isDark;

  _ScooterRiderPainter({
    required this.bounceY,
    required this.wheelRotation,
    required this.animValue,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 15;

    canvas.save();

    // Subtle forward/backward motion to simulate riding dynamics
    final double forwardShift = math.sin(animValue * 2 * math.pi) * 2.5;
    
    // Bounce of suspension/chassis
    final double bikeBounce = bounceY * 0.7;

    // Helper: project 3D isometric coordinates scaled by 1.2
    Offset isoProject(double x, double y, double z) {
      const double cos30 = 0.866;
      const double sin30 = 0.5;
      double sx = cx + (x - y) * cos30 * 1.2;
      double sy = cy + (x + y) * sin30 * 1.2 - z * 1.2;
      return Offset(sx, sy);
    }

    // Helper: draw face with shader/solid color and borders
    void drawIsoFace(List<Offset> points, Color color, {Color? borderColor, double borderWidth = 1.0, Shader? shader}) {
      final path = Path()..moveTo(points[0].dx, points[0].dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      path.close();

      final paint = Paint()..style = PaintingStyle.fill;
      if (shader != null) {
        paint.shader = shader;
      } else {
        paint.color = color;
      }
      canvas.drawPath(path, paint);

      if (borderColor != null) {
        final borderPaint = Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth;
        canvas.drawPath(path, borderPaint);
      }
    }

    // 1. Ground Shadow (Soft, realistic blurred drop shadow matching vehicle layout)
    final shadowPaint = Paint()
      ..color = isDark ? Colors.black.withOpacity(0.45) : Colors.black.withOpacity(0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);
    final shadowPath = Path()
      ..moveTo(isoProject(-34 + forwardShift, -6, 0).dx, isoProject(-34 + forwardShift, -6, 0).dy)
      ..lineTo(isoProject(26 + forwardShift, -6, 0).dx, isoProject(26 + forwardShift, -6, 0).dy)
      ..lineTo(isoProject(26 + forwardShift, 6, 0).dx, isoProject(26 + forwardShift, 6, 0).dy)
      ..lineTo(isoProject(-34 + forwardShift, 6, 0).dx, isoProject(-34 + forwardShift, 6, 0).dy)
      ..close();
    canvas.drawPath(shadowPath, shadowPaint);

    // 2. GPS Winding Route Line (Road plane z = 0)
    final routePaint = Paint()
      ..color = const Color(0xFF06B6D4).withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * 1.2
      ..strokeCap = StrokeCap.round;
    
    final routePath = Path()
      ..moveTo(isoProject(-40, -10, 0).dx, isoProject(-40, -10, 0).dy)
      ..quadraticBezierTo(
        isoProject(-28, -3, 0).dx, isoProject(-28, -3, 0).dy,
        isoProject(-18 + forwardShift, 3, 0).dx, isoProject(-18 + forwardShift, 3, 0).dy,
      );
    canvas.drawPath(routePath, routePaint);

    // Route pulsing indicator node
    final pathMetrics = routePath.computeMetrics();
    double tNode = (animValue * 1.5) % 1.0;
    for (var metric in pathMetrics) {
      final tangent = metric.getTangentForOffset(metric.length * tNode);
      if (tangent != null) {
        canvas.drawCircle(tangent.position, 2.5 * 1.2, Paint()..color = const Color(0xFF06B6D4));
        canvas.drawCircle(tangent.position, 5.0 * 1.2, Paint()..color = const Color(0xFF06B6D4).withOpacity(0.25));
      }
    }

    // 3. Headlight glow projection (blinking/pulsing)
    double headlightGlow = 0.20 + 0.30 * math.sin(animValue * 2 * math.pi).abs();
    final lightStart = isoProject(13 + forwardShift, 0, 22.5 + bikeBounce);
    final lightEnd = isoProject(45 + forwardShift, 0, 0);
    final lightRect = Rect.fromPoints(lightStart, lightEnd);
    final lightGlowPaint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.yellow.withOpacity(headlightGlow), Colors.transparent],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(lightRect);
    final lightPath = Path()
      ..moveTo(isoProject(13 + forwardShift, -3.5, 22.5 + bikeBounce).dx, isoProject(13 + forwardShift, -3.5, 22.5 + bikeBounce).dy)
      ..lineTo(isoProject(13 + forwardShift, 3.5, 22.5 + bikeBounce).dx, isoProject(13 + forwardShift, 3.5, 22.5 + bikeBounce).dy)
      ..lineTo(isoProject(45 + forwardShift, 12, 0).dx, isoProject(45 + forwardShift, 12, 0).dy)
      ..lineTo(isoProject(45 + forwardShift, -12, 0).dx, isoProject(45 + forwardShift, -12, 0).dy)
      ..close();
    canvas.drawPath(lightPath, lightGlowPaint);

    // Color Palette (Premium Indigo Blue Body + Dark Grey Trim)
    final bodyColorTop = const Color(0xFF3B82F6);
    final bodyColorFront = const Color(0xFF2563EB);
    final bodyColorSide = const Color(0xFF1D4ED8);
    final darkPlasticColor = const Color(0xFF1E293B);

    // 4. Solid Mudguards (Fenders)
    // Rear mudguard
    drawIsoFace([
      isoProject(-25 + forwardShift, 2, 5),
      isoProject(-18 + forwardShift, 2, 13.5 + bikeBounce),
      isoProject(-18 + forwardShift, 4, 13.5 + bikeBounce),
      isoProject(-25 + forwardShift, 4, 5),
    ], const Color(0xFF0F172A), borderColor: Colors.black26);

    // Front mudguard (Fender - highly rounded, wraps front wheel)
    drawIsoFace([
      isoProject(13 + forwardShift, -3.5, 14.5 + bikeBounce),
      isoProject(21 + forwardShift, -3.5, 14.5 + bikeBounce),
      isoProject(21 + forwardShift, 3.5, 14.5 + bikeBounce),
      isoProject(13 + forwardShift, 3.5, 14.5 + bikeBounce),
    ], bodyColorTop, borderColor: Colors.white.withOpacity(0.1));
    drawIsoFace([
      isoProject(21 + forwardShift, -3.5, 6.0),
      isoProject(21 + forwardShift, 3.5, 6.0),
      isoProject(21 + forwardShift, 3.5, 14.5 + bikeBounce),
      isoProject(21 + forwardShift, -3.5, 14.5 + bikeBounce),
    ], bodyColorFront, borderColor: Colors.white.withOpacity(0.08));
    drawIsoFace([
      isoProject(13 + forwardShift, 3.5, 6.0),
      isoProject(21 + forwardShift, 3.5, 6.0),
      isoProject(21 + forwardShift, 3.5, 14.5 + bikeBounce),
      isoProject(13 + forwardShift, 3.5, 14.5 + bikeBounce),
    ], bodyColorSide, borderColor: Colors.white.withOpacity(0.08));

    // 5. Solid Step-Through Floorboard (Flat deck floor)
    drawIsoFace([
      isoProject(-4 + forwardShift, -5, 6.5 + bikeBounce),
      isoProject(10 + forwardShift, -5, 6.5 + bikeBounce),
      isoProject(10 + forwardShift, 5, 6.5 + bikeBounce),
      isoProject(-4 + forwardShift, 5, 6.5 + bikeBounce),
    ], darkPlasticColor, borderColor: Colors.black38);
    drawIsoFace([
      isoProject(-4 + forwardShift, 5, 4.0 + bikeBounce),
      isoProject(10 + forwardShift, 5, 4.0 + bikeBounce),
      isoProject(10 + forwardShift, 5, 6.5 + bikeBounce),
      isoProject(-4 + forwardShift, 5, 6.5 + bikeBounce),
    ], const Color(0xFF0F172A), borderColor: Colors.black45);

    // Step-through footboard rubber grip detail lines
    final gripPaint = Paint()..color = Colors.black..strokeWidth = 1.0 * 1.2;
    for (double gx = -2.0; gx <= 8.0; gx += 2.5) {
      canvas.drawLine(
        isoProject(gx + forwardShift, -4.5, 6.6 + bikeBounce),
        isoProject(gx + forwardShift, 4.5, 6.6 + bikeBounce),
        gripPaint,
      );
    }

    // 6. Solid Front Apron / Leg Shield (Activa/Jupiter style front fairing)
    // Front face
    drawIsoFace([
      isoProject(9 + forwardShift, -5.5, 21 + bikeBounce),
      isoProject(13 + forwardShift, -5.5, 21 + bikeBounce),
      isoProject(13 + forwardShift, 5.5, 21 + bikeBounce),
      isoProject(9 + forwardShift, 5.5, 21 + bikeBounce),
    ], bodyColorTop, borderColor: Colors.white.withOpacity(0.12));

    // Sloped front shield
    drawIsoFace([
      isoProject(15 + forwardShift, -5.5, 6.5 + bikeBounce),
      isoProject(15 + forwardShift, 5.5, 6.5 + bikeBounce),
      isoProject(13 + forwardShift, 5.5, 21 + bikeBounce),
      isoProject(13 + forwardShift, -5.5, 21 + bikeBounce),
    ], bodyColorFront, borderColor: Colors.white.withOpacity(0.08));

    // Side wrap
    drawIsoFace([
      isoProject(9 + forwardShift, 5.5, 6.5 + bikeBounce),
      isoProject(15 + forwardShift, 5.5, 6.5 + bikeBounce),
      isoProject(13 + forwardShift, 5.5, 21 + bikeBounce),
      isoProject(9 + forwardShift, 5.5, 21 + bikeBounce),
    ], bodyColorSide, borderColor: Colors.white.withOpacity(0.08));

    // Inner leg shield cowling
    drawIsoFace([
      isoProject(9 + forwardShift, -5.4, 6.5 + bikeBounce),
      isoProject(9 + forwardShift, 5.4, 6.5 + bikeBounce),
      isoProject(9 + forwardShift, 5.4, 20.8 + bikeBounce),
      isoProject(9 + forwardShift, -5.4, 20.8 + bikeBounce),
    ], darkPlasticColor, borderColor: Colors.black26);

    // Front Indicator Lights details (characteristic of Honda Activa)
    drawIsoFace([
      isoProject(14.8 + forwardShift, 2.5, 10.5 + bikeBounce),
      isoProject(14.8 + forwardShift, 4.8, 9.5 + bikeBounce),
      isoProject(13.8 + forwardShift, 4.3, 14.0 + bikeBounce),
      isoProject(14.2 + forwardShift, 2.5, 13.0 + bikeBounce),
    ], Colors.orange, borderColor: Colors.white60);

    drawIsoFace([
      isoProject(14.8 + forwardShift, -2.5, 10.5 + bikeBounce),
      isoProject(14.8 + forwardShift, -4.8, 9.5 + bikeBounce),
      isoProject(13.8 + forwardShift, -4.3, 14.0 + bikeBounce),
      isoProject(14.2 + forwardShift, -2.5, 13.0 + bikeBounce),
    ], Colors.orange, borderColor: Colors.white60);

    // Chrome center garnish/logo plate
    drawIsoFace([
      isoProject(15.05 + forwardShift, -1.0, 11 + bikeBounce),
      isoProject(15.05 + forwardShift, 1.0, 11 + bikeBounce),
      isoProject(14.2 + forwardShift, 0.8, 17 + bikeBounce),
      isoProject(14.2 + forwardShift, -0.8, 17 + bikeBounce),
    ], Colors.white, borderColor: Colors.grey.shade400);

    // 7. Handlebar Cowling & Headlight
    drawIsoFace([
      isoProject(9 + forwardShift, -4.5, 24 + bikeBounce),
      isoProject(13 + forwardShift, -4.5, 24 + bikeBounce),
      isoProject(13 + forwardShift, 4.5, 24 + bikeBounce),
      isoProject(9 + forwardShift, 4.5, 24 + bikeBounce),
    ], bodyColorTop, borderColor: Colors.white.withOpacity(0.12));

    drawIsoFace([
      isoProject(13 + forwardShift, -4.5, 21 + bikeBounce),
      isoProject(13 + forwardShift, 4.5, 21 + bikeBounce),
      isoProject(13 + forwardShift, 4.5, 24 + bikeBounce),
      isoProject(13 + forwardShift, -4.5, 24 + bikeBounce),
    ], bodyColorFront, borderColor: Colors.white.withOpacity(0.08));

    drawIsoFace([
      isoProject(9 + forwardShift, 4.5, 21 + bikeBounce),
      isoProject(13 + forwardShift, 4.5, 21 + bikeBounce),
      isoProject(13 + forwardShift, 4.5, 24 + bikeBounce),
      isoProject(9 + forwardShift, 4.5, 24 + bikeBounce),
    ], bodyColorSide, borderColor: Colors.white.withOpacity(0.08));

    // Headlight Lens detail
    drawIsoFace([
      isoProject(13.1 + forwardShift, -2.0, 21.8 + bikeBounce),
      isoProject(13.1 + forwardShift, 2.0, 21.8 + bikeBounce),
      isoProject(13.1 + forwardShift, 2.0, 23.2 + bikeBounce),
      isoProject(13.1 + forwardShift, -2.0, 23.2 + bikeBounce),
    ], Colors.white, borderColor: Colors.yellow.shade100, borderWidth: 1.5);

    // 8. Solid Rounded Rear Body Cowling (Vespa/Activa bulbous side panels)
    // Rear section top deck
    drawIsoFace([
      isoProject(-22 + forwardShift, -5.5, 16 + bikeBounce),
      isoProject(-10 + forwardShift, -5.5, 16 + bikeBounce),
      isoProject(-10 + forwardShift, 5.5, 16 + bikeBounce),
      isoProject(-22 + forwardShift, 5.5, 16 + bikeBounce),
    ], bodyColorTop, borderColor: Colors.white.withOpacity(0.1));

    // Rear section side panel
    drawIsoFace([
      isoProject(-22 + forwardShift, 5.5, 6 + bikeBounce),
      isoProject(-10 + forwardShift, 5.5, 6 + bikeBounce),
      isoProject(-10 + forwardShift, 5.5, 16 + bikeBounce),
      isoProject(-22 + forwardShift, 5.5, 16 + bikeBounce),
    ], bodyColorSide, borderColor: Colors.white.withOpacity(0.08));

    // Curving neck panel
    drawIsoFace([
      isoProject(-10 + forwardShift, -5.5, 16 + bikeBounce),
      isoProject(-4 + forwardShift, -5.5, 12 + bikeBounce),
      isoProject(-4 + forwardShift, 5.5, 12 + bikeBounce),
      isoProject(-10 + forwardShift, 5.5, 16 + bikeBounce),
    ], bodyColorTop, borderColor: Colors.white.withOpacity(0.1));

    drawIsoFace([
      isoProject(-10 + forwardShift, 5.5, 6 + bikeBounce),
      isoProject(-4 + forwardShift, 5.5, 6 + bikeBounce),
      isoProject(-4 + forwardShift, 5.5, 12 + bikeBounce),
      isoProject(-10 + forwardShift, 5.5, 16 + bikeBounce),
    ], bodyColorSide, borderColor: Colors.white.withOpacity(0.08));

    // Rear casing end face
    drawIsoFace([
      isoProject(-22 + forwardShift, -5.5, 6 + bikeBounce),
      isoProject(-22 + forwardShift, 5.5, 6 + bikeBounce),
      isoProject(-22 + forwardShift, 5.5, 16 + bikeBounce),
      isoProject(-22 + forwardShift, -5.5, 16 + bikeBounce),
    ], bodyColorFront, borderColor: Colors.white.withOpacity(0.08));

    // Tail Light assembly
    drawIsoFace([
      isoProject(-22.1 + forwardShift, -2.5, 12 + bikeBounce),
      isoProject(-22.1 + forwardShift, 2.5, 12 + bikeBounce),
      isoProject(-22.1 + forwardShift, 2.5, 14.5 + bikeBounce),
      isoProject(-22.1 + forwardShift, -2.5, 14.5 + bikeBounce),
    ], const Color(0xFFEF4444), borderColor: Colors.black38);

    // Chrome body strip accent line
    final chromeAccentPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1.0 * 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      isoProject(-20 + forwardShift, 5.55, 10 + bikeBounce),
      isoProject(-8 + forwardShift, 5.55, 10 + bikeBounce),
      chromeAccentPaint,
    );

    // Activa Chrome Emblem detail
    drawIsoFace([
      isoProject(-17 + forwardShift, 5.58, 12.0 + bikeBounce),
      isoProject(-11 + forwardShift, 5.58, 12.0 + bikeBounce),
      isoProject(-11 + forwardShift, 5.58, 12.8 + bikeBounce),
      isoProject(-17 + forwardShift, 5.58, 12.8 + bikeBounce),
    ], Colors.white, borderColor: Colors.grey.shade400);

    // Heavy Exhaust Muffler with chrome shield plate
    final Offset mufflerGradStart = isoProject(-14 + forwardShift, 6.2, 7 + bikeBounce);
    final Offset mufflerGradEnd = isoProject(-22 + forwardShift, 6.5, 4.5 + bikeBounce);
    final mufflerShader = LinearGradient(
      colors: [const Color(0xFF334155), const Color(0xFF0F172A)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromPoints(mufflerGradStart, mufflerGradEnd));
    drawIsoFace([
      isoProject(-14 + forwardShift, 6.2, 4.5 + bikeBounce),
      isoProject(-22 + forwardShift, 6.5, 4.5 + bikeBounce),
      isoProject(-22 + forwardShift, 6.5, 7.0 + bikeBounce),
      isoProject(-14 + forwardShift, 6.2, 7.0 + bikeBounce),
    ], Colors.grey, shader: mufflerShader, borderColor: Colors.black38);
    
    // Chrome heat shield plate overlay
    drawIsoFace([
      isoProject(-15 + forwardShift, 6.3, 5.2 + bikeBounce),
      isoProject(-21 + forwardShift, 6.4, 5.2 + bikeBounce),
      isoProject(-21 + forwardShift, 6.4, 6.6 + bikeBounce),
      isoProject(-15 + forwardShift, 6.3, 6.6 + bikeBounce),
    ], Colors.white, borderColor: Colors.grey.shade300);

    // 9. Contoured Scooter Seat (horizontal double seat)
    final Offset seatGradStart = isoProject(-13 + forwardShift, 3, 18.5 + bikeBounce);
    final Offset seatGradEnd = isoProject(-2 + forwardShift, 3, 15.5 + bikeBounce);
    final seatShader = LinearGradient(
      colors: [const Color(0xFF1E293B), const Color(0xFF0F172A)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromPoints(seatGradStart, seatGradEnd));
    
    drawIsoFace([
      isoProject(-13 + forwardShift, -4.5, 18.5 + bikeBounce),
      isoProject(-2 + forwardShift, -4.5, 17.5 + bikeBounce),
      isoProject(-2 + forwardShift, 4.5, 17.5 + bikeBounce),
      isoProject(-13 + forwardShift, 4.5, 18.5 + bikeBounce),
    ], Colors.black, shader: seatShader, borderColor: Colors.white.withOpacity(0.08));
    
    drawIsoFace([
      isoProject(-13 + forwardShift, 4.5, 16 + bikeBounce),
      isoProject(-2 + forwardShift, 4.5, 15.5 + bikeBounce),
      isoProject(-2 + forwardShift, 4.5, 17.5 + bikeBounce),
      isoProject(-13 + forwardShift, 4.5, 18.5 + bikeBounce),
    ], Colors.black, shader: seatShader, borderColor: Colors.black54);

    // Chrome Grab Rail (behind the seat)
    final grabRailPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 2.0 * 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final grabRailPath = Path()
      ..moveTo(
          isoProject(-13 + forwardShift, -3.5, 18.8 + bikeBounce).dx,
          isoProject(-13 + forwardShift, -3.5, 18.8 + bikeBounce).dy)
      ..lineTo(
          isoProject(-15 + forwardShift, 0, 19.5 + bikeBounce).dx,
          isoProject(-15 + forwardShift, 0, 19.5 + bikeBounce).dy)
      ..lineTo(
          isoProject(-13 + forwardShift, 3.5, 18.8 + bikeBounce).dx,
          isoProject(-13 + forwardShift, 3.5, 18.8 + bikeBounce).dy);
    canvas.drawPath(grabRailPath, grabRailPaint);

    // 10. Handlebars, grips & circular chrome mirrors
    final handlebarPaint = Paint()..color = const Color(0xFF0F172A)..strokeWidth = 2.5 * 1.2;
    // Left grip
    canvas.drawLine(
      isoProject(11 + forwardShift, -4.5, 23.0 + bikeBounce),
      isoProject(11 + forwardShift, -8.0, 23.0 + bikeBounce),
      handlebarPaint,
    );
    // Right grip
    canvas.drawLine(
      isoProject(11 + forwardShift, 4.5, 23.0 + bikeBounce),
      isoProject(11 + forwardShift, 8.0, 23.0 + bikeBounce),
      handlebarPaint,
    );
    
    // Circular rearview mirrors (TVS Jupiter / Suzuki Access chrome mirrors)
    final mirrorStalkPaint = Paint()..color = Colors.grey.shade300..strokeWidth = 1.0 * 1.2;
    // Left mirror
    canvas.drawLine(
      isoProject(11 + forwardShift, -5.5, 23.5 + bikeBounce),
      isoProject(9 + forwardShift, -8.5, 27.5 + bikeBounce),
      mirrorStalkPaint,
    );
    canvas.drawCircle(
      isoProject(9 + forwardShift, -8.5, 27.5 + bikeBounce),
      2.5 * 1.2,
      Paint()..color = Colors.white, // Chrome mirror backing
    );
    canvas.drawCircle(
      isoProject(9 + forwardShift, -8.5, 27.5 + bikeBounce),
      2.5 * 1.2,
      Paint()..color = Colors.grey.shade400..style = PaintingStyle.stroke..strokeWidth = 0.5 * 1.2,
    );
    
    // Right mirror
    canvas.drawLine(
      isoProject(11 + forwardShift, 5.5, 23.5 + bikeBounce),
      isoProject(9 + forwardShift, 8.5, 27.5 + bikeBounce),
      mirrorStalkPaint,
    );
    canvas.drawCircle(
      isoProject(9 + forwardShift, 8.5, 27.5 + bikeBounce),
      2.5 * 1.2,
      Paint()..color = Colors.white, // Chrome mirror backing
    );
    canvas.drawCircle(
      isoProject(9 + forwardShift, 8.5, 27.5 + bikeBounce),
      2.5 * 1.2,
      Paint()..color = Colors.grey.shade400..style = PaintingStyle.stroke..strokeWidth = 0.5 * 1.2,
    );

    // 11. Large orange insulated delivery box (Zomato/Swiggy style courier bag)
    double boxBounce = math.sin(animValue * 2 * math.pi * 2) * 1.2;
    double boxZBot = 17.5 + bikeBounce + boxBounce;
    double boxZTop = 30.5 + bikeBounce + boxBounce;

    final Offset boxSideGradStart = isoProject(-16 + forwardShift, 7.5, boxZTop);
    final Offset boxSideGradEnd = isoProject(-16 + forwardShift, 7.5, boxZBot);
    final boxSideShader = LinearGradient(
      colors: [const Color(0xFFF97316), const Color(0xFFEA580C)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromPoints(boxSideGradStart, boxSideGradEnd));

    final Offset boxTopGradStart = isoProject(-26 + forwardShift, -7.5, boxZTop);
    final Offset boxTopGradEnd = isoProject(-14 + forwardShift, 7.5, boxZTop);
    final boxTopShader = LinearGradient(
      colors: [const Color(0xFFFB923C), const Color(0xFFF97316)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromPoints(boxTopGradStart, boxTopGradEnd));

    final Offset boxRearGradStart = isoProject(-26 + forwardShift, -7.5, boxZTop);
    final Offset boxRearGradEnd = isoProject(-26 + forwardShift, 7.5, boxZBot);
    final boxRearShader = LinearGradient(
      colors: [const Color(0xFFEA580C), const Color(0xFFC2410C)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromPoints(boxRearGradStart, boxRearGradEnd));

    // Box Top face
    drawIsoFace([
      isoProject(-26 + forwardShift, -7.5, boxZTop),
      isoProject(-14 + forwardShift, -7.5, boxZTop),
      isoProject(-14 + forwardShift, 7.5, boxZTop),
      isoProject(-26 + forwardShift, 7.5, boxZTop),
    ], Colors.orange, shader: boxTopShader, borderColor: Colors.white.withOpacity(0.15));

    // Box Side face (y = 7.5)
    drawIsoFace([
      isoProject(-26 + forwardShift, 7.5, boxZBot),
      isoProject(-14 + forwardShift, 7.5, boxZBot),
      isoProject(-14 + forwardShift, 7.5, boxZTop),
      isoProject(-26 + forwardShift, 7.5, boxZTop),
    ], Colors.orange, shader: boxSideShader, borderColor: Colors.white.withOpacity(0.08));

    // Box Rear face (x = -26)
    drawIsoFace([
      isoProject(-26 + forwardShift, -7.5, boxZBot),
      isoProject(-26 + forwardShift, 7.5, boxZBot),
      isoProject(-26 + forwardShift, 7.5, boxZTop),
      isoProject(-26 + forwardShift, -7.5, boxZTop),
    ], Colors.orange, shader: boxRearShader, borderColor: Colors.white.withOpacity(0.08));

    // Black top flap cover/zipper detail
    drawIsoFace([
      isoProject(-26 + forwardShift, -7.5, boxZTop),
      isoProject(-23 + forwardShift, -7.5, boxZTop),
      isoProject(-23 + forwardShift, 7.5, boxZTop),
      isoProject(-26 + forwardShift, 7.5, boxZTop),
    ], Colors.black87);

    // Reflective branding straps on the delivery box
    drawIsoFace([
      isoProject(-21 + forwardShift, 7.6, boxZBot),
      isoProject(-19 + forwardShift, 7.6, boxZBot),
      isoProject(-19 + forwardShift, 7.6, boxZTop),
      isoProject(-21 + forwardShift, 7.6, boxZTop),
    ], Colors.white.withOpacity(0.85));

    // 12. Floating GPS location pin & concentric pulses
    double pinFloat = math.sin(animValue * 2 * math.pi) * 2.5;
    double pinX = -20.0 + forwardShift;
    double pinY = 0.0;
    double pinZ = 39.0 + bikeBounce + boxBounce + pinFloat;

    Offset pinBase = isoProject(pinX, pinY, pinZ - 4.5);
    Offset pinCircle = isoProject(pinX, pinY, pinZ);

    for (int i = 0; i < 2; i++) {
      double t = (animValue + i / 2.0) % 1.0;
      double r = 4.0 + t * 9.0;
      final pulsePaint = Paint()
        ..color = const Color(0xFFEF4444).withOpacity((1.0 - t) * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0 * 1.2;
      
      final pulsePath = Path();
      for (int angle = 0; angle <= 360; angle += 15) {
        double rad = angle * math.pi / 180;
        Offset pt = isoProject(pinX + r * math.cos(rad), pinY + r * math.sin(rad), 34.0 + bikeBounce + boxBounce);
        if (angle == 0) {
          pulsePath.moveTo(pt.dx, pt.dy);
        } else {
          pulsePath.lineTo(pt.dx, pt.dy);
        }
      }
      pulsePath.close();
      canvas.drawPath(pulsePath, pulsePaint);
    }

    final pinPaint = Paint()..color = const Color(0xFFEF4444)..style = PaintingStyle.fill;
    canvas.drawCircle(pinCircle, 3.8 * 1.2, pinPaint);
    final pinTeardrop = Path()
      ..moveTo(pinCircle.dx - 3.5 * 1.2, pinCircle.dy + 1.1 * 1.2)
      ..lineTo(pinBase.dx, pinBase.dy)
      ..lineTo(pinCircle.dx + 3.5 * 1.2, pinCircle.dy + 1.1 * 1.2)
      ..close();
    canvas.drawPath(pinTeardrop, pinPaint);
    canvas.drawCircle(pinCircle, 1.5 * 1.2, Paint()..color = Colors.white);

    // 13. Thick 3D wheels & Realistic tires (aligned at rear wheel center x = -18, front wheel center x = 18)
    _drawIsometricWheel(canvas, -18 + forwardShift, 5.0, wheelRotation, 7.5, isDark, cx, cy);
    _drawIsometricWheel(canvas, 18 + forwardShift, 5.0, wheelRotation, 7.5, isDark, cx, cy);

    canvas.restore();
  }

  void _drawIsometricWheel(Canvas canvas, double cxWheel, double czWheel, double rotation, double radius, bool isDark, double cx, double cy) {
    Offset localIsoProject(double x, double y, double z) {
      const double cos30 = 0.866;
      const double sin30 = 0.5;
      double sx = cx + (x - y) * cos30 * 1.2;
      double sy = cy + (x + y) * sin30 * 1.2 - z * 1.2;
      return Offset(sx, sy);
    }

    void localDrawFlatWheelDisk(Canvas canvas, Offset center, double radius, Paint paint) {
      canvas.save();
      final matrix = Float64List.fromList([
        0.866, 0.5, 0.0, 0.0,
        0.0, -1.0, 0.0, 0.0,
        0.0, 0.0, 1.0, 0.0,
        center.dx, center.dy, 0.0, 1.0,
      ]);
      canvas.transform(matrix);
      canvas.drawCircle(Offset.zero, radius, paint);
      canvas.restore();
    }

    final tirePaint = Paint()..color = const Color(0xFF1E293B);
    final double scaledRadius = radius * 1.2;
    for (double dy = 1.8; dy <= 4.2; dy += 0.4) {
      Offset centerPoint = localIsoProject(cxWheel, dy, czWheel);
      localDrawFlatWheelDisk(canvas, centerPoint, scaledRadius, tirePaint);
    }

    // Front details (at y = 4.2)
    Offset frontCenter = localIsoProject(cxWheel, 4.2, czWheel);
    canvas.save();
    final matrix = Float64List.fromList([
      0.866, 0.5, 0.0, 0.0,
      0.0, -1.0, 0.0, 0.0,
      0.0, 0.0, 1.0, 0.0,
      frontCenter.dx, frontCenter.dy, 0.0, 1.0,
    ]);
    canvas.transform(matrix);

    // Alloy rim (solid light-grey alloy circle)
    final rimPaint = Paint()
      ..color = isDark ? const Color(0xFF475569) : Colors.grey.shade300;
    canvas.drawCircle(Offset.zero, scaledRadius * 0.72, rimPaint);

    // Brake rotor (metallic center disk)
    canvas.drawCircle(Offset.zero, scaledRadius * 0.45, Paint()..color = const Color(0xFF94A3B8));

    // Hub center cap
    canvas.drawCircle(Offset.zero, scaledRadius * 0.16, Paint()..color = const Color(0xFF0F172A));

    // 5 thick alloy spokes (rotate dynamically - typical for modern scooters)
    final spokePaint = Paint()
      ..color = isDark ? const Color(0xFF334155) : Colors.grey.shade400
      ..strokeWidth = 2.0 * 1.2
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.rotate(rotation * 0.35); // Slow slow rotation
    for (int i = 0; i < 5; i++) {
      canvas.rotate(2 * math.pi / 5);
      canvas.drawLine(Offset.zero, Offset(0, -scaledRadius * 0.65), spokePaint);
    }
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 3. Packers & Movers: Abstract Stack of Glassmorphic Boxes + Pulsing Network Ring
class MoversAnimationWidget extends StatefulWidget {
  final double height;
  const MoversAnimationWidget({Key? key, this.height = 75.0}) : super(key: key);

  @override
  State<MoversAnimationWidget> createState() => _MoversAnimationWidgetState();
}

class _MoversAnimationWidgetState extends State<MoversAnimationWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(130, widget.height),
          painter: _WarehouseMoversPainter(
            animProgress: _controller.value,
            isDark: isDark,
          ),
        );
      },
    );
  }
}

class _WarehouseMoversPainter extends CustomPainter {
  final double animProgress;
  final bool isDark;

  _WarehouseMoversPainter({
    required this.animProgress,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 5;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(1.4, 1.4);
    canvas.translate(-size.width / 2, -size.height / 2);

    // 1. Warehouse Storage Bay Outline (light isometric grid)
    final gridColor = isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04);
    final gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    
    // Draw isometric base grid lines
    canvas.drawLine(Offset(cx - 40, cy + 15), Offset(cx, cy + 25), gridPaint);
    canvas.drawLine(Offset(cx, cy + 25), Offset(cx + 40, cy + 15), gridPaint);
    canvas.drawLine(Offset(cx - 40, cy + 15), Offset(cx - 10, cy - 5), gridPaint);
    canvas.drawLine(Offset(cx + 40, cy + 15), Offset(cx + 10, cy - 5), gridPaint);

    // 2. Stacked Boxes in the back (blue & orange)
    _drawFlat3DBox(
      canvas,
      Offset(cx - 22, cy + 5),
      16.0,
      10.0,
      8.0,
      AppTheme.primaryColor.withOpacity(0.9),
      hasTape: true,
      tapeWidth: 2.0,
    );
    _drawFlat3DBox(
      canvas,
      Offset(cx - 20, cy - 5),
      12.0,
      8.0,
      6.0,
      const Color(0xFFF97316),
      hasTape: true,
      tapeWidth: 1.5,
    );

    // 3. Forklift & Cargo Lift Animation
    // Forklift body horizontal position is stationary, but its forks lift up and down
    double forkHeight = math.sin(animProgress * 2 * math.pi) * 8.0 - 2.0;

    // Draw forklift wheels
    final wheelPaint = Paint()..color = const Color(0xFF1E293B);
    canvas.drawCircle(Offset(cx + 12, cy + 16), 4.5, wheelPaint);
    canvas.drawCircle(Offset(cx + 28, cy + 16), 4.5, wheelPaint);

    // Draw Forklift Body (Sleek safety yellow box with black warning stripe)
    _drawFlat3DBox(
      canvas,
      Offset(cx + 20, cy + 8),
      20.0,
      12.0,
      9.0,
      const Color(0xFFEAB308), // Safety Yellow
      hasTape: false,
    );
    
    // Black Warning stripes on Forklift Body
    final stripePaint = Paint()..color = Colors.black87;
    canvas.drawRect(Rect.fromLTWH(cx + 13, cy + 5, 3, 7), stripePaint);
    canvas.drawRect(Rect.fromLTWH(cx + 19, cy + 5, 3, 7), stripePaint);

    // Forklift Mast (vertical lift guide rails)
    final mastPaint = Paint()
      ..color = const Color(0xFF475569)
      ..strokeWidth = 2.0;
    canvas.drawLine(Offset(cx + 7, cy + 16), Offset(cx + 7, cy - 14), mastPaint);
    canvas.drawLine(Offset(cx + 4, cy + 16), Offset(cx + 4, cy - 14), mastPaint);

    // Forklift Forks carrying a Red Box (lifts dynamically)
    final forkPaint = Paint()
      ..color = const Color(0xFF94A3B8)
      ..strokeWidth = 1.5;
    // Draw the fork horizontal prongs
    canvas.drawLine(Offset(cx + 6, cy + 8 + forkHeight), Offset(cx - 6, cy + 8 + forkHeight), forkPaint);
    
    // Draw the lifted red box
    _drawFlat3DBox(
      canvas,
      Offset(cx - 2, cy + 2 + forkHeight),
      12.0,
      8.0,
      7.0,
      const Color(0xFFEF4444), // Red Cargo box
      hasTape: true,
      tapeWidth: 1.5,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 4. Delhivery: Flying Courier Package + Neon Path & Speed Dust (Sleek Linear Style)
class DelhiveryAnimationWidget extends StatefulWidget {
  final double height;
  const DelhiveryAnimationWidget({Key? key, this.height = 75.0}) : super(key: key);

  @override
  State<DelhiveryAnimationWidget> createState() => _DelhiveryAnimationWidgetState();
}

class _DelhiveryAnimationWidgetState extends State<DelhiveryAnimationWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final runProgress = _controller.value * 2 * math.pi;
        final bounce = math.sin(runProgress).abs() * -2.8;

        return CustomPaint(
          size: Size(130, widget.height),
          painter: _RunningDelhiveryPainter(
            runProgress: runProgress,
            bounceY: bounce,
            isDark: isDark,
          ),
        );
      },
    );
  }
}

class _RunningDelhiveryPainter extends CustomPainter {
  final double runProgress;
  final double bounceY;
  final bool isDark;

  _RunningDelhiveryPainter({
    required this.runProgress,
    required this.bounceY,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 10;

    canvas.save();
    // Slightly scale up to fill space nicely
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(1.2, 1.2);
    canvas.translate(-size.width / 2, -size.height / 2);

    // Helper: project 3D isometric coordinates
    Offset isoProject(double x, double y, double z) {
      const double cos30 = 0.866;
      const double sin30 = 0.5;
      double sx = cx + (x - y) * cos30;
      double sy = cy + (x + y) * sin30 - z;
      return Offset(sx, sy);
    }

    void drawIsoFace(List<Offset> points, Color color, {Color? borderColor, double borderWidth = 1.0, Shader? shader}) {
      final path = Path()..moveTo(points[0].dx, points[0].dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      path.close();

      final paint = Paint()..style = PaintingStyle.fill;
      if (shader != null) {
        paint.shader = shader;
      } else {
        paint.color = color;
      }
      canvas.drawPath(path, paint);

      if (borderColor != null) {
        final borderPaint = Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth;
        canvas.drawPath(path, borderPaint);
      }
    }

    // 1. Tilted glassmorphic map pad base (at z = 0)
    final padPaint = Paint()
      ..color = (isDark ? const Color(0xFF1E293B) : Colors.white).withOpacity(0.4)
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = const Color(0xFF3B82F6).withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    final padPath = Path()
      ..moveTo(isoProject(-34, -20, 0).dx, isoProject(-34, -20, 0).dy)
      ..lineTo(isoProject(34, -20, 0).dx, isoProject(34, -20, 0).dy)
      ..lineTo(isoProject(34, 20, 0).dx, isoProject(34, 20, 0).dy)
      ..lineTo(isoProject(-34, 20, 0).dx, isoProject(-34, 20, 0).dy)
      ..close();
    canvas.drawPath(padPath, padPaint);
    canvas.drawPath(padPath, borderPaint);

    // Map Grid Lines inside pad
    final gridPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withOpacity(0.04)
      ..strokeWidth = 1.0;
    
    // Draw horizontal grid lines
    for (double yVal = -20; yVal <= 20; yVal += 8) {
      canvas.drawLine(isoProject(-34, yVal, 0), isoProject(34, yVal, 0), gridPaint);
    }
    // Draw vertical grid lines
    for (double xVal = -34; xVal <= 34; xVal += 12) {
      canvas.drawLine(isoProject(xVal, -20, 0), isoProject(xVal, 20, 0), gridPaint);
    }

    // Coordinates for checkpoints:
    // Origin Hub: (-18, 4, 0)
    // Destination Hub: (18, -4, 0)

    // 2. Pulse radar rings at origin and destination
    double tPulse = (runProgress / (2 * math.pi)) % 1.0;
    double rPulse1 = 2.0 + tPulse * 12.0;
    double rPulse2 = 2.0 + ((tPulse + 0.5) % 1.0) * 12.0;

    void drawPulseRings(double cxHub, double cyHub) {
      final pulsePaint1 = Paint()
        ..color = const Color(0xFFEF4444).withOpacity((1.0 - tPulse) * 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      final pulsePaint2 = Paint()
        ..color = const Color(0xFFEF4444).withOpacity((1.0 - ((tPulse + 0.5) % 1.0)) * 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      final pPath1 = Path();
      final pPath2 = Path();

      for (int angle = 0; angle <= 360; angle += 20) {
        double rad = angle * math.pi / 180;
        Offset pt1 = isoProject(cxHub + rPulse1 * math.cos(rad), cyHub + rPulse1 * math.sin(rad), 0);
        Offset pt2 = isoProject(cxHub + rPulse2 * math.cos(rad), cyHub + rPulse2 * math.sin(rad), 0);
        if (angle == 0) {
          pPath1.moveTo(pt1.dx, pt1.dy);
          pPath2.moveTo(pt2.dx, pt2.dy);
        } else {
          pPath1.lineTo(pt1.dx, pt1.dy);
          pPath2.lineTo(pt2.dx, pt2.dy);
        }
      }
      pPath1.close();
      pPath2.close();
      canvas.drawPath(pPath1, pulsePaint1);
      canvas.drawPath(pPath2, pulsePaint2);
    }
    
    // Draw pulses at hubs
    drawPulseRings(-18, 4);
    drawPulseRings(18, -4);

    // 3. Origin Hub: 3D Warehouse Building
    // Base x = -24, width in x = 10 (extends to -14), Base y = 0, depth in y = 8 (extends to 8), Height z = 10
    final warehouseColorSide = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final warehouseColorTop = isDark ? const Color(0xFF475569) : Colors.white;
    final warehouseColorFront = isDark ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1);

    // Top Face
    drawIsoFace([
      isoProject(-24, 0, 10),
      isoProject(-14, 0, 10),
      isoProject(-14, 8, 10),
      isoProject(-24, 8, 10),
    ], warehouseColorTop, borderColor: Colors.white.withOpacity(0.12));

    // Side Face (y = 8)
    drawIsoFace([
      isoProject(-24, 8, 0),
      isoProject(-14, 8, 0),
      isoProject(-14, 8, 10),
      isoProject(-24, 8, 10),
    ], warehouseColorSide, borderColor: Colors.white.withOpacity(0.08));

    // Front Face (x = -14)
    drawIsoFace([
      isoProject(-14, 0, 0),
      isoProject(-14, 8, 0),
      isoProject(-14, 8, 10),
      isoProject(-14, 0, 10),
    ], warehouseColorFront, borderColor: Colors.white.withOpacity(0.08));

    // Shutter door at Warehouse Front Face
    drawIsoFace([
      isoProject(-13.9, 2, 0),
      isoProject(-13.9, 6, 0),
      isoProject(-13.9, 6, 7.5),
      isoProject(-13.9, 2, 7.5),
    ], const Color(0xFF475569), borderColor: Colors.black26);

    // Light above the door
    canvas.drawCircle(isoProject(-13.9, 4, 8.5), 1.0, Paint()..color = const Color(0xFFF59E0B));

    // 4. Destination Hub: 3D Office Building / Modern Tower
    // Base x = 14, width in x = 10 (extends to 24), Base y = -8, depth in y = 8 (extends to 0), Height z = 18
    final officeColorSide = isDark ? const Color(0xFF1E3A8A) : const Color(0xFF93C5FD);
    final officeColorTop = isDark ? const Color(0xFF3B82F6) : const Color(0xFFBFDBFE);
    final officeColorFront = isDark ? const Color(0xFF172554) : const Color(0xFF60A5FA);

    // Sloped Top Roof Face
    drawIsoFace([
      isoProject(24, -8, 18),
      isoProject(14, -8, 18),
      isoProject(14, 0, 22),
      isoProject(24, 0, 22),
    ], officeColorTop, borderColor: Colors.white.withOpacity(0.12));

    // Side Face (y = 0)
    drawIsoFace([
      isoProject(24, 0, 0),
      isoProject(14, 0, 0),
      isoProject(14, 0, 22),
      isoProject(24, 0, 22),
    ], officeColorSide, borderColor: Colors.white.withOpacity(0.08));

    // Front Face (x = 14)
    drawIsoFace([
      isoProject(14, -8, 0),
      isoProject(14, 0, 0),
      isoProject(14, 0, 22),
      isoProject(14, -8, 18),
    ], officeColorFront, borderColor: Colors.white.withOpacity(0.08));

    // Glowing windows on the side face (y = 0)
    final windowPaint = Paint()..color = const Color(0xFFE0F2FE);
    for (double wx = 16.0; wx <= 22.0; wx += 3.0) {
      for (double wz = 4.0; wz <= 18.0; wz += 4.5) {
        canvas.drawRect(
          Rect.fromPoints(isoProject(wx, 0.1, wz), isoProject(wx + 1.8, 0.1, wz + 2.2)),
          windowPaint,
        );
      }
    }

    // Door at bottom of office building front face
    drawIsoFace([
      isoProject(13.9, -5.5, 0),
      isoProject(13.9, -2.5, 0),
      isoProject(13.9, -2.5, 4.5),
      isoProject(13.9, -5.5, 4.5),
    ], const Color(0xFF1E293B));

    // 5. Red location pin above the destination office tower roof
    double pinFloat = math.sin(runProgress * 2) * 1.5;
    double pinX = 19.0;
    double pinY = -4.0;
    double pinZ = 25.0 + pinFloat;

    Offset pinBase = isoProject(pinX, pinY, pinZ - 4.0);
    Offset pinCircle = isoProject(pinX, pinY, pinZ);

    // Teardrop shape
    final destPinPaint = Paint()..color = const Color(0xFFEF4444)..style = PaintingStyle.fill;
    canvas.drawCircle(pinCircle, 3.2, destPinPaint);
    final destPinTeardrop = Path()
      ..moveTo(pinCircle.dx - 2.8, pinCircle.dy + 0.8)
      ..lineTo(pinBase.dx, pinBase.dy)
      ..lineTo(pinCircle.dx + 2.8, pinCircle.dy + 0.8)
      ..close();
    canvas.drawPath(destPinTeardrop, destPinPaint);
    canvas.drawCircle(pinCircle, 1.2, Paint()..color = Colors.white);

    // 6. Parabolic Route Path calculation
    Offset getRoutePoint(double t) {
      double x = -19.0 + t * 37.0; // from warehouse center (-19, 4, 5) to office center (18, -4, 9)
      double y = 4.0 - t * 8.0;
      double z = 5.0 + t * 4.0 + 20.0 * math.sin(t * math.pi); // 3D parabolic arc
      return isoProject(x, y, z);
    }

    // 7. Draw route path
    // Draw the background faint tracking route line
    final routePaintBg = Paint()
      ..color = const Color(0xFF3B82F6).withOpacity(0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    
    final bgPath = Path();
    bgPath.moveTo(getRoutePoint(0).dx, getRoutePoint(0).dy);
    for (double t = 0.05; t <= 1.0; t += 0.05) {
      final pt = getRoutePoint(t);
      bgPath.lineTo(pt.dx, pt.dy);
    }
    canvas.drawPath(bgPath, routePaintBg);

    // Draw route path being drawn actively behind the flying parcel
    double tCurr = (runProgress / (2 * math.pi)) % 1.0;
    
    final routePaintActive = Paint()
      ..color = const Color(0xFF3B82F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    
    final activePath = Path();
    activePath.moveTo(getRoutePoint(0).dx, getRoutePoint(0).dy);
    for (double t = 0.02; t <= tCurr; t += 0.02) {
      final pt = getRoutePoint(t);
      activePath.lineTo(pt.dx, pt.dy);
    }
    canvas.drawPath(activePath, routePaintActive);

    // 8. Tracking dots following parcel
    final dotPaint = Paint()..color = const Color(0xFF60A5FA);
    for (int i = 0; i < 3; i++) {
      double tDot = tCurr - (i * 0.08);
      if (tDot >= 0.0) {
        Offset ptDot = getRoutePoint(tDot);
        canvas.drawCircle(ptDot, 1.5, dotPaint);
      }
    }

    // 9. Flying Parcel
    // Coordinates:
    double px = -19.0 + tCurr * 37.0;
    double py = 4.0 - tCurr * 8.0;
    double pz = 5.0 + tCurr * 4.0 + 20.0 * math.sin(tCurr * math.pi);

    // Size of the cardboard parcel: width x = 6, depth y = 6, height z = 4.5
    final Color parcelColorTop = const Color(0xFFE5A95D);
    final Color parcelColorSide = const Color(0xFFB57D3E);
    final Color parcelColorFront = const Color(0xFF9E652B);

    // Top Face of parcel
    drawIsoFace([
      isoProject(px - 3.0, py - 3.0, pz + 2.25),
      isoProject(px + 3.0, py - 3.0, pz + 2.25),
      isoProject(px + 3.0, py + 3.0, pz + 2.25),
      isoProject(px - 3.0, py + 3.0, pz + 2.25),
    ], parcelColorTop, borderColor: Colors.white.withOpacity(0.1));

    // Side Face (y = py + 3.0)
    drawIsoFace([
      isoProject(px - 3.0, py + 3.0, pz - 2.25),
      isoProject(px + 3.0, py + 3.0, pz - 2.25),
      isoProject(px + 3.0, py + 3.0, pz + 2.25),
      isoProject(px - 3.0, py + 3.0, pz + 2.25),
    ], parcelColorSide, borderColor: Colors.white.withOpacity(0.05));

    // Front Face (x = px + 3.0)
    drawIsoFace([
      isoProject(px + 3.0, py - 3.0, pz - 2.25),
      isoProject(px + 3.0, py + 3.0, pz - 2.25),
      isoProject(px + 3.0, py + 3.0, pz + 2.25),
      isoProject(px + 3.0, py - 3.0, pz + 2.25),
    ], parcelColorFront, borderColor: Colors.white.withOpacity(0.05));

    // Cardboard sealing tape (orange stripe on parcel top face)
    drawIsoFace([
      isoProject(px - 0.8, py - 3.0, pz + 2.26),
      isoProject(px + 0.8, py - 3.0, pz + 2.26),
      isoProject(px + 0.8, py + 3.0, pz + 2.26),
      isoProject(px - 0.8, py + 3.0, pz + 2.26),
    ], const Color(0xFFF97316));

    // Shipping Label detail (white square on parcel top face)
    drawIsoFace([
      isoProject(px + 1.2, py - 1.8, pz + 2.27),
      isoProject(px + 2.6, py - 1.8, pz + 2.27),
      isoProject(px + 2.6, py - 0.4, pz + 2.27),
      isoProject(px + 1.2, py - 0.4, pz + 2.27),
    ], Colors.white);

    // Trailing speed waves behind the flying parcel
    final speedWavePaint = Paint()
      ..color = const Color(0xFF3B82F6).withOpacity(0.25)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    
    if (tCurr >= 0.06) {
      Offset pTrail1 = getRoutePoint(tCurr - 0.04);
      Offset pTrail2 = getRoutePoint(tCurr - 0.06);
      canvas.drawLine(pTrail1, pTrail2, speedWavePaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 5. Intracity Shifting: Conveyor Loop with 3D Boxes sliding into Truck Rear
class IntracityShiftingAnimationWidget extends StatefulWidget {
  final double height;
  const IntracityShiftingAnimationWidget({Key? key, this.height = 75.0}) : super(key: key);

  @override
  State<IntracityShiftingAnimationWidget> createState() => _IntracityShiftingAnimationWidgetState();
}

class _IntracityShiftingAnimationWidgetState extends State<IntracityShiftingAnimationWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final swing = _controller.value * 2 * math.pi;
        final bounce = math.sin(swing * 4).abs() * -1.5;
        return CustomPaint(
          size: Size(130, widget.height),
          painter: _IntracityShiftingPainter(
            bounceY: bounce,
            animValue: _controller.value,
            isDark: isDark,
          ),
        );
      },
    );
  }
}

class _IntracityShiftingPainter extends CustomPainter {
  final double bounceY;
  final double animValue;
  final bool isDark;

  _IntracityShiftingPainter({
    required this.bounceY,
    required this.animValue,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 5;

    // Scale up around center
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(1.4, 1.4);
    canvas.translate(-size.width / 2, -size.height / 2);

    // 1. Truck Cargo Back Door outline (highly detailed)
    final doorPaint = Paint()
      ..color = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTRB(cx + 15, cy - 25, cx + 50, cy + 18), doorPaint);
    canvas.drawRect(Rect.fromLTRB(cx + 15, cy - 25, cx + 45, cy + 18), Paint()..color = Colors.black.withOpacity(0.12));
    
    // Truck ramp line
    canvas.drawLine(Offset(cx + 15, cy + 18), Offset(cx - 20, cy + 18), Paint()..color = Colors.grey..strokeWidth = 2);

    // 2. Conveyor Belt Loop
    final beltPaint = Paint()
      ..color = isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawLine(Offset(cx - 25, cy + 18), Offset(cx + 15, cy + 18), beltPaint);

    // Sliding Packages
    double progress = animValue;
    double bx1 = cx - 25.0 + (progress * 38.0);
    double bx2 = cx - 25.0 + (((progress + 0.5) % 1.0) * 38.0);

    // Draw packages sliding on loop
    if (bx1 < cx + 13) {
      _drawFlat3DBox(canvas, Offset(bx1, cy + 11), 10.0, 7.0, 5.0, const Color(0xFFD97706), hasTape: true, tapeWidth: 2.0);
    }
    if (bx2 < cx + 13) {
      _drawFlat3DBox(canvas, Offset(bx2, cy + 11), 10.0, 7.0, 5.0, AppTheme.primaryColor, hasTape: true, tapeWidth: 2.0);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 6. Intercity Shifting: Vector India Map with glowing arcs & pulsing connections
class IntercityShiftingAnimationWidget extends StatefulWidget {
  final double height;
  const IntercityShiftingAnimationWidget({Key? key, this.height = 75.0}) : super(key: key);

  @override
  State<IntercityShiftingAnimationWidget> createState() => _IntercityShiftingAnimationWidgetState();
}

class _IntercityShiftingAnimationWidgetState extends State<IntercityShiftingAnimationWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final glow = 0.5 + (math.sin(_controller.value * 2 * math.pi) * 0.4);
        final walk = _controller.value * 2 * math.pi;
        final bounce = math.sin(walk * 4).abs() * -1.5;

        return CustomPaint(
          size: Size(130, widget.height),
          painter: _IntercityShiftingPainter(
            glowProgress: glow,
            bounceY: bounce,
            legSwing: walk * 4,
            isDark: isDark,
          ),
        );
      },
    );
  }
}

class _IntercityShiftingPainter extends CustomPainter {
  final double glowProgress;
  final double bounceY;
  final double legSwing;
  final bool isDark;

  _IntercityShiftingPainter({
    required this.glowProgress,
    required this.bounceY,
    required this.legSwing,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Scale up around center
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(1.45, 1.45);
    canvas.translate(-size.width / 2, -size.height / 2);

    // 1. Detailed abstract outline of India Map
    final mapPaint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(0.08 + 0.08 * glowProgress)
      ..style = PaintingStyle.fill;

    final mapPath = Path()
      ..moveTo(cx - 15, cy - 25)
      ..lineTo(cx + 4, cy - 25)
      ..lineTo(cx + 7, cy - 15)
      ..lineTo(cx + 25, cy - 12)
      ..lineTo(cx + 19, cy - 4)
      ..lineTo(cx + 9, cy - 2)
      ..lineTo(cx + 3, cy + 18)
      ..lineTo(cx - 3, cy + 18)
      ..lineTo(cx - 14, cy + 2)
      ..lineTo(cx - 21, cy - 4)
      ..lineTo(cx - 12, cy - 15)
      ..close();
    canvas.drawPath(mapPath, mapPaint);

    final mapBorder = Paint()
      ..color = AppTheme.primaryColor.withOpacity(0.12 + 0.12 * glowProgress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(mapPath, mapBorder);

    // City connection vectors
    _drawCityPulsingLines(canvas, cx, cy);

    // 2. Floating Cargo Box on Map (representing logistics tracking)
    double boxBounce = math.sin(legSwing * 0.25) * 4.0;
    _drawFlat3DBox(
      canvas,
      Offset(cx - 4, cy - 2 + boxBounce),
      12.0,
      8.0,
      6.0,
      const Color(0xFFF59E0B),
      hasTape: true,
      tapeWidth: 2.0,
    );

    canvas.restore();
  }

  void _drawCityPulsingLines(Canvas canvas, double cx, double cy) {
    final cityPaint = Paint()..color = AppTheme.primaryColor.withOpacity(0.5 + 0.5 * glowProgress);
    Offset pDelhi = Offset(cx - 4, cy - 12);
    Offset pMumbai = Offset(cx - 10, cy + 2);
    Offset pChennai = Offset(cx + 1, cy + 10);
    Offset pKolkata = Offset(cx + 12, cy - 3);

    canvas.drawCircle(pDelhi, 2.5, cityPaint);
    canvas.drawCircle(pMumbai, 2.5, cityPaint);
    canvas.drawCircle(pChennai, 2.5, cityPaint);
    canvas.drawCircle(pKolkata, 2.5, cityPaint);

    final linePaint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(0.15 + 0.15 * glowProgress)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(pDelhi.dx, pDelhi.dy)
      ..lineTo(pKolkata.dx, pKolkata.dy)
      ..lineTo(pChennai.dx, pChennai.dy)
      ..lineTo(pMumbai.dx, pMumbai.dy)
      ..lineTo(pDelhi.dx, pDelhi.dy);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 7. Mini Truck with 2 Labor: Flat 3D Sofa Floating into Truck
class MiniTruckLabourAnimationWidget extends StatefulWidget {
  final double height;
  const MiniTruckLabourAnimationWidget({Key? key, this.height = 75.0}) : super(key: key);

  @override
  State<MiniTruckLabourAnimationWidget> createState() => _MiniTruckLabourAnimationWidgetState();
}

class _MiniTruckLabourAnimationWidgetState extends State<MiniTruckLabourAnimationWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final swing = _controller.value * 2 * math.pi;
        final bounce = math.sin(swing * 4).abs() * -1.8;
        return CustomPaint(
          size: Size(130, widget.height),
          painter: _MiniTruckLabourPainter(
            bounceY: bounce,
            animValue: _controller.value,
            isDark: isDark,
          ),
        );
      },
    );
  }
}

class _MiniTruckLabourPainter extends CustomPainter {
  final double bounceY;
  final double animValue;
  final bool isDark;

  _MiniTruckLabourPainter({
    required this.bounceY,
    required this.animValue,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 5;

    // Scale up around center
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(1.4, 1.4);
    canvas.translate(-size.width / 2, -size.height / 2);

    // 1. Mini Blue Truck Cabin outline (highly styled)
    final truckCabinPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTRB(cx + 25, cy + 4, cx + 45, cy + 18));
      
    canvas.drawPath(
      Path()
        ..moveTo(cx + 25, cy + 18)
        ..lineTo(cx + 45, cy + 18)
        ..lineTo(cx + 45, cy + 4)
        ..lineTo(cx + 38, cy + 4)
        ..cubicTo(cx + 34, cy + 4, cx + 32, cy + 8, cx + 30, cy + 11)
        ..lineTo(cx + 25, cy + 15)
        ..close(),
      truckCabinPaint,
    );
    canvas.drawCircle(Offset(cx + 29, cy + 18), 4, Paint()..color = Colors.black);
    canvas.drawCircle(Offset(cx + 41, cy + 18), 4, Paint()..color = Colors.black);

    // 2. Floating flat-3D Sofa Cushion (representing cargo shifting)
    double progress = animValue;
    double sx = cx - 25.0 + (progress * 42.0);
    double sy = cy + 5 - math.sin(progress * math.pi) * 9.0;
    
    if (progress < 0.95) {
      final sofaPaint = Paint()..color = const Color(0xFFF43F5E);
      final sofaRect = Rect.fromCenter(center: Offset(sx, sy), width: 18, height: 7);
      canvas.drawRRect(RRect.fromRectAndRadius(sofaRect, const Radius.circular(1.5)), sofaPaint);
      // Backrest
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(sx - 9, sy - 6, sx + 5, sy - 2), const Radius.circular(1)),
        sofaPaint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 8. EmptyState: Floating Package with pulsing radar lines (Stripe Style)
class EmptyOrdersIllustration extends StatefulWidget {
  const EmptyOrdersIllustration({Key? key}) : super(key: key);

  @override
  State<EmptyOrdersIllustration> createState() => _EmptyOrdersIllustrationState();
}

class _EmptyOrdersIllustrationState extends State<EmptyOrdersIllustration> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(200, 140),
          painter: _EmptyOrdersPainter(
            animValue: _controller.value,
            isDark: isDark,
          ),
        );
      },
    );
  }
}

class _EmptyOrdersPainter extends CustomPainter {
  final double animValue;
  final bool isDark;

  _EmptyOrdersPainter({
    required this.animValue,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // 1. Concentric Pulsing Radar Rings
    for (int i = 0; i < 3; i++) {
      double progress = (animValue + i / 3.0) % 1.0;
      final radarPaint = Paint()
        ..color = AppTheme.primaryColor.withOpacity((1.0 - progress) * 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(Offset(cx, cy), 15.0 + (progress * 65.0), radarPaint);
    }

    // 2. Dashed location trajectory path
    final dashPaint = Paint()
      ..color = AppTheme.secondaryColor.withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: 110, height: 35),
      dashPaint,
    );

    // Node particle traveling along orbit
    double angle = animValue * 2 * math.pi;
    double nodeX = cx + math.cos(angle) * 55;
    double nodeY = cy + math.sin(angle) * 17.5;
    canvas.drawCircle(Offset(nodeX, nodeY), 4, Paint()..color = AppTheme.secondaryColor);
    canvas.drawCircle(Offset(nodeX, nodeY), 8, Paint()..color = AppTheme.secondaryColor.withOpacity(0.3));

    // 3. Floating Glassmorphic 3D Box in Center
    double boxBounce = math.sin(animValue * 2 * math.pi) * 5.0;
    _drawFlat3DBox(
      canvas,
      Offset(cx, cy - 5 + boxBounce),
      34.0,
      20.0,
      14.0,
      AppTheme.primaryColor,
      hasTape: true,
      tapeWidth: 4.0,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 9. Wallet: Shading Leather Wallet with Gold Coins floating in parabolic arcs (CRED style)
class WalletIllustration extends StatefulWidget {
  const WalletIllustration({Key? key}) : super(key: key);

  @override
  State<WalletIllustration> createState() => _WalletIllustrationState();
}

class _WalletIllustrationState extends State<WalletIllustration> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(200, 130),
          painter: _WalletPainter(
            animValue: _controller.value,
            isDark: isDark,
          ),
        );
      },
    );
  }
}

class _WalletPainter extends CustomPainter {
  final double animValue;
  final bool isDark;

  _WalletPainter({
    required this.animValue,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 10;

    // 1. Gold Coins Ejecting from Wallet (Parabolic curve)
    _drawEjectingCoins(canvas, cx, cy);

    // 2. Leather wallet container with gradients and flap shading
    final walletRect = Rect.fromCenter(center: Offset(cx, cy), width: 66, height: 44);
    final walletPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF374151), Color(0xFF1F2937), Color(0xFF111827)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(walletRect);

    // Wallet body shadow
    canvas.drawOval(
      Rect.fromLTRB(cx - 38, cy + 18, cx + 38, cy + 24),
      Paint()
        ..color = Colors.black.withOpacity(0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    // Draw Wallet Base
    canvas.drawRRect(RRect.fromRectAndRadius(walletRect, const Radius.circular(6)), walletPaint);

    // Wallet front flap overlay (diagonal fold cut)
    final flapPath = Path()
      ..moveTo(cx - 33, cy - 22)
      ..lineTo(cx + 33, cy - 22)
      ..lineTo(cx + 33, cy + 5)
      ..lineTo(cx + 10, cy + 5)
      ..lineTo(cx - 5, cy - 6)
      ..lineTo(cx - 33, cy - 6)
      ..close();
    final flapPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF4B5563), Color(0xFF111827)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(flapPath.getBounds());
    canvas.drawPath(flapPath, flapPaint);

    // Wallet button node (Gold latch)
    canvas.drawCircle(Offset(cx + 20, cy - 8), 3.0, Paint()..color = const Color(0xFFF59E0B));
  }

  void _drawEjectingCoins(Canvas canvas, double cx, double cy) {
    final coinPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFBBF24), Color(0xFFD97706)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 5));

    final coinBorder = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 3; i++) {
      double t = (animValue + i / 3.0) % 1.0;
      
      // Parabolic flight: x goes left/right, y rises then falls
      double direction = i == 0 ? -1.0 : (i == 1 ? 0.0 : 1.0);
      double coinX = cx + (direction * t * 45.0);
      double coinY = cy - 20.0 - math.sin(t * math.pi) * 35.0;
      double opacity = (1.0 - t) * 0.95;

      if (t < 0.95) {
        canvas.save();
        // Slightly rotate coin based on flight progress
        canvas.translate(coinX, coinY);
        canvas.rotate(t * math.pi);
        
        final coinP = Paint()
          ..shader = coinPaint.shader
          ..color = Colors.yellow.withOpacity(opacity);
        
        canvas.drawCircle(Offset.zero, 6.0, coinP);
        canvas.drawCircle(Offset.zero, 6.0, coinBorder);
        // Dollar/star symbol on coin
        canvas.drawCircle(Offset.zero, 3.0, Paint()..color = Colors.white.withOpacity(opacity * 0.35));
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 10. ProfilePremium: Concentric Pulsing Orbit Ring Avatar Header (Linear style)
class ProfilePremiumIllustration extends StatefulWidget {
  const ProfilePremiumIllustration({Key? key}) : super(key: key);

  @override
  State<ProfilePremiumIllustration> createState() => _ProfilePremiumIllustrationState();
}

class _ProfilePremiumIllustrationState extends State<ProfilePremiumIllustration> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(120, 120),
          painter: _ProfilePremiumPainter(
            animValue: _controller.value,
            isDark: isDark,
          ),
        );
      },
    );
  }
}

class _ProfilePremiumPainter extends CustomPainter {
  final double animValue;
  final bool isDark;

  _ProfilePremiumPainter({
    required this.animValue,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // 1. Concentric Pulsing Orbits (Stripe/Linear style)
    final orbit1Paint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(0.08 + 0.05 * math.sin(animValue * 2 * math.pi))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(Offset(cx, cy), 32.0, orbit1Paint);

    final orbit2Paint = Paint()
      ..color = AppTheme.secondaryColor.withOpacity(0.05 + 0.03 * math.cos(animValue * 2 * math.pi))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(Offset(cx, cy), 48.0, orbit2Paint);

    // Node traveling on Outer Orbit
    double angle = animValue * 2 * math.pi;
    double nodeX = cx + math.cos(angle) * 48;
    double nodeY = cy + math.sin(angle) * 48;
    canvas.drawCircle(Offset(nodeX, nodeY), 3.0, Paint()..color = AppTheme.primaryColor);
    canvas.drawCircle(Offset(nodeX, nodeY), 6.0, Paint()..color = AppTheme.primaryColor.withOpacity(0.25));

    // 2. Premium Shield Inner Core
    final coreRect = Rect.fromCircle(center: Offset(cx, cy), radius: 20);
    final corePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(coreRect);
    
    // Shield shadow glow
    canvas.drawCircle(
      Offset(cx, cy),
      21.0,
      Paint()
        ..color = AppTheme.primaryColor.withOpacity(0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    canvas.drawCircle(Offset(cx, cy), 20.0, corePaint);

    // Inner shield icon graphic (Vector check mark)
    final checkPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    
    final path = Path()
      ..moveTo(cx - 6, cy)
      ..lineTo(cx - 1, cy + 5)
      ..lineTo(cx + 7, cy - 3);
    canvas.drawPath(path, checkPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 11. HomeHeroBannerIllustration: City skyline, smart warehouse, floating boxes, route tracking lines, and moving 3D truck
class HomeHeroBannerIllustration extends StatefulWidget {
  final double height;
  const HomeHeroBannerIllustration({Key? key, this.height = 130.0}) : super(key: key);

  @override
  State<HomeHeroBannerIllustration> createState() => _HomeHeroBannerIllustrationState();
}

class _HomeHeroBannerIllustrationState extends State<HomeHeroBannerIllustration> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(double.infinity, widget.height),
          painter: _HomeHeroBannerPainter(
            animValue: _controller.value,
            isDark: isDark,
          ),
        );
      },
    );
  }
}

class _HomeHeroBannerPainter extends CustomPainter {
  final double animValue;
  final bool isDark;

  _HomeHeroBannerPainter({
    required this.animValue,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width - 80; // Center illustrations on the right side
    final cy = size.height / 2;

    // Draw City Skyline Towers in background
    final skylinePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          (isDark ? Colors.white : AppTheme.primaryColor).withOpacity(0.01),
          (isDark ? Colors.white : AppTheme.primaryColor).withOpacity(0.06),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTRB(size.width - 160, 10, size.width, size.height));

    // Tower 1
    canvas.drawRect(Rect.fromLTRB(size.width - 150, 25, size.width - 120, size.height), skylinePaint);
    // Tower 2 (Taller)
    canvas.drawRect(Rect.fromLTRB(size.width - 110, 10, size.width - 75, size.height), skylinePaint);
    // Tower 3
    canvas.drawRect(Rect.fromLTRB(size.width - 65, 30, size.width - 35, size.height), skylinePaint);

    // Draw Smart Warehouse (semi-isometric box structure)
    final warehouseColor = isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
    final warehousePaint = Paint()
      ..shader = LinearGradient(
        colors: [warehouseColor.withOpacity(0.4), warehouseColor.withOpacity(0.1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(size.width - 70, cy - 25, 55, 40));
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width - 70, cy - 25, 55, 40), const Radius.circular(4)),
      warehousePaint,
    );
    // Glowing warehouse door (primary blue glow)
    final doorPaint = Paint()..color = AppTheme.primaryColor.withOpacity(0.7);
    canvas.drawRect(Rect.fromLTWH(size.width - 50, cy + 3, 15, 12), doorPaint);

    // Draw Route Tracking Lines (curving dashed paths)
    final routePaint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final routePath = Path()
      ..moveTo(size.width - 180, cy + 20)
      ..cubicTo(size.width - 120, cy - 10, size.width - 90, cy + 35, size.width - 35, cy + 5);
    canvas.drawPath(routePath, routePaint);

    // Pulsing Node on Route
    double tNode = (animValue * 1.2) % 1.0;
    final pathMetrics = routePath.computeMetrics();
    for (var metric in pathMetrics) {
      final tangent = metric.getTangentForOffset(metric.length * tNode);
      if (tangent != null) {
        final nodePos = tangent.position;
        canvas.drawCircle(nodePos, 4.0, Paint()..color = AppTheme.primaryColor);
        canvas.drawCircle(nodePos, 8.0, Paint()..color = AppTheme.primaryColor.withOpacity(0.25));
      }
    }

    // Draw Moving 3D Truck (electric flat-3D container)
    double truckShift = math.sin(animValue * 2 * math.pi) * 8.0;
    Offset truckCenter = Offset(cx - 30 + truckShift, cy + 10);

    // Draw road shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(truckCenter.dx, truckCenter.dy + 12), width: 50, height: 6),
      Paint()..color = Colors.black.withOpacity(isDark ? 0.35 : 0.08)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    // Truck Trailer
    _drawFlat3DBox(
      canvas,
      truckCenter,
      35.0,
      18.0,
      14.0,
      isDark ? const Color(0xFF1E293B) : Colors.white,
      hasTape: false,
    );
    // Draw brand stripe on truck side
    final stripePaint = Paint()..color = AppTheme.primaryColor.withOpacity(0.8);
    canvas.drawRect(Rect.fromLTWH(truckCenter.dx - 15, truckCenter.dy - 3, 22, 6), stripePaint);

    // Truck Cabin (facing left)
    final cabinPaint = Paint()..color = AppTheme.secondaryColor;
    final cabinPath = Path()
      ..moveTo(truckCenter.dx - 17, truckCenter.dy + 8)
      ..lineTo(truckCenter.dx - 32, truckCenter.dy + 8)
      ..lineTo(truckCenter.dx - 32, truckCenter.dy - 2)
      ..lineTo(truckCenter.dx - 22, truckCenter.dy - 6)
      ..lineTo(truckCenter.dx - 17, truckCenter.dy - 6)
      ..close();
    canvas.drawPath(cabinPath, cabinPaint);

    // Windshield glow
    final windPaint = Paint()..color = Colors.cyan.withOpacity(0.6);
    canvas.drawRect(Rect.fromLTWH(truckCenter.dx - 30, truckCenter.dy - 4, 8, 5), windPaint);

    // Headlight yellow beam cone
    final lightPaint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.yellow.withOpacity(0.4), Colors.yellow.withOpacity(0.0)],
        begin: Alignment.centerRight,
        end: Alignment.centerLeft,
      ).createShader(Rect.fromLTRB(truckCenter.dx - 60, truckCenter.dy - 5, truckCenter.dx - 32, truckCenter.dy + 15));
    final lightPath = Path()
      ..moveTo(truckCenter.dx - 32, truckCenter.dy + 3)
      ..lineTo(truckCenter.dx - 60, truckCenter.dy - 6)
      ..lineTo(truckCenter.dx - 60, truckCenter.dy + 14)
      ..close();
    canvas.drawPath(lightPath, lightPaint);

    // Draw Floating Packages (cardboard boxes)
    double packageFloat = math.cos(animValue * 2 * math.pi) * 3.5;
    // Box 1
    _drawFlat3DBox(
      canvas,
      Offset(cx - 50 + truckShift, cy - 20 + packageFloat),
      14.0,
      9.0,
      7.0,
      const Color(0xFFF59E0B),
      hasTape: true,
      tapeWidth: 2.0,
    );
    // Box 2
    _drawFlat3DBox(
      canvas,
      Offset(cx + 10, cy - 30 - packageFloat),
      10.0,
      7.0,
      5.0,
      const Color(0xFF10B981),
      hasTape: true,
      tapeWidth: 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 12. AnnouncementIllustration: 3D package tracking illustration with floating badges
class AnnouncementIllustration extends StatefulWidget {
  final double height;
  const AnnouncementIllustration({Key? key, this.height = 65.0}) : super(key: key);

  @override
  State<AnnouncementIllustration> createState() => _AnnouncementIllustrationState();
}

class _AnnouncementIllustrationState extends State<AnnouncementIllustration> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(90, widget.height),
          painter: _AnnouncementPainter(
            animValue: _controller.value,
            isDark: isDark,
          ),
        );
      },
    );
  }
}

class _AnnouncementPainter extends CustomPainter {
  final double animValue;
  final bool isDark;

  _AnnouncementPainter({
    required this.animValue,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // 1. Curved route tracking line
    final routePaint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    
    final path = Path()
      ..moveTo(cx - 32, cy + 12)
      ..quadraticBezierTo(cx, cy + 22, cx + 32, cy + 8);
    canvas.drawPath(path, routePaint);

    // Pulsing tracking dot along path
    final pathMetrics = path.computeMetrics();
    double tNode = (animValue * 1.5) % 1.0;
    for (var metric in pathMetrics) {
      final tangent = metric.getTangentForOffset(metric.length * tNode);
      if (tangent != null) {
        canvas.drawCircle(tangent.position, 3.0, Paint()..color = AppTheme.primaryColor);
      }
    }

    // 2. Center 3D Package Box
    double boxBounce = math.sin(animValue * 2 * math.pi) * 3.0;
    Offset boxCenter = Offset(cx, cy - 2 + boxBounce);
    
    // Draw Box Shadow on path
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + 12), width: 22, height: 4),
      Paint()
        ..color = Colors.black.withOpacity(isDark ? 0.35 : 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );

    _drawFlat3DBox(
      canvas,
      boxCenter,
      18.0,
      11.0,
      8.0,
      const Color(0xFFF59E0B),
      hasTape: true,
      tapeWidth: 2.0,
    );

    // 3. Floating Badges (Clock, Checkmark)
    // Clock badge on top-left
    double clockFloat = math.sin(animValue * 2 * math.pi + 1.0) * 4.0;
    Offset clockCenter = Offset(cx - 24, cy - 14 + clockFloat);
    _drawFloatingBadge(canvas, clockCenter, const Color(0xFF7C3AED), Icons.schedule, isDark);

    // Checkmark badge on top-right
    double checkFloat = math.sin(animValue * 2 * math.pi + 3.0) * 4.0;
    Offset checkCenter = Offset(cx + 24, cy - 16 + checkFloat);
    _drawFloatingBadge(canvas, checkCenter, const Color(0xFF10B981), Icons.check, isDark);
  }

  void _drawFloatingBadge(Canvas canvas, Offset center, Color color, IconData icon, bool isDark) {
    // Draw outer circle with glow shadow
    final shadowPaint = Paint()
      ..color = color.withOpacity(0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawCircle(center, 9.5, shadowPaint);

    final bgPaint = Paint()..color = isDark ? const Color(0xFF1E293B) : Colors.white;
    canvas.drawCircle(center, 8.5, bgPaint);

    final borderPaint = Paint()
      ..color = color.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, 8.5, borderPaint);

    // Draw abstract icon lines
    final iconPaint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (icon == Icons.check) {
      final checkPath = Path()
        ..moveTo(center.dx - 3, center.dy)
        ..lineTo(center.dx - 0.5, center.dy + 2.5)
        ..lineTo(center.dx + 3.5, center.dy - 2.0);
      canvas.drawPath(checkPath, iconPaint);
    } else if (icon == Icons.schedule) {
      // Draw small clock hands
      canvas.drawCircle(center, 1.0, Paint()..color = color);
      canvas.drawLine(center, Offset(center.dx, center.dy - 3), iconPaint);
      canvas.drawLine(center, Offset(center.dx + 2, center.dy), iconPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}