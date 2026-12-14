import 'package:flutter/material.dart';

import '../../app/theme/spacing_tokens.dart';

/// A looping shimmer sweep, used to build skeleton loaders that feel
/// alive instead of a static grey box or a bare spinner.
class HBShimmer extends StatefulWidget {
  const HBShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<HBShimmer> createState() => _HBShimmerState();
}

class _HBShimmerState extends State<HBShimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    final highlight = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            final dx = bounds.width * 2 * _controller.value - bounds.width;
            return LinearGradient(
              colors: [base, highlight, base],
              stops: const [0.35, 0.5, 0.65],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              transform: _SlideGradient(dx),
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}

class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.dx);
  final double dx;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(dx, 0, 0);
  }
}

/// A single skeleton block (rounded rectangle) at a given color — the
/// building block for list-item and card skeletons.
class HBSkeletonBox extends StatelessWidget {
  const HBSkeletonBox({super.key, this.width, this.height = 14, this.radius = HBRadius.sm});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// A skeleton that mimics a list of [HBSectionCard]-shaped rows —
/// used by [HBAsyncValueView] as the default loading placeholder.
class HBListSkeleton extends StatelessWidget {
  const HBListSkeleton({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    return HBShimmer(
      child: Padding(
        padding: const EdgeInsets.all(HBSpacing.lg),
        child: Column(
          children: List.generate(
            count,
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: HBSpacing.md),
              child: Container(
                height: 84,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(HBRadius.lg),
                  border: Border.all(color: Theme.of(context).colorScheme.outline),
                ),
                padding: const EdgeInsets.all(HBSpacing.lg),
                child: Row(
                  children: [
                    const HBSkeletonBox(width: 40, height: 40, radius: HBRadius.sm),
                    const SizedBox(width: HBSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          HBSkeletonBox(width: 140 + (i % 2) * 40),
                          const SizedBox(height: HBSpacing.sm),
                          const HBSkeletonBox(width: 90, height: 10),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
