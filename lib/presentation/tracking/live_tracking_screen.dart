import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/glass_card.dart';

class LiveTrackingScreen extends StatefulWidget {
  final String orderId;

  const LiveTrackingScreen({
    Key? key,
    required this.orderId,
  }) : super(key: key);

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  double _animationProgress = 0.0;
  Timer? _telemetryTimer;
  int _etaMinutes = 15;
  
  final List<String> _chatMessages = [
    'Hello! I am loading your items now.',
  ];
  final _chatController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _startSimulatedMovement();
  }

  void _startSimulatedMovement() {
    _telemetryTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) return;
      setState(() {
        if (_animationProgress < 1.0) {
          _animationProgress += 0.005;
          if (timer.tick % 50 == 0 && _etaMinutes > 2) {
            _etaMinutes--;
          }
        } else {
          _animationProgress = 0.0; // Loop simulation
          _etaMinutes = 15;
        }
      });
    });
  }

  @override
  void dispose() {
    _telemetryTimer?.cancel();
    _chatController.dispose();
    super.dispose();
  }

  void _callDriver() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Calling driver: Marcus Vance at +1 (555) 789-0123')),
    );
  }

  void _triggerEmergency() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('EMERGENCY RESPONSE'),
        content: const Text(
          'This will immediately dispatch a security unit and dial local highway patrol. Are you in danger?',
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerColor, foregroundColor: Colors.white),
            onPressed: () {
              context.pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('EMERGENCY ALARM TRANSMITTED! Dispatching assistance.')),
              );
            },
            child: const Text('ALERT DISPATCH'),
          ),
        ],
      ),
    );
  }

  void _showChatDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 16,
              ),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 16),
                  const Text('Chat with Marcus Vance', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _chatMessages.length,
                      itemBuilder: (context, index) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(_chatMessages[index], style: const TextStyle(fontSize: 13)),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _chatController,
                          decoration: const InputDecoration(
                            hintText: 'Type message...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.send, color: AppTheme.primaryColor),
                        onPressed: () {
                          if (_chatController.text.isNotEmpty) {
                            setState(() {
                              _chatMessages.add(_chatController.text);
                            });
                            setModalState(() {
                              _chatController.clear();
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Track ${widget.orderId}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.warning_amber_rounded, color: AppTheme.dangerColor),
            onPressed: _triggerEmergency,
          )
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Simulated Maps Canvas
          CustomPaint(
            painter: RouteTelemetryPainter(
              progress: _animationProgress,
              isDark: isDark,
            ),
          ),

          // Floating Driver Telemetry Widget Card
          Positioned(
            bottom: 24,
            left: 16,
            right: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Driver profile GlassCard
                GlassCard(
                  blur: 15,
                  opacity: 0.1,
                  color: isDark ? const Color(0xFF0F172A) : Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 24,
                            backgroundImage: NetworkImage(
                              'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&q=80&w=200',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Marcus Vance',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: const [
                                    Icon(Icons.star, color: Colors.amber, size: 14),
                                    SizedBox(width: 2),
                                    Text('4.9 • Shifting Captain', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.successColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$_etaMinutes MINS',
                              style: const TextStyle(
                                color: AppTheme.successColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Vehicle: NY-889B-GP (Tata Ace)',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'Load: 3 BHK Shifting',
                            style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Interaction links
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.08),
                          foregroundColor: isDark ? Colors.white : Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: _showChatDialog,
                        icon: const Icon(Icons.chat),
                        label: const Text('Chat'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        height: 48,
                        text: 'Call Captain',
                        icon: Icons.phone,
                        onPressed: _callDriver,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RouteTelemetryPainter extends CustomPainter {
  final double progress;
  final bool isDark;

  RouteTelemetryPainter({
    required this.progress,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Background Grid lines
    final gridPaint = Paint()
      ..color = isDark ? Colors.white.withOpacity(0.02) : Colors.black.withOpacity(0.02)
      ..strokeWidth = 1;

    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), gridPaint);
    }
    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), gridPaint);
    }

    // Path Coordinates
    final start = Offset(size.width * 0.2, size.height * 0.2);
    final controlPoint1 = Offset(size.width * 0.8, size.height * 0.3);
    final controlPoint2 = Offset(size.width * 0.3, size.height * 0.6);
    final end = Offset(size.width * 0.7, size.height * 0.75);

    final routePath = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(controlPoint1.dx, controlPoint1.dy, controlPoint2.dx, controlPoint2.dy, end.dx, end.dy);

    // Route Outline Paint
    final pathOutlinePaint = Paint()
      ..color = isDark ? Colors.white12 : Colors.black12
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    // Active Telemetry Route Paint
    final pathActivePaint = Paint()
      ..color = AppTheme.primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(routePath, pathOutlinePaint);

    // Calculate sub-path based on animation progress
    final pathMetrics = routePath.computeMetrics();
    for (var metric in pathMetrics) {
      final extractPath = metric.extractPath(0.0, metric.length * progress);
      canvas.drawPath(extractPath, pathActivePaint);

      // Render driver pin at active coordinates
      final tangent = metric.getTangentForOffset(metric.length * progress);
      if (tangent != null) {
        final driverCoord = tangent.position;
        
        // Pin shadow
        canvas.drawCircle(driverCoord, 16, Paint()..color = Colors.black26..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
        
        // Pin outer circle
        canvas.drawCircle(driverCoord, 12, Paint()..color = Colors.white);
        // Pin inner core
        canvas.drawCircle(driverCoord, 8, Paint()..color = AppTheme.primaryColor);
        // Pin pointer glow
        canvas.drawCircle(driverCoord, 3, Paint()..color = Colors.white);
      }
    }

    // Render Source Pin (Green)
    canvas.drawCircle(start, 10, Paint()..color = AppTheme.successColor);
    canvas.drawCircle(start, 5, Paint()..color = Colors.white);

    // Render Destination Pin (Red)
    canvas.drawCircle(end, 10, Paint()..color = AppTheme.dangerColor);
    canvas.drawCircle(end, 5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
