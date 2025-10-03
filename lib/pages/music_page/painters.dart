// lib/pages/music_page/widgets/painters.dart

import 'package:flutter/material.dart';
import 'dart:math' as math;

// Vinyl grooves painter
class VinylGroovesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    // Draw concentric circles for grooves
    for (double i = 60; i < 140; i += 2.5) {
      paint.color = Colors.grey[800]!.withOpacity(0.3 - (i - 60) / 240);
      canvas.drawCircle(center, i, paint);
    }

    // Add some highlight grooves
    paint
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 0.3;
    for (double i = 65; i < 140; i += 10) {
      canvas.drawCircle(center, i, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Tonearm painter
class TonearmPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        colors: [
          Colors.grey[700]!,
          Colors.grey[800]!,
          Colors.grey[900]!,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    
    // Tonearm base
    final basePath = Path()
      ..moveTo(0, size.height)
      ..lineTo(15, size.height - 10)
      ..lineTo(15, size.height * 0.3)
      ..quadraticBezierTo(20, size.height * 0.2, 25, size.height * 0.15)
      ..lineTo(25, 30)
      ..lineTo(20, 25)
      ..lineTo(10, 25)
      ..lineTo(5, 30)
      ..lineTo(5, size.height * 0.15)
      ..quadraticBezierTo(10, size.height * 0.2, 5, size.height * 0.3)
      ..lineTo(5, size.height - 10)
      ..close();
    
    canvas.drawPath(basePath, paint);
    
    // Tonearm shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(basePath, shadowPaint);
    
    // Cartridge holder
    final cartridgePaint = Paint()
      ..color = Colors.grey[600]!
      ..style = PaintingStyle.fill;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(8, 20, 14, 15),
        const Radius.circular(2),
      ),
      cartridgePaint,
    );
    
    // Needle (stylus)
    final needlePaint = Paint()
      ..color = Colors.red[600]!
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(Offset(15, 28), 2, needlePaint);
    
    // Needle tip
    final needleTipPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(Offset(15, 28), 0.5, needleTipPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Meteor/shooting star painter
class MeteorPainter extends CustomPainter {
  final Animation<double> animation;
  final List<Meteor> meteors = List.generate(
    15,
    (_) => Meteor(
      x: math.Random().nextDouble(),
      y: math.Random().nextDouble(),
      speed: 0.3 + math.Random().nextDouble() * 1.2,
      length: 0.03 + math.Random().nextDouble() * 0.12,
      opacity: 0.2 + math.Random().nextDouble() * 0.6,
      thickness: 0.5 + math.Random().nextDouble() * 1.5,
    ),
  );

  MeteorPainter(this.animation) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    for (final meteor in meteors) {
      final progress = (animation.value * meteor.speed) % 1.5;
      
      if (progress < 1.0) {
        final startX = (meteor.x + progress) * size.width;
        final startY = (meteor.y - progress) * size.height;
        final endX = startX - meteor.length * size.width;
        final endY = startY + meteor.length * size.height;

        final paint = Paint()
          ..strokeWidth = meteor.thickness
          ..style = PaintingStyle.stroke
          ..shader = LinearGradient(
            colors: [
              Colors.transparent,
              Colors.white.withOpacity(meteor.opacity * 0.8),
              Colors.blue[100]!.withOpacity(meteor.opacity * 0.6),
              Colors.transparent,
            ],
            stops: const [0.0, 0.3, 0.7, 1.0],
          ).createShader(Rect.fromPoints(
            Offset(startX, startY),
            Offset(endX, endY),
          ));

        canvas.drawLine(
          Offset(startX, startY),
          Offset(endX, endY),
          paint,
        );
        
        // Add glow effect
        final glowPaint = Paint()
          ..color = Colors.white.withOpacity(meteor.opacity * 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
        
        canvas.drawCircle(
          Offset(startX, startY),
          2,
          glowPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Starry background painter
class StarryPainter extends CustomPainter {
  final List<Star> stars = List.generate(
    150,
    (_) => Star(
      x: math.Random().nextDouble(),
      y: math.Random().nextDouble(),
      size: math.Random().nextDouble() * 2,
      opacity: 0.1 + math.Random().nextDouble() * 0.8,
      twinkleSpeed: 1 + math.Random().nextDouble() * 3,
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final star in stars) {
      // Calculate twinkle effect
      final twinkle = (math.sin(DateTime.now().millisecondsSinceEpoch / 
          (1000 * star.twinkleSpeed)) + 1) / 2;
      final opacity = star.opacity * (0.5 + twinkle * 0.5);
      
      paint.color = Colors.white.withOpacity(opacity);
      
      // Draw star with glow
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.size,
        paint,
      );
      
      // Add subtle glow for brighter stars
      if (star.size > 1.5) {
        final glowPaint = Paint()
          ..color = Colors.white.withOpacity(opacity * 0.3)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, star.size * 2);
        
        canvas.drawCircle(
          Offset(star.x * size.width, star.y * size.height),
          star.size * 2,
          glowPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Data classes for painters
class Meteor {
  final double x;
  final double y;
  final double speed;
  final double length;
  final double opacity;
  final double thickness;

  Meteor({
    required this.x,
    required this.y,
    required this.speed,
    required this.length,
    required this.opacity,
    required this.thickness,
  });
}

class Star {
  final double x;
  final double y;
  final double size;
  final double opacity;
  final double twinkleSpeed;

  Star({
    required this.x,
    required this.y,
    required this.size,
    required this.opacity,
    required this.twinkleSpeed,
  });
}