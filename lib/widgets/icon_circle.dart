import 'package:flutter/material.dart';

class IconCircle extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color? color;
  const IconCircle({super.key, required this.icon, this.size = 40, this.color});

  @override
  Widget build(BuildContext context) {
    final base = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: base.withValues(alpha: 0.08),
        border: Border.all(color: base.withValues(alpha: 0.2)),
      ),
      child: Icon(icon, color: base),
    );
  }
}
