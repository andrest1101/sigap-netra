import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../utils/motion_policy.dart';

/// Menyimpan seluruh navigator tab, dengan fade-through hanya pada dua cabang
/// yang sedang berganti. Cabang lain tetap offstage dan tidak menerima input.
class FadeThroughBranchContainer extends StatefulWidget {
  const FadeThroughBranchContainer({
    required this.currentIndex,
    required this.children,
    super.key,
  }) : assert(children.length > 0),
       assert(currentIndex >= 0 && currentIndex < children.length);

  final int currentIndex;
  final List<Widget> children;

  @override
  State<FadeThroughBranchContainer> createState() =>
      _FadeThroughBranchContainerState();
}

class _FadeThroughBranchContainerState extends State<FadeThroughBranchContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _incomingCurve;
  late final CurvedAnimation _outgoingCurve;
  late final Animation<double> _incomingOpacity;
  late final Animation<double> _outgoingOpacity;
  late final Animation<double> _incomingScale;
  int? _outgoingIndex;

  /// Arah perpindahan tab: +1 ke kanan, -1 ke kiri.
  double _direction = 1;
  bool? _reduceMotion;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: DesignTokens.animationMedium,
      value: 1,
    )..addStatusListener(_handleStatus);
    _incomingCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 1, curve: DesignTokens.motionCurveEmphasized),
    );
    _outgoingCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.35, curve: Curves.easeInCubic),
    );
    _incomingOpacity = _incomingCurve;
    _outgoingOpacity = ReverseAnimation(_outgoingCurve);
    // Skala masuk tipis (2%) agar perpindahan tab terasa "menguat", bukan
    // sekadar cross-fade. Tidak mengubah ukuran layout akhir.
    _incomingScale = Tween<double>(begin: 0.98, end: 1).animate(_incomingCurve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MotionPolicy.reduceAnimations(context);
    if (reduceMotion == _reduceMotion) return;
    _reduceMotion = reduceMotion;
    _controller.duration = MotionPolicy.duration(
      context,
      DesignTokens.animationMedium,
    );
    if (reduceMotion) {
      _controller.stop();
      _controller.value = 1;
      _outgoingIndex = null;
    } else {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant FadeThroughBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex == widget.currentIndex) return;
    if (_reduceMotion == true) {
      _outgoingIndex = null;
      _controller.value = 1;
      return;
    }
    _controller.stop();
    _outgoingIndex = oldWidget.currentIndex;
    _direction = widget.currentIndex > oldWidget.currentIndex ? 1 : -1;
    _controller
      ..duration = MotionPolicy.duration(context, DesignTokens.animationMedium)
      ..forward(from: 0);
    setState(() {});
  }

  void _handleStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || _outgoingIndex == null) return;
    setState(() => _outgoingIndex = null);
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleStatus)
      ..dispose();
    _incomingCurve.dispose();
    _outgoingCurve.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.currentIndex;
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var index = 0; index < widget.children.length; index++)
          _buildBranch(index, active),
      ],
    );
  }

  Widget _buildBranch(int index, int activeIndex) {
    final isActive = index == activeIndex;
    final isOutgoing = _reduceMotion != true && index == _outgoingIndex;
    final isVisible = isActive || isOutgoing;
    final opacity = isOutgoing
        ? _outgoingOpacity
        : isActive && _outgoingIndex != null && _reduceMotion != true
        ? _incomingOpacity
        : const AlwaysStoppedAnimation<double>(1);
    final scale = isActive && _outgoingIndex != null && _reduceMotion != true
        ? _incomingScale
        : const AlwaysStoppedAnimation<double>(1);
    // Tab adalah tujuan sejajar, jadi tetap fade-through (bukan shared-axis Y
    // penuh ala push). Arah horizontal tipis memberi urutan tab, sedangkan
    // dorongan naik 1% memberi sensasi "kartu menguat" tanpa menyamar sebagai
    // layar yang lebih dalam.
    final slide = isOutgoing
        ? Tween<Offset>(
            begin: Offset.zero,
            end: Offset(-0.01 * _direction, -0.005),
          ).animate(_outgoingCurve)
        : isActive && _outgoingIndex != null && _reduceMotion != true
        ? Tween<Offset>(
            begin: Offset(0.015 * _direction, 0.01),
            end: Offset.zero,
          ).animate(_incomingCurve)
        : const AlwaysStoppedAnimation<Offset>(Offset.zero);

    return Positioned.fill(
      child: IgnorePointer(
        ignoring: !isActive,
        child: SlideTransition(
          position: isVisible
              ? slide
              : const AlwaysStoppedAnimation<Offset>(Offset.zero),
          child: FadeTransition(
            opacity: isVisible
                ? opacity
                : const AlwaysStoppedAnimation<double>(0),
            child: ScaleTransition(
              scale: isVisible
                  ? scale
                  : const AlwaysStoppedAnimation<double>(1),
              child: Offstage(
                offstage: !isVisible,
                child: TickerMode(
                  enabled: isActive,
                  child: ExcludeSemantics(
                    excluding: !isActive,
                    child: widget.children[index],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
