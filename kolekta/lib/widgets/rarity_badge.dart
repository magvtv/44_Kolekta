import 'package:flutter/material.dart';
import '../models/collectible.dart';

class RarityBadge extends StatelessWidget {
  final Rarity rarity;
  final double size;

  const RarityBadge({
    super.key,
    required this.rarity,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    final label = _getLabel();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: size * 0.25,
          ),
        ),
      ),
    );
  }

  Color _getColor() {
    switch (rarity) {
      case Rarity.common:
        return Colors.grey;
      case Rarity.rare:
        return const Color(0xFF00E5FF);
      case Rarity.legendary:
        return const Color(0xFFD50000);
    }
  }

  String _getLabel() {
    switch (rarity) {
      case Rarity.common:
        return 'K';
      case Rarity.rare:
        return 'M';
      case Rarity.legendary:
        return 'C';
    }
  }
}