import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../motion/motion.dart';
import '../../motion/shake.dart';
import '../../theme.dart';

/// Row of single-digit boxes with auto-advance, paste support and an animated
/// focus ring. The first box is on the start side (right in RTL).
class OtpField extends StatefulWidget {
  final int length;
  final String? error;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;

  const OtpField({
    super.key,
    this.length = 6,
    this.error,
    required this.onChanged,
    this.onCompleted,
  });

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  late final List<TextEditingController> _controllers = List.generate(
      widget.length, (_) => TextEditingController());
  late final List<FocusNode> _nodes =
      List.generate(widget.length, (_) => FocusNode());

  String get _code => _controllers.map((c) => c.text).join();

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _onChanged(int index, String value) {
    if (value.length > 1) {
      // Pasted / auto-filled code: spread it over the boxes.
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (var i = 0; i < widget.length; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final last = (digits.length.clamp(1, widget.length)) - 1;
      _nodes[last].requestFocus();
    } else if (value.isNotEmpty && index < widget.length - 1) {
      _nodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _nodes[index - 1].requestFocus();
    }
    final code = _code;
    widget.onChanged(code);
    if (code.length == widget.length) widget.onCompleted?.call(code);
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.error != null;
    return Column(
      children: [
        Shake(
          trigger: widget.error,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < widget.length; i++)
                _Box(
                  controller: _controllers[i],
                  node: _nodes[i],
                  hasError: hasError,
                  onChanged: (v) => _onChanged(i, v),
                ),
            ],
          ),
        ),
        AnimatedSize(
          duration: Motion.base,
          curve: Motion.standard,
          child: AnimatedSwitcher(
            duration: Motion.base,
            child: widget.error == null
                ? const SizedBox(key: ValueKey('ok'), width: double.infinity)
                : Padding(
                    key: ValueKey(widget.error),
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(widget.error!,
                        style: const TextStyle(
                            color: AppColors.error, fontSize: 12)),
                  ),
          ),
        ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode node;
  final bool hasError;
  final ValueChanged<String> onChanged;
  const _Box({
    required this.controller,
    required this.node,
    required this.hasError,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: node,
      builder: (context, child) {
        final focused = node.hasFocus;
        final border = hasError ? AppColors.error : AppColors.orange;
        return AnimatedContainer(
          duration: Motion.fast,
          curve: Motion.standard,
          width: 46,
          height: 54,
          decoration: BoxDecoration(
            color: hasError ? AppColors.errorBg : const Color(0xFFFAF3EA),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border, width: focused ? 2 : 1),
            boxShadow: focused
                ? [
                    BoxShadow(
                        color: border.withAlpha(64),
                        blurRadius: 8,
                        spreadRadius: 1)
                  ]
                : const [],
          ),
          child: child,
        );
      },
      child: Center(
        child: TextField(
          controller: controller,
          focusNode: node,
          onChanged: onChanged,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF5B3A06)),
          decoration: const InputDecoration(
              border: InputBorder.none, isCollapsed: true, counterText: ''),
        ),
      ),
    );
  }
}
