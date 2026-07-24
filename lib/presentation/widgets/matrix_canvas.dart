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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardBg = isSelected
        ? theme.colorScheme.primary.withOpacity(0.2)
        : (isDark ? AppTheme.surfaceLight : Colors.white);

    final borderColor = isSelected
        ? theme.colorScheme.primary
        : (isDark
            ? AppTheme.surfaceLight.withOpacity(0.8)
            : Colors.grey.withOpacity(0.3));

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withOpacity(0.3),
                    blurRadius: 10,
                    spreadRadius: 1,
                  )
                ]
              : [
                  if (!isDark)
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    )
                ],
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
                painter: MatrixShapePainter(
                  cellShape: cellShape!,
                  primaryColor: theme.colorScheme.primary,
                  secondaryColor: theme.colorScheme.secondary,
                ),
                child: const SizedBox.expand(),
              ),
      ),
    );
  }
}

class MatrixShapePainter extends CustomPainter {
  final MatrixCellShape cellShape;
  final Color primaryColor;
  final Color secondaryColor;

  MatrixShapePainter({
    required this.cellShape,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = (min(size.width, size.height) / 2.8) * cellShape.scale;

    final fillPaint = Paint()
      ..color = cellShape.isFilled ? primaryColor : secondaryColor
      ..style = cellShape.isFilled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final outlinePaint = Paint()
      ..color = primaryColor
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
      case ShapeType.pentagon:
        for (int i = 0; i < 5; i++) {
          double angle = (i * 2 * pi / 5) - pi / 2;
          double x = baseRadius * cos(angle);
          double y = baseRadius * sin(angle);
          if (i == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        path.close();
        break;
      case ShapeType.arrow:
        final w = baseRadius * 0.4;
        final h = baseRadius;
        path.moveTo(0, -h);
        path.lineTo(h * 0.8, -h * 0.2);
        path.lineTo(w, -h * 0.2);
        path.lineTo(w, h);
        path.lineTo(-w, h);
        path.lineTo(-w, -h * 0.2);
        path.lineTo(-h * 0.8, -h * 0.2);
        path.close();
        break;
      case ShapeType.dotGrid:
        canvas.drawRect(
          Rect.fromCircle(center: Offset.zero, radius: baseRadius),
          outlinePaint,
        );
        for (int row = -1; row <= 1; row++) {
          for (int col = -1; col <= 1; col++) {
            canvas.drawCircle(
              Offset(col * baseRadius * 0.5, row * baseRadius * 0.5),
              2.5,
              dotPaint,
            );
          }
        }
        break;
      case ShapeType.concentricCircles:
        for (int i = 1; i <= cellShape.count; i++) {
          canvas.drawCircle(
            Offset.zero,
            (baseRadius / cellShape.count) * i,
            outlinePaint,
          );
        }
        break;
    }

    if (cellShape.shape != ShapeType.dotGrid && cellShape.shape != ShapeType.concentricCircles) {
      canvas.drawPath(path, fillPaint);
      if (cellShape.isFilled) {
        canvas.drawPath(path, outlinePaint);
      }
    }

    // Render quadrant shading if specified
    if (cellShape.quadrant > 0) {
      final quadPath = Path();
      final r = baseRadius;
      switch (cellShape.quadrant) {
        case 1: // Top-Right
          quadPath.moveTo(0, 0);
          quadPath.lineTo(r, 0);
          quadPath.arcToPoint(Offset(0, -r), radius: Radius.circular(r));
          break;
        case 2: // Top-Left
          quadPath.moveTo(0, 0);
          quadPath.lineTo(0, -r);
          quadPath.arcToPoint(Offset(-r, 0), radius: Radius.circular(r));
          break;
        case 3: // Bottom-Left
          quadPath.moveTo(0, 0);
          quadPath.lineTo(-r, 0);
          quadPath.arcToPoint(Offset(0, r), radius: Radius.circular(r));
          break;
        case 4: // Bottom-Right
          quadPath.moveTo(0, 0);
          quadPath.lineTo(0, r);
          quadPath.arcToPoint(Offset(r, 0), radius: Radius.circular(r));
          break;
      }
      quadPath.close();
      canvas.drawPath(quadPath, fillPaint);
    }

    // Draw inner count dots if count > 1
    if (cellShape.count > 1 && cellShape.shape != ShapeType.concentricCircles) {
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
    return oldDelegate.cellShape != cellShape ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}
