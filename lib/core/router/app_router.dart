import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/agent/presentation/screens/agent_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../shared/widgets/app_error_view.dart';
import 'route_names.dart';

/// Root application router provided via Riverpod.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RoutePaths.home,
    routes: [
      GoRoute(
        path: RoutePaths.onboarding,
        name: RouteNames.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RoutePaths.register,
        name: RouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.verify,
        name: RouteNames.verify,
        builder: (context, state) {
          final email = state.uri.queryParameters['email'] ?? '';
          final flowParam = state.uri.queryParameters['flow'];
          final flow = flowParam == OtpVerificationFlow.login.name
              ? OtpVerificationFlow.login
              : OtpVerificationFlow.register;
          return OtpVerificationScreen(email: email, flow: flow);
        },
      ),
      GoRoute(
        path: RoutePaths.home,
        name: RouteNames.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.agent,
        name: RouteNames.agent,
        builder: (context, state) => const AgentScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: AppErrorView(
        message: 'Page not found: ${state.uri.path}',
        onRetry: () => context.go(RoutePaths.home),
        retryLabel: 'Go Home',
      ),
    ),
  );
});
