import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/application/auth_providers.dart';
import '../../features/authentication/presentation/screens/sign_in_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/personal_health/presentation/screens/my_health_screen.dart';
import '../../features/ai_assistant/presentation/screens/ai_assistant_screen.dart';
import '../../features/medical_records/presentation/screens/medical_records_screen.dart';
import '../../features/family_health/presentation/screens/family_health_screen.dart';
import '../../features/more/presentation/screens/more_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_flow_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../shared/services/profile_service.dart';
import 'app_shell.dart';

/// Named routes. Centralised so feature code never hardcodes path strings.
abstract final class HBRoute {
  static const splash = '/splash';
  static const signIn = '/sign-in';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const myHealth = '/my-health';
  static const aiAssistant = '/ai-assistant';
  static const records = '/records';
  static const family = '/family';
  static const more = '/more';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final onboardingComplete = ref.watch(onboardingCompleteProvider);

  return GoRouter(
    initialLocation: HBRoute.splash,
    redirect: (context, state) {
      final goingToSplash = state.matchedLocation == HBRoute.splash;

      // Session restore hasn't resolved yet — hold on the splash screen
      // instead of bouncing straight to sign-in and back.
      if (authState.isLoading) {
        return goingToSplash ? null : HBRoute.splash;
      }

      final signedIn = authState.valueOrNull?.isSignedIn ?? false;
      final goingToSignIn = state.matchedLocation == HBRoute.signIn;
      final goingToOnboarding = state.matchedLocation == HBRoute.onboarding;

      if (goingToSplash) {
        return signedIn
            ? (onboardingComplete ? HBRoute.home : HBRoute.onboarding)
            : HBRoute.signIn;
      }

      if (!signedIn && !goingToSignIn) return HBRoute.signIn;
      if (signedIn && goingToSignIn) {
        return onboardingComplete ? HBRoute.home : HBRoute.onboarding;
      }
      if (signedIn && !onboardingComplete && !goingToOnboarding) {
        return HBRoute.onboarding;
      }
      if (signedIn && onboardingComplete && goingToOnboarding) {
        return HBRoute.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: HBRoute.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: HBRoute.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: HBRoute.onboarding,
        builder: (context, state) => const OnboardingFlowScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: HBRoute.home,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: HBRoute.myHealth,
                builder: (context, state) => const MyHealthScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: HBRoute.aiAssistant,
                builder: (context, state) => const AiAssistantScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: HBRoute.records,
                builder: (context, state) => const MedicalRecordsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: HBRoute.family,
                builder: (context, state) => const FamilyHealthScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: HBRoute.more,
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
