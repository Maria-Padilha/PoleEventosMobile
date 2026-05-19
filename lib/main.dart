import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/controllers/auth_controller.dart';
import 'features/events/controllers/events_controller.dart';
import 'features/events/controllers/locations_controller.dart';
import 'features/billing/controllers/billing_controller.dart';
import 'features/dashboard/controllers/dashboard_controller.dart';
import 'features/stock/controllers/stock_controller.dart';
import 'features/recap/controllers/recap_controller.dart';
import 'features/settings/controllers/settings_controller.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>(
          create: (_) => AuthController()..init(),
        ),
        ChangeNotifierProvider<ThemeController>(
          create: (_) => ThemeController()..init(),
        ),
        ChangeNotifierProvider<DashboardController>(
          create: (_) => DashboardController(),
        ),
        ChangeNotifierProvider<EventsController>(
          create: (_) => EventsController(),
        ),
        ChangeNotifierProvider<LocationsController>(
          create: (_) => LocationsController(),
        ),
        ChangeNotifierProvider<BillingController>(
          create: (_) => BillingController(),
        ),
        ChangeNotifierProvider<StockController>(
          create: (_) => StockController(),
        ),
        ChangeNotifierProvider<RecapController>(
          create: (_) => RecapController(),
        ),
        ChangeNotifierProvider<SettingsController>(
          create: (_) => SettingsController(),
        ),
      ],
      child: const PoleEventosApp(),
    ),
  );
}

class PoleEventosApp extends StatelessWidget {
  const PoleEventosApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = context.watch<ThemeController>();

    return MaterialApp.router(
      title: 'Pole Eventos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeController.themeMode,
      routerConfig: AppRouter.router,
    );
  }
}