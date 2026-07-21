import 'package:flutter/material.dart';
import '../utils/ipo_algorithm.dart';

/// Gauge de congestión en forma de ola — el elemento distintivo de la app.
/// El nivel de "agua" dentro del círculo sube según la congestión esperada,
/// conectando visualmente el resultado del algoritmo con el tema de cenotes.
class CongestionGauge extends StatelessWidget {
  final int capacity;
  const CongestionGauge({super.key, required this.capacity});

  @override
  Widget build(BuildContext context) {
    final level = congestionLevel(capacity);
    return Row(
      children: [
        SizedBox(
          width: 64,
          height: 64,
          child: CustomPaint(
            painter: _WaveGaugePainter(ratio: level.ratio, color: level.color),
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CONGESTIÓN ESPERADA',
              style: TextStyle(fontSize: 10, color: Colors.grey, letterSpacing: 0.5),
            ),
            Text(
              level.label,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: level.color),
            ),
            Text(
              '$capacity visitantes est.',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }
}

class _WaveGaugePainter extends CustomPainter {
  final double ratio; // 0..1
  final Color color;
  _WaveGaugePainter({required this.ratio, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;

    // Fondo del círculo
    final bgPaint = Paint()..color = const Color(0xFFF0FDFA);
    canvas.drawCircle(center, radius, bgPaint);

    // Recortar al círculo para dibujar la "ola" dentro
    canvas.save();
    final clipPath = Path()..addOval(Rect.fromCircle(center: center, radius: radius));
    canvas.clipPath(clipPath);

    final waterLevel = size.height - (ratio * size.height);
    final wavePaint = Paint()..color = color.withOpacity(0.85);
    final wavePath = Path();
    wavePath.moveTo(0, waterLevel);
    wavePath.quadraticBezierTo(size.width * 0.25, waterLevel - 6, size.width * 0.5, waterLevel);
    wavePath.quadraticBezierTo(size.width * 0.75, waterLevel + 6, size.width, waterLevel);
    wavePath.lineTo(size.width, size.height);
    wavePath.lineTo(0, size.height);
    wavePath.close();
    canvas.drawPath(wavePath, wavePaint);
    canvas.restore();

    // Borde del círculo
    final borderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _WaveGaugePainter oldDelegate) =>
      oldDelegate.ratio != ratio || oldDelegate.color != color;
}
