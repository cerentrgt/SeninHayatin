import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../theme.dart';

enum DayPart {
  morning('Günaydın', [Color(0xFF3E5C86), Color(0xFFF2A37E)]),
  day('İyi günler', [Color(0xFF2C639B), Color(0xFF7DB8D8)]),
  evening('İyi akşamlar', [Color(0xFF3F315C), Color(0xFFEE8A6E)]),
  night('İyi geceler', [Color(0xFF0E1A33), Color(0xFF1F5A62)]);

  const DayPart(this._greeting, this.colors);
  final String _greeting;
  final List<Color> colors;

  String get greeting => _greeting.tr;

  static DayPart of(DateTime t) => switch (t.hour) {
    >= 6 && < 11 => morning,
    >= 11 && < 17 => day,
    >= 17 && < 21 => evening,
    _ => night,
  };
}

/// Günün saatine göre renk değiştiren gökyüzü. Tepedeki bisiklet gün boyunca
/// soldan sağa ilerler: gece yarısı solda, gün biterken sağdadır.
class Sky extends StatelessWidget {
  const Sky({super.key, required this.time, this.child});

  final DateTime time;
  final Widget? child;

  /// Tepenin [x] noktasındaki yüksekliği (0-1 arası genişlikten, piksele).
  static double hillHeight(double x) => 46 + 16 * sin(x * 5.2 + 0.6);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const bike = 30.0;
      final dayFraction = (time.hour * 60 + time.minute) / (24 * 60);
      final x = 0.08 + 0.84 * dayFraction;
      const step = 0.02;
      final slope = atan2(
        hillHeight(x + step) - hillHeight(x - step),
        2 * step * box.maxWidth,
      );
      return Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _SkyPainter(DayPart.of(time))),
          ),
          Positioned(
            left: x * box.maxWidth - bike / 2,
            bottom: hillHeight(x) - 5,
            child: Transform.rotate(
              angle: -slope,
              alignment: Alignment.bottomCenter,
              child: const ExcludeSemantics(
                child: Icon(
                  Icons.pedal_bike,
                  size: bike,
                  color: AppColors.moon,
                ),
              ),
            ),
          ),
          ?child,
        ],
      );
    },
  );
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter(this.part);

  final DayPart part;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: part.colors,
        ).createShader(rect),
    );

    if (part == DayPart.night || part == DayPart.evening) {
      final random = Random(7);
      for (var i = 0; i < 45; i++) {
        canvas.drawCircle(
          Offset(
            random.nextDouble() * size.width,
            random.nextDouble() * size.height * 0.6,
          ),
          0.5 + random.nextDouble(),
          Paint()
            ..color = AppColors.moon.withValues(
              alpha: 0.25 + random.nextDouble() * 0.6,
            ),
        );
      }
    }

    final center = Offset(size.width * 0.82, size.height * 0.52);
    final light = Paint()..color = AppColors.moon;
    if (part == DayPart.night) {
      // Hilal: dolunaydan kaydırılmış bir daire çıkarılır.
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: center, radius: 22)),
          Path()..addOval(
            Rect.fromCircle(center: center - const Offset(10, 6), radius: 19),
          ),
        ),
        light,
      );
    } else {
      canvas.drawCircle(
        center,
        38,
        Paint()..color = AppColors.moon.withValues(alpha: 0.2),
      );
      canvas.drawCircle(center, 24, light);
    }

    _hill(
      canvas,
      size,
      (x) => 74 + 20 * sin(x * 4 + 3.4),
      Color.lerp(AppColors.night, part.colors.last, 0.35)!,
    );
    _hill(canvas, size, Sky.hillHeight, AppColors.night);
  }

  void _hill(
    Canvas canvas,
    Size size,
    double Function(double x) height,
    Color color,
  ) {
    final path = Path()..moveTo(0, size.height);
    for (var i = 0; i <= 40; i++) {
      path.lineTo(size.width * i / 40, size.height - height(i / 40));
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) => oldDelegate.part != part;
}
