import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kobac/shared/pages/splash_screen.dart';
import 'package:kobac/shared/pages/login_screen.dart';
import 'package:kobac/shared/theme/app_theme.dart';

import 'package:kobac/student/pages/student_dashboard.dart';
import 'package:kobac/teacher/pages/teacher_dashboard.dart';
import 'package:kobac/school_admin/pages/school_admin_screen.dart';

/// =========================
/// AUTH UTILITIES
/// =========================

Future<bool> isLoggedIn() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final expiry = prefs.getInt('tokenExpiry');

    if (token == null || expiry == null) return false;

    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    if (now < expiry) {
      return true;
    } else {
      try {
        await logout();
      } catch (_) {
        // Ignore logout errors
      }
      return false;
    }
  } catch (e) {
    // If SharedPreferences fails, assume not logged in
    return false;
  }
}

Future<void> logout() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('token');
  await prefs.remove('tokenExpiry');
  await prefs.remove('role');
  await prefs.remove('userId');
  await prefs.remove('schoolId');
}

/// =========================
/// ENTRY POINT
/// =========================

void main() {
  // Wrap in try-catch to ensure Flutter always renders something
  try {
    WidgetsFlutterBinding.ensureInitialized();
    runApp(const AppRoot());
  } catch (e, stackTrace) {
    // If initialization fails, show error widget
    runApp(_ErrorApp(error: e, stackTrace: stackTrace));
  }
}

/// Error app that always renders if main() fails
class _ErrorApp extends StatelessWidget {
  final Object? error;
  final StackTrace? stackTrace;

  const _ErrorApp({this.error, this.stackTrace});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kobac',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 80,
                  color: Color(0xFF023471),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Kobac',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF023471),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Initialization Error',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Please refresh the page.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// =========================
/// ROOT APP
/// =========================

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      return MaterialApp(
        title: 'kobac',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const AppStartRouter(),
        // Ensure we always have a builder to catch errors
        builder: (context, child) {
          // If child is null, show a fallback
          if (child == null) {
            return const _FallbackWidget();
          }
          try {
            return child;
          } catch (e) {
            // If child widget fails to build, show fallback
            return const _FallbackWidget();
          }
        },
      );
    } catch (e) {
      // If MaterialApp creation fails, return simple app
      return MaterialApp(
        title: 'Kobac',
        debugShowCheckedModeBanner: false,
        home: const _FallbackWidget(),
      );
    }
  }
}

/// Fallback widget that always renders something visible
class _FallbackWidget extends StatelessWidget {
  const _FallbackWidget();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.school,
              size: 80,
              color: Color(0xFF023471),
            ),
            const SizedBox(height: 20),
            const Text(
              'Kobac',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF023471),
              ),
            ),
            const SizedBox(height: 10),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5AB04B)),
            ),
          ],
        ),
      ),
    );
  }
}

/// =========================
/// SPLASH → LOGIN / HOME ROUTER
/// =========================

class AppStartRouter extends StatefulWidget {
  const AppStartRouter({super.key});

  @override
  State<AppStartRouter> createState() => _AppStartRouterState();
}

class _AppStartRouterState extends State<AppStartRouter> {
  bool _initialized = false;
  Widget? _startScreen;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      // Show splash for at least 1 second
      await Future.delayed(const Duration(seconds: 1));

      // Try to check login status with timeout
      bool loggedIn = false;
      try {
        loggedIn = await isLoggedIn().timeout(
          const Duration(seconds: 3),
          onTimeout: () => false,
        );
      } catch (e) {
        // If SharedPreferences fails, default to not logged in
        loggedIn = false;
      }

      if (mounted) {
        setState(() {
          _startScreen = loggedIn ? const RoleRouter() : const LoginPage();
          _initialized = true;
          _hasError = false;
        });
      }
    } catch (e) {
      // On any error, show login page
      if (mounted) {
        setState(() {
          _startScreen = const LoginPage();
          _initialized = true;
          _hasError = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Always return a visible widget
    try {
      if (!_initialized) {
        return const SplashScreen();
      }
      if (_startScreen == null) {
        return const SplashScreen();
      }
      // Wrap in try-catch in case widget fails to build
      try {
        return _startScreen!;
      } catch (e) {
        return const _FallbackWidget();
      }
    } catch (e) {
      // Ultimate fallback
      return const _FallbackWidget();
    }
  }
}

/// =========================
/// ROLE ROUTER
/// =========================

class RoleRouter extends StatefulWidget {
  const RoleRouter({super.key});

  @override
  State<RoleRouter> createState() => _RoleRouterState();
}

class _RoleRouterState extends State<RoleRouter> {
  late Future<String?> _roleFuture;

  @override
  void initState() {
    super.initState();
    _roleFuture = _getRole();
  }

  Future<String?> _getRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('role');
    } catch (e) {
      // If SharedPreferences fails, return null
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _roleFuture,
      builder: (context, snapshot) {
        // Show loading while waiting
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }
        
        // Handle errors gracefully
        if (snapshot.hasError) {
          return const LoginPage();
        }

        // Show splash while loading data
        if (!snapshot.hasData) {
          return const SplashScreen();
        }

        // Route based on role
        switch (snapshot.data) {
          case 'STUDENT':
          case 'PARENT':
            return StudentDashboardScreen();
          case 'TEACHER':
            return TeacherDashboardScreen();
          case 'SCHOOL_ADMIN':
            return const SchoolAdminScreen();
          default:
            return const LoginPage();
        }
      },
    );
  }
}
