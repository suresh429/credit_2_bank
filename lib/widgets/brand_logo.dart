import 'package:flutter/material.dart';

class BrandLogo extends StatelessWidget {
  final double size;
  const BrandLogo({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 100,
      alignment: Alignment.center,
      // decoration: BoxDecoration(
      //   shape: BoxShape.circle,
      //   color: primary.withValues(alpha: 0.08),
      //   border: Border.all(color: primary.withValues(alpha: 0.2)),
      // ),
      child: Image.asset('assets/web_logo.png'),
    );
  }
}
