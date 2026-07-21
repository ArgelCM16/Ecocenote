import 'dart:async';
import 'package:flutter/material.dart';
import '../models/cenote.dart';

class GPSScreen extends StatefulWidget {
  final Cenote? cenote;
  final VoidCallback onFinish;
  const GPSScreen({super.key, required this.cenote, required this.onFinish});

  @override
  State<GPSScreen> createState() => _GPSScreenState();
}

class _GPSScreenState extends State<GPSScreen> {
  double progress = 0;
  Timer? _timer;

  static const List<String> _instructions = [
    'Sal de la carretera principal hacia el camino de terracería',
    'Continúa recto por 2.4 km entre la vegetación',
    'Gira a la derecha en la señal de EcoCenote',
    'Has llegado a tu destino',
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (timer) {
      setState(() {
        progress = (progress + 4).clamp(0, 100);
      });
      if (progress >= 100) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = (progress / (100 / _instructions.length)).floor().clamp(0, _instructions.length - 1);

    return Container(
      color: const Color(0xFF0F172A),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _RoutePainter(progress: progress / 100)),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.black.withOpacity(0.4), borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        children: [
                          const Icon(Icons.navigation, size: 18, color: Color(0xFF5EEAD4)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(_instructions[step], style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500))),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.black.withOpacity(0.4), borderRadius: BorderRadius.circular(14)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Destino', style: TextStyle(color: Colors.grey, fontSize: 11)),
                          Text(widget.cenote?.name ?? 'Cenote seleccionado',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              color: const Color(0xFF1E293B),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress / 100,
                      minHeight: 6,
                      backgroundColor: const Color(0xFF334155),
                      color: const Color(0xFF2DD4BF),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: widget.onFinish,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF43F5E),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Finalizar ruta', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  final double progress; // 0..1
  _RoutePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF0F172A);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bg);

    final start = Offset(size.width * 0.12, size.height * 0.92);
    final end = Offset(size.width * 0.88, size.height * 0.06);

    final routePath = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(
        size.width * 0.35, size.height * 0.72,
        size.width * 0.22, size.height * 0.4,
        size.width * 0.55, size.height * 0.35,
      )
      ..cubicTo(
        size.width * 0.78, size.height * 0.28,
        size.width * 0.85, size.height * 0.15,
        end.dx, end.dy,
      );

    final routePaint = Paint()
      ..color = const Color(0xFF14B8A6).withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawPath(dashPath(routePath, [10, 6]), routePaint);

    // Punto de inicio
    canvas.drawCircle(start, 7, Paint()..color = const Color(0xFF38BDF8));
    // Punto de destino
    canvas.drawCircle(end, 8, Paint()..color = const Color(0xFFEF4444));

    // Posición actual (interpola sobre la línea recta start->end como aproximación visual)
    final current = Offset.lerp(start, end, progress)!;
    canvas.drawCircle(current, 9, Paint()..color = const Color(0xFFF0FDFA));
    canvas.drawCircle(current, 9, Paint()
      ..color = const Color(0xFF14B8A6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3);
  }

  Path dashPath(Path source, List<double> pattern) {
    final Path dest = Path();
    for (final metric in source.computeMetrics()) {
      double distance = 0;
      bool draw = true;
      while (distance < metric.length) {
        final len = pattern[draw ? 0 : 1];
        if (draw) {
          dest.addPath(metric.extractPath(distance, (distance + len).clamp(0, metric.length)), Offset.zero);
        }
        distance += len;
        draw = !draw;
      }
    }
    return dest;
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) => oldDelegate.progress != progress;
}
