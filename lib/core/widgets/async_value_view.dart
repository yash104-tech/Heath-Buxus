import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/spacing_tokens.dart';
import 'empty_state.dart';
import 'shimmer.dart';

/// Renders an [AsyncValue] with the app's standard loading/error/data
/// states, so every module handles these three states the same way
/// instead of each screen rolling its own `.when(...)`. The loading
/// state is a shimmering skeleton rather than a bare spinner, and the
/// transition between states cross-fades instead of popping instantly.
class HBAsyncValueView<T> extends StatelessWidget {
  const HBAsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
    this.skeletonItemCount = 3,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;
  final int skeletonItemCount;

  @override
  Widget build(BuildContext context) {
    final child = value.when(
      data: data,
      loading: () => HBListSkeleton(key: const ValueKey('loading'), count: skeletonItemCount),
      error: (error, stackTrace) => Center(
        key: const ValueKey('error'),
        child: Padding(
          padding: const EdgeInsets.all(HBSpacing.xl),
          child: HBEmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'Something went wrong',
            message: '$error',
            actionLabel: onRetry != null ? 'Retry' : null,
            onAction: onRetry,
          ),
        ),
      ),
    );

    final stateKey = value.isLoading
        ? 'loading'
        : value.hasError
            ? 'error'
            : 'data';

    return AnimatedSwitcher(
      duration: HBMotion.fast,
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: KeyedSubtree(key: ValueKey(stateKey), child: child),
    );
  }
}
