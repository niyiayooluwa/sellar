import 'package:go_router/go_router.dart';
import 'package:sellar/screens/home_screen.dart';
import 'package:sellar/screens/log_sale_screen.dart';
import 'package:sellar/screens/report_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),

    GoRoute(
      path: '/log-sale',
      builder: (context, state) => const LogSaleScreen(),
    ),

    GoRoute(path: '/report', builder: (context, state) => const ReportScreen()),
  ],
);
