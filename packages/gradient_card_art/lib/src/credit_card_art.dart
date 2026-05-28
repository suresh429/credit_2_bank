import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'models.dart';

class CreditCardArt extends StatelessWidget {
  final GradientCardData data;
  final double borderRadius;
  final double elevation;
  final bool showGlossOverlay;
  final bool showWorldMapOverlay;
  final EdgeInsets padding;

  const CreditCardArt({
    super.key,
    required this.data,
    this.borderRadius = 22,
    this.elevation = 24,
    this.showGlossOverlay = true,
    this.showWorldMapOverlay = true,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: data.gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            transform: const GradientRotation(math.pi / 4), // ✅ 45°
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: elevation,
              spreadRadius: 2,
            ),
          ],
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Stack(
          children: [
            if (showWorldMapOverlay)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _WorldMapPainter(
                      color: Colors.white.withOpacity(0.10),
                    ),
                  ),
                ),
              ),

            if (showGlossOverlay)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.18),
                          Colors.white.withOpacity(0.06),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.25, 0.75],
                        transform:
                        const GradientRotation(math.pi / 4), // ✅ 45°
                      ),
                    ),
                  ),
                ),
              ),

            Padding(
              padding: padding,
              child: LayoutBuilder(
                builder: (context, c) {
                  final h = c.maxHeight;
                  final w = c.maxWidth;
                  final s = (math.min(w / 320, h / 200)).clamp(0.5, 1.0);

                  final brandStyle =
                  theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    fontSize:
                    (theme.textTheme.titleMedium?.fontSize ?? 16) * s,
                  );

                  final numberStyle =
                  theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.0,
                    fontSize:
                    (theme.textTheme.titleLarge?.fontSize ?? 20) * s,
                  );

                  final labelStyle =
                  theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                    letterSpacing: 1.2,
                    fontSize:
                    (theme.textTheme.bodySmall?.fontSize ?? 10) * s,
                  );

                  final valueStyle =
                  theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize:
                    (theme.textTheme.bodyMedium?.fontSize ?? 14) * s,
                  );

                  final expiryStyle =
                  theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize:
                    (theme.textTheme.bodyMedium?.fontSize ?? 14) * s,
                  );

                  return FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topLeft,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: c.maxWidth,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Transform.scale(scale: s, child: _ChipArt()),
                              Text(data.brand, style: brandStyle),
                            ],
                          ),
                        ),
                        SizedBox(height: 12 * s),
                        Text(
                          data.number,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: numberStyle,
                        ),
                        SizedBox(height: 6 * s),
                        SizedBox(
                          width: c.maxWidth,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('CARDHOLDER NAME', style: labelStyle),
                                  SizedBox(height: 2 * s),
                                  Text('YOUR NAME', style: valueStyle),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('VALID THRU', style: labelStyle),
                                  SizedBox(height: 2 * s),
                                  Text(data.expiry, style: expiryStyle),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipArt extends StatelessWidget {
  const _ChipArt();

  @override
  Widget build(BuildContext context) {
    final chipBase = LinearGradient(
      colors: [Colors.amber.shade200, Colors.amber.shade700],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      transform: const GradientRotation(math.pi / 4),
    );

    return Container(
      width: 46,
      height: 34,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: chipBase,
        border: Border.all(
          color: Colors.black.withOpacity(0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: CustomPaint(
        painter: _ChipLinesPainter(
          color: Colors.black.withOpacity(0.30),
        ),
      ),
    );
  }
}

class _ChipLinesPainter extends CustomPainter {
  final Color color;

  _ChipLinesPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(7),
    );

    canvas.drawRRect(rrect, paint);

    for (final dy in [8.0, 16.0, 24.0]) {
      canvas.drawLine(
        Offset(6, dy),
        Offset(size.width - 6, dy),
        paint,
      );
    }

    for (final dx in [12.0, size.width - 12.0]) {
      canvas.drawLine(
        Offset(dx, 6),
        Offset(dx, size.height - 6),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ChipLinesPainter oldDelegate) => false;
}

class _WorldMapPainter extends CustomPainter {
  final Color color;

  _WorldMapPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final euroAfrica = Path()
      ..moveTo(size.width * 0.55, size.height * 0.25)
      ..quadraticBezierTo(
          size.width * 0.70, size.height * 0.20, size.width * 0.78, size.height * 0.33)
      ..quadraticBezierTo(
          size.width * 0.75, size.height * 0.45, size.width * 0.62, size.height * 0.52)
      ..quadraticBezierTo(
          size.width * 0.50, size.height * 0.50, size.width * 0.48, size.height * 0.38)
      ..close();

    final americas = Path()
      ..moveTo(size.width * 0.25, size.height * 0.30)
      ..quadraticBezierTo(
          size.width * 0.35, size.height * 0.25, size.width * 0.40, size.height * 0.36)
      ..quadraticBezierTo(
          size.width * 0.32, size.height * 0.48, size.width * 0.24, size.height * 0.55)
      ..quadraticBezierTo(
          size.width * 0.18, size.height * 0.46, size.width * 0.20, size.height * 0.36)
      ..close();

    final asia = Path()
      ..moveTo(size.width * 0.70, size.height * 0.40)
      ..quadraticBezierTo(
          size.width * 0.84, size.height * 0.36, size.width * 0.90, size.height * 0.45)
      ..quadraticBezierTo(
          size.width * 0.86, size.height * 0.58, size.width * 0.72, size.height * 0.62)
      ..quadraticBezierTo(
          size.width * 0.66, size.height * 0.52, size.width * 0.70, size.height * 0.40)
      ..close();

    final australia = Path()
      ..moveTo(size.width * 0.80, size.height * 0.70)
      ..quadraticBezierTo(
          size.width * 0.86, size.height * 0.68, size.width * 0.90, size.height * 0.76)
      ..quadraticBezierTo(
          size.width * 0.86, size.height * 0.82, size.width * 0.78, size.height * 0.80)
      ..quadraticBezierTo(
          size.width * 0.76, size.height * 0.74, size.width * 0.80, size.height * 0.70)
      ..close();

    canvas
      ..drawPath(euroAfrica, paint)
      ..drawPath(americas, paint)
      ..drawPath(asia, paint)
      ..drawPath(australia, paint);
  }

  @override
  bool shouldRepaint(covariant _WorldMapPainter oldDelegate) => false;
}
