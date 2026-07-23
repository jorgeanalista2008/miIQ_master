import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../logic/matrix_generator.dart';

class MatrixCellWidget extends StatelessWidget {
  final MatrixCellShape? cellShape;
  final bool isSelected;
  final VoidCallback? onTap;

  const MatrixCellWidget({
    super.key,
    required this.cellShape,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryCyan.withOpacity(0.2)
              : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryCyan
                : AppTheme.surfaceLight.withOpacity(0.8),
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primaryCyan.withOpacity(0.3),
                    blurRadius: 10,
                    spreadRadius: 1,
                  )
                ]
              : null,
        ),
        padding: const EdgeInsets.all(8),
        child: cellShape == null
            ? Center(
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppTheme.accentOrange.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.accentOrange, width: 2),
                  ),
                  child: const Center(
                    child: Text(
                      '?',
                      style: TextStyle(
                        color: AppTheme.accentOrange,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              )
            : CustomPaint(
                painter: MatrixShapePainter(cellShape: cellShape!),
                child: const SizedBox.expand(),
              ),
      ),
    );
  }
}

class MatrixShapePainter extends CustomPainter {
  final MatrixCellShape cellShape;

  MatrixShapePainter({required this.cellShape});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = (min(size.width, size.height) / 2.8) * cellShape.scale;

    final fillPaint = Paint()
      ..color = cellShape.isFilled ? AppTheme.primaryCyan : AppTheme.secondaryPurple
      ..style = cellShape.isFilled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final outlinePaint = Paint()
      ..color = AppTheme.primaryCyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final dotPaint = Paint()
      ..color = AppTheme.accentGreen
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(cellShape.rotation * pi / 180);

    final path = Path();

    switch (cellShape.shape) {
      case ShapeType.square:
        final rect = Rect.fromCircle(center: Offset.zero, radius: baseRadius);
        path.addRect(rect);
        break;
      case ShapeType.circle:
        path.addOval(Rect.fromCircle(center: Offset.zero, radius: baseRadius));
        break;
      case ShapeType.triangle:
        path.moveTo(0, -baseRadius);
        path.lineTo(baseRadius * 0.866, baseRadius * 0.5);
        path.lineTo(-baseRadius * 0.866, baseRadius * 0.5);
        path.close();
        break;
      case ShapeType.diamond:
        path.moveTo(0, -baseRadius);
        path.lineTo(baseRadius, 0);
        path.lineTo(0, baseRadius);
        path.lineTo(-baseRadius, 0);
        path.close();
        break;
      case ShapeType.cross:
        final w = baseRadius * 0.35;
        final h = baseRadius;
        path.moveTo(-w, -h);
        path.lineTo(w, -h);
        path.lineTo(w, -w);
        path.lineTo(h, -w);
        path.lineTo(h, w);
        path.lineTo(w, w);
        path.lineTo(w, h);
        path.lineTo(-w, h);
        path.lineTo(-w, w);
        path.lineTo(-h, w);
        path.lineTo(-h, -w);
        path.lineTo(-w, -w);
        path.close();
        break;
      case ShapeType.star:
        for (int i = 0; i < 5; i++) {
          double outerAngle = i * 4 * pi / 5 - pi / 2;
          double x = baseRadius * cos(outerAngle);
          double y = baseRadius * sin(outerAngle);
          if (i == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        path.close();
        break;
    }

    canvas.drawPath(path, fillPaint);
    if (cellShape.isFilled) {
      canvas.drawPath(path, outlinePaint);
    }

    // Draw inner count dots if count > 1
    if (cellShape.count > 1) {
      final double spacing = baseRadius * 0.4;
      for (int i = 0; i < cellShape.count; i++) {
        double offsetX = (i - (cellShape.count - 1) / 2) * spacing;
        canvas.drawCircle(Offset(offsetX, 0), 3.0, dotPaint);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MatrixShapePainter oldDelegate) {
    return oldDelegate.cellShape != cellShape;
  }
}
