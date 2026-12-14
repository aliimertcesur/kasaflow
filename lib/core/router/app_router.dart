import 'package:go_router/go_router.dart';
import 'package:kasaflow/core/router/home_shell_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeShellScreen()),
  ],
);
