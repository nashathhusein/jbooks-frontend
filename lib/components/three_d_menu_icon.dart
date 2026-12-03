import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';

/// Supported 3D icon types for the Jbooks sidebar drawer and navigation cards.
enum ThreeDIconType {
  chartOfAccounts,
  productAndServices,
  contacts,
  customers,
  suppliers,
}

/// Custom-rendered 3D isometric / glossy sidebar menu icon.
class ThreeDMenuIcon extends StatelessWidget {
  const ThreeDMenuIcon({
    super.key,
    required this.type,
    required this.isActive,
    this.size = 36,
  });

  final ThreeDIconType type;
  final bool isActive;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isActive
              ? const [
                  Color(0xFFECFDF5),
                  Color(0xFFD1FAE5),
                ]
              : const [
                  Color(0xFFF8FAFC),
                  Color(0xFFE2E8F0),
                ],
        ),
        border: Border.all(
          color: isActive
              ? AppColors.brandPrimary.withValues(alpha: 0.35)
              : AppColors.slate200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (isActive ? AppColors.brandPrimary : AppColors.slate800)
                .withValues(alpha: isActive ? 0.22 : 0.10),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
          BoxShadow(
            color: AppColors.white.withValues(alpha: 0.9),
            blurRadius: 1,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Subtle inner top specular reflection
          Positioned(
            top: 2,
            left: 4,
            right: 4,
            height: size * 0.26,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.white.withValues(alpha: 0.75),
                    AppColors.white.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          CustomPaint(
            size: Size(size, size),
            painter: _ThreeDIconPainter(
              type: type,
              isActive: isActive,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThreeDIconPainter extends CustomPainter {
  const _ThreeDIconPainter({
    required this.type,
    required this.isActive,
  });

  final ThreeDIconType type;
  final bool isActive;

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case ThreeDIconType.chartOfAccounts:
        _paintChartOfAccounts3D(canvas, size);
      case ThreeDIconType.productAndServices:
        _paintProductBox3D(canvas, size);
      case ThreeDIconType.contacts:
        _paintContacts3D(canvas, size);
      case ThreeDIconType.customers:
        _paintCustomers3D(canvas, size);
      case ThreeDIconType.suppliers:
        _paintSuppliers3D(canvas, size);
    }
  }

  void _paintChartOfAccounts3D(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final topColor =
        isActive ? const Color(0xFF34D399) : const Color(0xFFCBD5E1);
    final leftColor =
        isActive ? AppColors.brandPrimary : const Color(0xFF94A3B8);
    final rightColor =
        isActive ? const Color(0xFF004D29) : const Color(0xFF64748B);
    final accentColor =
        isActive ? const Color(0xFFF59E0B) : const Color(0xFF94A3B8);
    final shadowColor =
        (isActive ? const Color(0xFF064E3B) : AppColors.slate800)
            .withValues(alpha: 0.18);

    // Isometric hierarchy connector lines
    final linePaint = Paint()
      ..color = accentColor
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final topCenter = Offset(w * 0.50, h * 0.34);
    final leftCenter = Offset(w * 0.29, h * 0.68);
    final rightCenter = Offset(w * 0.71, h * 0.68);

    canvas.drawLine(
      Offset(topCenter.dx, topCenter.dy + h * 0.06),
      Offset(leftCenter.dx, leftCenter.dy - h * 0.06),
      linePaint,
    );
    canvas.drawLine(
      Offset(topCenter.dx, topCenter.dy + h * 0.06),
      Offset(rightCenter.dx, rightCenter.dy - h * 0.06),
      linePaint,
    );

    // Draw lower-left and lower-right 3D isometric ledger cubes
    _drawIsoCube(
      canvas: canvas,
      center: leftCenter,
      rx: w * 0.14,
      ry: h * 0.08,
      height: h * 0.14,
      topColor: topColor,
      leftColor: leftColor,
      rightColor: rightColor,
      shadowColor: shadowColor,
    );
    _drawIsoCube(
      canvas: canvas,
      center: rightCenter,
      rx: w * 0.14,
      ry: h * 0.08,
      height: h * 0.14,
      topColor: topColor,
      leftColor: leftColor,
      rightColor: rightColor,
      shadowColor: shadowColor,
    );

    // Draw top root 3D isometric ledger cube with gold/accent top highlight
    _drawIsoCube(
      canvas: canvas,
      center: topCenter,
      rx: w * 0.17,
      ry: h * 0.095,
      height: h * 0.15,
      topColor: isActive ? const Color(0xFFFDE68A) : const Color(0xFFE2E8F0),
      leftColor: isActive ? const Color(0xFFD97706) : leftColor,
      rightColor: isActive ? const Color(0xFFB45309) : rightColor,
      shadowColor: shadowColor,
    );
  }

  void _paintProductBox3D(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final center = Offset(w * 0.48, h * 0.44);
    final rx = w * 0.28;
    final ry = h * 0.14;
    final boxHeight = h * 0.30;

    final topColor =
        isActive ? const Color(0xFF34D399) : const Color(0xFFE2E8F0);
    final leftColor =
        isActive ? AppColors.brandPrimary : const Color(0xFF94A3B8);
    final rightColor =
        isActive ? AppColors.brandPrimaryHover : const Color(0xFF64748B);
    final tapeColor =
        isActive ? const Color(0xFFFDE68A) : const Color(0xFFCBD5E1);
    final shadowColor =
        (isActive ? const Color(0xFF064E3B) : AppColors.slate800)
            .withValues(alpha: 0.20);

    // Main 3D isometric parcel cube
    _drawIsoCube(
      canvas: canvas,
      center: center,
      rx: rx,
      ry: ry,
      height: boxHeight,
      topColor: topColor,
      leftColor: leftColor,
      rightColor: rightColor,
      shadowColor: shadowColor,
    );

    // Packing tape highlight across top face
    final tapePaint = Paint()
      ..color = tapeColor
      ..style = PaintingStyle.fill;

    final tapePath = Path()
      ..moveTo(center.dx - rx * 0.22, center.dy - ry * 0.78)
      ..lineTo(center.dx + rx * 0.22, center.dy - ry * 0.34)
      ..lineTo(center.dx + rx * 0.22, center.dy + ry * 0.78)
      ..lineTo(center.dx - rx * 0.22, center.dy + ry * 0.34)
      ..close();
    canvas.drawPath(tapePath, tapePaint);

    // Subtle 3D tag/badge on lower-right corner
    final badgeCenter = Offset(w * 0.74, h * 0.68);
    final badgeShadow = Paint()
      ..color = shadowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
    canvas.drawCircle(
      Offset(badgeCenter.dx, badgeCenter.dy + 1.2),
      w * 0.10,
      badgeShadow,
    );

    final badgePaint = Paint()
      ..color = isActive ? const Color(0xFFF59E0B) : const Color(0xFF64748B)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(badgeCenter, w * 0.095, badgePaint);

    final badgeHighlight = Paint()
      ..color = AppColors.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(badgeCenter.dx - 1, badgeCenter.dy - 1),
      w * 0.032,
      badgeHighlight,
    );
  }

  void _paintContacts3D(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final backColor =
        isActive ? const Color(0xFF047857) : const Color(0xFF64748B);
    final frontLeft =
        isActive ? AppColors.brandPrimary : const Color(0xFF94A3B8);
    final frontTop =
        isActive ? const Color(0xFF34D399) : const Color(0xFFE2E8F0);
    final accentColor =
        isActive ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1);
    final shadowColor =
        (isActive ? const Color(0xFF064E3B) : AppColors.slate800)
            .withValues(alpha: 0.20);

    // Soft drop shadow beneath 3D contact book
    final shadowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.26, w * 0.58, h * 0.56),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      shadowRect,
      Paint()
        ..color = shadowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0),
    );

    // Back layered card for 3D depth
    final backCard = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.20, w * 0.50, h * 0.54),
      const Radius.circular(4),
    );
    canvas.drawRRect(backCard, Paint()..color = backColor);

    // Front 3D directory card
    final frontRect = Rect.fromLTWH(w * 0.22, h * 0.26, w * 0.50, h * 0.52);
    final frontCard = RRect.fromRectAndRadius(frontRect, const Radius.circular(4));
    final frontGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [frontTop, frontLeft],
    );
    canvas.drawRRect(
      frontCard,
      Paint()..shader = frontGradient.createShader(frontRect),
    );

    // Gold/metallic 3D side index tabs
    for (var i = 0; i < 3; i++) {
      final tabY = h * (0.31 + i * 0.14);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.72, tabY, w * 0.08, h * 0.08),
          const Radius.circular(2),
        ),
        Paint()..color = accentColor,
      );
    }

    // 3D Contact silhouette inside the card
    final avatarPaint = Paint()..color = AppColors.white.withValues(alpha: 0.92);
    canvas.drawCircle(Offset(w * 0.47, h * 0.43), w * 0.085, avatarPaint);
    final shoulders = Path()
      ..moveTo(w * 0.33, h * 0.66)
      ..quadraticBezierTo(w * 0.47, h * 0.52, w * 0.61, h * 0.66)
      ..close();
    canvas.drawPath(shoulders, avatarPaint);
  }

  void _paintCustomers3D(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shadowColor = const Color(0xFF064E3B).withValues(alpha: 0.20);
    final primaryDark = AppColors.brandPrimaryHover;
    final primaryMid = AppColors.brandPrimary;
    final primaryLight = const Color(0xFF34D399);

    // Base shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.77),
        width: w * 0.56,
        height: h * 0.12,
      ),
      Paint()
        ..color = shadowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0),
    );

    // 3D Shoulders dome
    final bodyRect = Rect.fromLTWH(w * 0.24, h * 0.49, w * 0.52, h * 0.26);
    final bodyPath = Path()
      ..moveTo(w * 0.24, h * 0.74)
      ..quadraticBezierTo(w * 0.50, h * 0.44, w * 0.76, h * 0.74)
      ..close();
    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryLight, primaryMid, primaryDark],
        ).createShader(bodyRect),
    );

    // 3D Head sphere with specular highlight
    final headCenter = Offset(w * 0.50, h * 0.35);
    final headRadius = w * 0.14;
    canvas.drawCircle(
      headCenter,
      headRadius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [primaryLight, primaryMid, primaryDark],
        ).createShader(Rect.fromCircle(center: headCenter, radius: headRadius)),
    );

    // Gold 3D verified star/dot accent
    canvas.drawCircle(
      Offset(w * 0.71, h * 0.31),
      w * 0.065,
      Paint()..color = const Color(0xFFF59E0B),
    );
  }

  void _paintSuppliers3D(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shadowColor = const Color(0xFF064E3B).withValues(alpha: 0.20);

    // 3D Isometric supply building / warehouse block
    _drawIsoCube(
      canvas: canvas,
      center: Offset(w * 0.50, h * 0.43),
      rx: w * 0.26,
      ry: h * 0.12,
      height: h * 0.28,
      topColor: const Color(0xFFFDE68A),
      leftColor: AppColors.brandPrimary,
      rightColor: AppColors.brandPrimaryHover,
      shadowColor: shadowColor,
    );

    // Highlighted door / dock on left face
    final doorPath = Path()
      ..moveTo(w * 0.33, h * 0.57)
      ..lineTo(w * 0.42, h * 0.62)
      ..lineTo(w * 0.42, h * 0.76)
      ..lineTo(w * 0.33, h * 0.71)
      ..close();
    canvas.drawPath(
      doorPath,
      Paint()..color = AppColors.white.withValues(alpha: 0.85),
    );
  }

  void _drawIsoCube({
    required Canvas canvas,
    required Offset center,
    required double rx,
    required double ry,
    required double height,
    required Color topColor,
    required Color leftColor,
    required Color rightColor,
    required Color shadowColor,
  }) {
    final top = Offset(center.dx, center.dy - ry);
    final right = Offset(center.dx + rx, center.dy);
    final bottom = Offset(center.dx, center.dy + ry);
    final left = Offset(center.dx - rx, center.dy);

    final bottomRight = Offset(right.dx, right.dy + height);
    final bottomCenter = Offset(bottom.dx, bottom.dy + height);
    final bottomLeft = Offset(left.dx, left.dy + height);

    // Soft base drop shadow
    final shadowPath = Path()
      ..moveTo(bottomLeft.dx, bottomLeft.dy + 1.5)
      ..lineTo(bottomCenter.dx, bottomCenter.dy + 2.0)
      ..lineTo(bottomRight.dx, bottomRight.dy + 1.5)
      ..lineTo(center.dx, center.dy + height + 1.0)
      ..close();
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = shadowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );

    // Left shaded face
    final leftPath = Path()
      ..moveTo(left.dx, left.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(bottomCenter.dx, bottomCenter.dy)
      ..lineTo(bottomLeft.dx, bottomLeft.dy)
      ..close();
    canvas.drawPath(leftPath, Paint()..color = leftColor);

    // Right darker shaded face
    final rightPath = Path()
      ..moveTo(bottom.dx, bottom.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(bottomRight.dx, bottomRight.dy)
      ..lineTo(bottomCenter.dx, bottomCenter.dy)
      ..close();
    canvas.drawPath(rightPath, Paint()..color = rightColor);

    // Lit top face
    final topPath = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(left.dx, left.dy)
      ..close();
    canvas.drawPath(topPath, Paint()..color = topColor);

    // Crisp specular edge highlight along top edges
    final edgePaint = Paint()
      ..color = AppColors.white.withValues(alpha: 0.55)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    canvas.drawLine(left, bottom, edgePaint);
    canvas.drawLine(bottom, right, edgePaint);
  }

  @override
  bool shouldRepaint(covariant _ThreeDIconPainter oldDelegate) {
    return oldDelegate.type != type || oldDelegate.isActive != isActive;
  }
}
