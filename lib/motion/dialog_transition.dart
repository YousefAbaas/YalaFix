import 'package:flutter/material.dart';

import '../theme.dart';
import 'motion.dart';

/// Like [showDialog] but with a fade + scale-up entrance (fade only under
/// reduce-motion).
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color barrierColor = AppColors.sheetScrim,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: barrierColor,
    transitionDuration: Motion.medium,
    pageBuilder: (ctx, _, __) => builder(ctx),
    transitionBuilder: (ctx, animation, _, child) {
      final fade = animation.drive(CurveTween(curve: Curves.easeOut));
      if (Motion.reduced(ctx))
        return FadeTransition(opacity: fade, child: child);
      final scale = animation
          .drive(CurveTween(curve: Motion.pop))
          .drive(Tween<double>(begin: 0.9, end: 1));
      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(scale: scale, child: child),
      );
    },
  );
}
