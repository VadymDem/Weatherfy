import 'package:flutter/material.dart';

class OverlayTransition extends StatefulWidget {
  final Widget child;

  const OverlayTransition({super.key, required this.child});

  @override
  State<OverlayTransition> createState() => _OverlayTransitionState();
}

class _OverlayTransitionState extends State<OverlayTransition>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _controller.forward(from: 0.0);
  }

  @override
  void didUpdateWidget(covariant OverlayTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    // При смене виджета — перезапускаем анимацию
    if (oldWidget.child != widget.child) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: IgnorePointer(
        child: widget.child,
      ),
    );
  }
}