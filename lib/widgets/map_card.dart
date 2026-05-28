import 'package:flutter/material.dart';
import 'map_card_impl_stub.dart' if (dart.library.html) 'map_card_impl_web.dart' as impl;

class MapCard extends StatelessWidget {
  final String query;
  final double height;
  final bool tint;
  final Color? tintColor;
  const MapCard({super.key, required this.query, this.height = 320, this.tint = false, this.tintColor});

  @override
  Widget build(BuildContext context) {
    final url = 'https://www.google.com/maps?q=${Uri.encodeComponent(query)}';
    final color = tintColor ?? Theme.of(context).colorScheme.primary.withValues(alpha: 0.04);
    return impl.buildMapChild(context, height, url, tint: tint, tintColor: color);
  }
}
