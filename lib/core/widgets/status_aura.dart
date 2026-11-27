import 'package:flutter/material.dart';

import '../utils/motion_policy.dart';

/// Aura lembut di sekeliling avatar/ikon status.
///
/// Saat [enabled] true dan sistem tidak meminta kurangi animasi, aura berdenyut
/// pelan untuk menandakan perangkat hidup/fokus. Saat reduced motion, aura
/// tetap ada sebagai bayangan statis supaya status tidak hilang — hanya
/// pulsanya yang berhenti. Aura tidak mengubah ukuran layout karena hanya
/// berupa `boxShadow`.
class StatusAura extends StatefulWidget {
  const StatusAura({
    required this.child,
    required this.color,
    super.key,
    this.enabled = true,
  });

  final Widget child;
  final Color color;
  final bool enabled;

  @override
  State<StatusAura> createState() => _StatusAuraState();
}

class _StatusAuraState extends State<StatusAura>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool? _reduceMotion;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
      value: 0.35,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MotionPolicy.reduceAnimations(context);
    _syncAnimation();
  }

  @override
  void didUpdateWidget(StatusAura oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final shouldAnimate = widget.enabled && _reduceMotion != true;
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animate = widget.enabled && _reduceMotion != true;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final pulse = animate ? _controller.value : 0.35;
        return DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(
                  alpha: widget.enabled ? 0.10 + 0.16 * pulse : 0.06,
                ),
                blurRadius: widget.enabled ? 14 + 10 * pulse : 12,
                spreadRadius: widget.enabled ? 1 + 2 * pulse : 0,
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
