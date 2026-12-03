import 'package:flutter/material.dart';

import 'motion.dart';

/// Number that counts up from zero the first time it is shown. Shows the final
/// value immediately under reduce-motion.
class CountUp extends StatelessWidget {
  final double value;
  final int decimals;
  final String prefix;
  final String suffix;
  final TextStyle? style;
  final Duration duration;

  const CountUp({
    super.key,
    required this.value,
    this.decimals = 0,
    this.prefix = '',
    this.suffix = '',
    this.style,
    this.duration = Motion.slow,
  });

  @override
  Widget build(BuildContext context) {
    String fmt(double v) => '$prefix${v.toStringAsFixed(decimals)}$suffix';
    if (Motion.reduced(context)) return Text(fmt(value), style: style);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: duration,
      curve: Motion.enter,
      builder: (context, v, _) => Text(fmt(v), style: style),
    );
  }
}
