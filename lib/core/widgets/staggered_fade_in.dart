import 'package:flutter/material.dart';

import '../../app/theme/spacing_tokens.dart';

/// Fades + slides a child up into place, delayed by [index] * a fixed
/// stagger step. Wrap each item of a list/column with this (passing its
/// index) to get the "cards cascade in" entrance used across hero
/// screens (Dashboard, More) without hand-rolling an AnimationController
/// per screen.
class HBStaggerFadeIn extends StatefulWidget {
  const HBStaggerFadeIn({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  static const Duration _step = Duration(milliseconds: 60);

  @override
  State<HBStaggerFadeIn> createState() => _HBStaggerFadeInState();
}

class _HBStaggerFadeInState extends State<HBStaggerFadeIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: HBMotion.normal);
    Future.delayed(HBStaggerFadeIn._step * widget.index, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) => Opacity(
        opacity: curved.value,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - curved.value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}
