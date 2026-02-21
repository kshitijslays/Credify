import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/auth/auth_wrapper.dart';
import 'routes/app_routes.dart';

class CredifyApp extends StatelessWidget {
  const CredifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Credify",
      theme: AppTheme.darkTheme,
      initialRoute: AppRoutes.auth,
      routes: AppRoutes.routes,
    );
  }
}