import 'package:flutter/material.dart';

/// A deliberately simple geometric humanoid silhouette (head, torso,
/// arms, legs) used as the tap surface for body-region markers. This is
/// not a photo-realistic or anatomically detailed figure — no real
/// illustration asset exists for this product yet, and a simplified
/// outline is sufficient to anchor region markers.
class BodySilhouettePainter extends CustomPainter {
  const BodySilhouettePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final w = size.width;
    final h = size.height;

    // Head
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.08),
        width: w * 0.22,
        height: h * 0.1,
      ),
      paint,
    );
    // Torso
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.32, h * 0.14, w * 0.36, h * 0.32),
        Radius.circular(w * 0.06),
      ),
      paint,
    );
    // Left arm
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.16, w * 0.14, h * 0.3),
        Radius.circular(w * 0.05),
      ),
      paint,
    );
    // Right arm
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.72, h * 0.16, w * 0.14, h * 0.3),
        Radius.circular(w * 0.05),
      ),
      paint,
    );
    // Left leg
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.34, h * 0.48, w * 0.14, h * 0.42),
        Radius.circular(w * 0.05),
      ),
      paint,
    );
    // Right leg
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.52, h * 0.48, w * 0.14, h * 0.42),
        Radius.circular(w * 0.05),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant BodySilhouettePainter oldDelegate) =>
      oldDelegate.color != color;
}
