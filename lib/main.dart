import 'package:flutter/material.dart';
import 'package:sellar/routing/app_router.dart';

void main() {
  runApp(const MyApp());
}

/// Root widget of the PoplarPower application.
/// This sets up the app theme, routing, and initial screen.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Sellar',
      //theme: AppTheme.lightTheme,
      //darkTheme: AppTheme.darkTheme,
      //themeMode: ThemeMode.system,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo)
      ),
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
    );
  }
}