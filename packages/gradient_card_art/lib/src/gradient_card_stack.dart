import 'package:flutter/material.dart';

import '../gradient_card_art.dart';

class GradientCardStack extends StatelessWidget {
  final List<GradientCardData> cards;
  final double borderRadius;

  const GradientCardStack({
    super.key,
    required this.cards,
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    final data = _normalized(cards);

    final bgColors = [
      Colors.transparent,
      data[1].gradient.first.withOpacity(0.12),
      data[1].gradient.last.withOpacity(0.26),
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: bgColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              final cardW = w * 0.70;
              final cardH = cardW * 0.625;
              final dx = cardW * 0.18;
              final dy = cardH * 0.12;

              return Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.hardEdge,
                children: [
                  Transform.translate(
                    offset: Offset(-dx, -dy * 0.2),
                    child: Transform.rotate(
                      angle: 0.07,
                      child: _cardFace(data[0], cardW, cardH),
                    ),
                  ),
                  Transform.rotate(
                    angle: 0.02,
                    child: _cardFace(data[1], cardW, cardH),
                  ),
                  Transform.translate(
                    offset: Offset(dx, -dy),
                    child: Transform.rotate(
                      angle: -0.06,
                      child: _cardFace(data[2], cardW, cardH),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<GradientCardData> _normalized(List<GradientCardData> src) {
    if (src.length >= 3) return src.take(3).toList();
    if (src.isEmpty) {
      return const [
        GradientCardData(
          brand: 'BANK',
          number: '1234 5678 9012 3456',
          expiry: '00/00',
          gradient: [Colors.grey, Colors.blueGrey],
        ),
        GradientCardData(
          brand: 'BANK',
          number: '1234 5678 9012 3456',
          expiry: '00/00',
          gradient: [Colors.grey, Colors.blueGrey],
        ),
        GradientCardData(
          brand: 'BANK',
          number: '1234 5678 9012 3456',
          expiry: '00/00',
          gradient: [Colors.grey, Colors.blueGrey],
        ),
      ];
    }
    return [
      ...src,
      for (int i = src.length; i < 3; i++) src.last,
    ];
  }

  Widget _cardFace(GradientCardData data, double w, double h) {
    return SizedBox(
      width: w,
      height: h,
      child: CreditCardArt(
        data: data,
        elevation: 16,
        showGlossOverlay: true,
        showWorldMapOverlay: true,
      ),
    );
  }
}
