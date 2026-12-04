import 'package:flutter/material.dart';

import '../../../theme.dart';

class ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final VoidCallback onSend;
  final VoidCallback onMic;
  final VoidCallback onCamera;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onMic,
    required this.onCamera,
    this.hint = 'اكتب العطل أو صوّره...',
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xE6FFFFFF), // white @ 90%
        border: Border(top: BorderSide(color: Color(0xE6E2E8F0))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 15, 14, 14),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.slate100,
              borderRadius: BorderRadius.circular(9999),
              border: Border.all(color: const Color(0xE6E2E8F0)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  _IconAction(
                    icon: Icons.photo_camera_outlined,
                    label: 'إرسال صورة',
                    onTap: onCamera,
                  ),
                  _IconAction(
                    icon: Icons.mic_none,
                    label: 'تسجيل صوت',
                    onTap: onMic,
                  ),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => onSend(),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.ink,
                      ),
                      decoration: InputDecoration(
                        hintText: hint,
                        hintStyle: const TextStyle(fontSize: 12, color: AppColors.slate400),
                        border: InputBorder.none,
                        isCollapsed: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'إرسال',
                    child: Material(
                      color: AppColors.ink,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onSend,
                        child: const SizedBox(
                          width: 36,
                          height: 36,
                          child: Icon(
                            Icons.send_outlined,
                            size: 17,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _IconAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: label,
    visualDensity: VisualDensity.compact,
    padding: const EdgeInsets.all(6),
    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
    icon: Icon(icon, size: 20, color: AppColors.slate500),
  );
}
