import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'domain/models/tramite_model.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/saved_tramites_screen.dart';
import 'presentation/screens/tramite_detail_screen.dart';
import 'presentation/screens/settings_screen.dart';
import 'presentation/widgets/scaffold_with_navbar.dart';

import 'package:hive_flutter/hive_flutter.dart';
import 'presentation/screens/admin/admin_login_screen.dart';
import 'presentation/screens/admin/admin_dashboard_screen.dart';
import 'presentation/screens/admin/instituciones_screen.dart';
import 'presentation/screens/admin/tramite_form_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize Hive for local favorites
  await Hive.initFlutter();
  await Hive.openBox('favorites');
  
  runApp(const ProviderScope(child: EcuTramitesApp()));
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return ScaffoldWithNavBar(child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/saved',
          builder: (context, state) => const SavedTramitesScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/tramite/:id',
      builder: (context, state) {
        final tramite = state.extra as Tramite;
        return TramiteDetailScreen(tramite: tramite);
      },
    ),
    
    // Admin routes
    GoRoute(
      path: '/admin/login',
      builder: (context, state) => const AdminLoginScreen(),
    ),
    GoRoute(
      path: '/admin/dashboard',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/admin/instituciones',
      builder: (context, state) => const InstitucionesScreen(),
    ),
    GoRoute(
      path: '/admin/tramite/new',
      builder: (context, state) => const TramiteFormScreen(),
    ),
    GoRoute(
      path: '/admin/tramite/edit',
      builder: (context, state) {
        final tramite = state.extra as Tramite;
        return TramiteFormScreen(tramite: tramite);
      },
    ),
  ],
);

class EcuTramitesApp extends StatelessWidget {
  const EcuTramitesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'EcuTrámites',
      theme: AppTheme.lightTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
