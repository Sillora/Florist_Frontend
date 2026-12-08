// lib/app.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/palettes.dart';
import 'providers/auth_provider.dart';
import 'providers/settings_provider.dart';
import 'ui/auth/login_page.dart';
import 'ui/auth/register_page.dart';
import 'ui/owner/owner_shell.dart';
import 'ui/courier/courier_shell.dart';
import 'ui/client/client_shell.dart';

class FloristApp extends StatefulWidget {
  const FloristApp({super.key});
  @override
  State<FloristApp> createState() => _FloristAppState();
}

class _FloristAppState extends State<FloristApp> {
  @override
  void initState() {
    super.initState();
    context.read<AuthProvider>().bootstrap();
    context.read<SettingsProvider>().load();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();
    final auth = context.watch<AuthProvider>();

    Widget home;
    if (!auth.initialized) {
      home = const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else if (!auth.isLoggedIn) {
      home = const LoginPage();
    } else {
      // ✅ ROUTING BERDASARKAN ROLE (Case-insensitive)
      final role = auth.role.toUpperCase();
      debugPrint('Current User Role: $role'); // <-- Debug log

      if (role == 'OWNER') {
        home = const OwnerShell(); // UI Cream/BloomManage
      } else if (role == 'KURIR') {
        home = const CourierShell(); // UI Violet Kurir (Shift, Operan, dll)
      } else {
        home = const ClientShell(); // UI Violet Client (Katalog, Keranjang, dll)
      }
    }

    return MaterialApp(
      title: 'Florist Suite',
      debugShowCheckedModeBanner: false,
      themeMode: s.themeMode,
      theme: AppTheme.build(Violet.light, Brightness.light),
      darkTheme: AppTheme.build(Violet.dark, Brightness.dark),
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
      },
      home: home,
    );
  }
}