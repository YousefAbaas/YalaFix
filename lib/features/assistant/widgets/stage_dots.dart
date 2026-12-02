import 'package:flutter/material.dart';

import '../../../theme.dart';

/// Row of small dots with one elongated active pill.
class StageDots extends StatelessWidget {
  final int total;
  final int current;
  const StageDots({super.key, this.total = 6, this.current = 5});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < total; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: i == current ? 16 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == current ? AppColors.indigo : AppColors.slate300,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
      ],
    );
  }
}
