import 'package:flutter/material.dart';

import '../../theme.dart';

/// Round technician photo with a neutral fallback when the asset is missing.
class TechAvatar extends StatelessWidget {
  final double size;
  const TechAvatar({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFF1F1F4),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/technician.png',
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            Icon(Icons.person, size: size * 0.6, color: AppColors.slate400),
      ),
    );
  }
}
