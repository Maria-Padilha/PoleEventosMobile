import 'package:go_router/go_router.dart';

import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/reset_password_page.dart';
import '../../features/home/pages/home_page.dart';
import '../../features/recap/pages/recap_page.dart';
import '../../features/settings/pages/settings_page.dart';
import '../layout/app_shell.dart';
import '../../features/dashboard/pages/dashboard_page.dart';

import '../../features/events/pages/events_home_page.dart';
import '../../features/events/pages/events_list_page.dart';
import '../../features/events/pages/event_locations_page.dart';

import '../../features/billing/pages/billing_page.dart';
import '../../features/stock/pages/stock_page.dart';

class AppRouter {
  AppRouter._();

  static final router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),

      GoRoute(
        path: '/resetar-senha',
        name: 'reset-password',
        builder: (context, state) => const ResetPasswordPage(),
      ),
      GoRoute(
        path: '/recap',
        name: 'recap',
        builder: (context, state) => const RecapPage(),
      ),

      ShellRoute(
        builder: (context, state, child) {
          return AppShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/configuracoes',
            name: 'settings',
            builder: (context, state) => const SettingsPage(),
          ),
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: '/eventos',
            name: 'events-home',
            builder: (context, state) => const EventsHomePage(),
          ),
          GoRoute(
            path: '/eventos/lista',
            name: 'events-list',
            builder: (context, state) => const EventsListPage(),
          ),
          GoRoute(
            path: '/eventos/localizacoes',
            name: 'events-locations',
            builder: (context, state) => const EventLocationsPage(),
          ),
          GoRoute(
            path: '/faturamento',
            name: 'billing',
            builder: (context, state) => const BillingPage(),
          ),
          GoRoute(
            path: '/estoque',
            name: 'stock',
            builder: (context, state) => const StockPage(),
          ),
        ],
      ),
    ],
  );
}