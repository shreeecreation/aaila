import 'package:aaila/features/auth/view/login_screen.dart';
import 'package:aaila/features/home/view/home_dashboard_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => HomeDashboardScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),

    ],
  );
});
