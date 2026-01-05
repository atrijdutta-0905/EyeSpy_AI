import 'package:go_router/go_router.dart';
import 'package:eyespy_ai/pages/home_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        pageBuilder: (context, state) => NoTransitionPage(
          child: const HomePage(),
        ),
      ),
    ],
  );
}

class AppRoutes {
  static const String home = '/';
}