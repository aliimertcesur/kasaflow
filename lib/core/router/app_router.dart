import 'package:go_router/go_router.dart';
import 'package:kasaflow/features/transactions/presentation/screens/transactions_dashboard_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const TransactionsDashboardScreen(),
    ),
  ],
);
