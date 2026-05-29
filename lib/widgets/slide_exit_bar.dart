import 'package:flutter/material.dart';

class SlideExitBar extends StatelessWidget {
  final double progress;
  final double width;
  final void Function(DragUpdateDetails) onUpdate;
  final void Function(DragEndDetails) onEnd;

  const SlideExitBar({
    super.key,
    required this.progress,
    required this.width,
    required this.onUpdate,
    required this.onEnd,
  });

  @override
  Widget build(BuildContext context) {
    const thumbW = 44.0;
    final thumbOffset = (width - thumbW) * progress;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: onUpdate,
      onHorizontalDragEnd: onEnd,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF0D1F3C).withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFFC9A84C).withValues(alpha: 0.4),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              '밀어서 종료',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 13,
                letterSpacing: 1.5,
              ),
            ),
          ),
          Container(
            height: 44,
            width: thumbOffset + thumbW,
            decoration: BoxDecoration(
              color: const Color(0xFFC9A84C)
                  .withValues(alpha: 0.25 + progress * 0.3),
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          Positioned(
            left: thumbOffset,
            child: Container(
              width: thumbW,
              height: thumbW,
              decoration: const BoxDecoration(
                color: Color(0xFFC9A84C),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_right,
                color: Colors.black,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
