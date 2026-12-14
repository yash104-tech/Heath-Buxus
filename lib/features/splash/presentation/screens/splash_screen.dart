import 'package:flutter/material.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../app/theme/typography_tokens.dart';

/// Launch screen shown while the session is being restored. A deliberate
/// bit of brand moment rather than a bare spinner: a pulsing heartbeat
/// mark on the app's hero gradient, with the wordmark fading up under
/// it and a slim progress sweep at the foot of the screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(vsync: this, duration: HBMotion.slow)..forward();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _entrance.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logoScale = CurvedAnimation(parent: _entrance, curve: Curves.easeOutBack);
    final textFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.4, 1, curve: Curves.easeOut),
    );
    final pulseScale = Tween<double>(begin: 1, end: 1.12).animate(
      CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
    );

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: HBColors.splashGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 3),
              ScaleTransition(
                scale: logoScale,
                child: AnimatedBuilder(
                  animation: pulseScale,
                  builder: (context, child) => Transform.scale(
                    scale: pulseScale.value,
                    child: child,
                  ),
                  child: Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      size: 52,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: HBSpacing.xl),
              FadeTransition(
                opacity: textFade,
                child: Column(
                  children: [
                    Text(
                      'Health Buxus',
                      style: HBTypography.headlineLarge.copyWith(
                        color: Colors.white,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: HBSpacing.xs),
                    Text(
                      'Your health, all in one place',
                      style: HBTypography.bodyMedium.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 4),
              FadeTransition(
                opacity: textFade,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: HBSpacing.xxl),
                  child: SizedBox(
                    width: 120,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(HBRadius.pill),
                      child: LinearProgressIndicator(
                        minHeight: 3,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
