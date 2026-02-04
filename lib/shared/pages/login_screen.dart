import 'package:flutter/material.dart';
import 'package:kobac/school_admin/pages/school_admin_screen.dart';
import 'package:kobac/student/pages/student_dashboard.dart';
import 'package:kobac/teacher/pages/teacher_dashboard.dart';
import 'package:kobac/shared/services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _loginError;
  bool _isLoading = false;

  late AnimationController _topCircleController;
  late Animation<Offset> _topCircleOffset;
  late AnimationController _bottomCircleController;
  late Animation<Offset> _bottomCircleOffset;

  @override
  void initState() {
    super.initState();
    _topCircleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _topCircleOffset = Tween<Offset>(
      begin: const Offset(0.8, -1.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _topCircleController,
        curve: Curves.easeOutCubic,
      ),
    );

    _bottomCircleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _bottomCircleOffset = Tween<Offset>(
      begin: const Offset(-1.05, 1.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _bottomCircleController,
        curve: Curves.easeOutCubic,
      ),
    );

    _topCircleController.forward();
    _bottomCircleController.forward();
  }

  @override
  void dispose() {
    _topCircleController.dispose();
    _bottomCircleController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login(BuildContext context) async {
    setState(() {
      _loginError = null;
      _isLoading = true;
    });

    final identifier = _emailController.text.trim();
    final password = _passwordController.text;

    AuthResult result;
    try {
      result = await AuthService().login(
        identifier: identifier,
        password: password, 
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _loginError = 'An unexpected error occurred. Please try again.';
      });
      return;
    }

    setState(() {
      _isLoading = false;
    });

    if (result.success) {
      Widget targetScreen;
      switch (result.role) {
        case UserRole.schoolAdmin:
          targetScreen = const SchoolAdminScreen();
          break;
        case UserRole.teacher:
          targetScreen = TeacherDashboardScreen();
          break;
        case UserRole.student:
          targetScreen = StudentDashboardScreen();
          break;
        default:
          setState(() {
            _loginError = "Unknown user role.";
          });
          return;
      }
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => targetScreen));
    } else {
      setState(() {
        _loginError = result.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = theme.textTheme;

    final offWhite = cs.background;
    final accent = cs.secondary;
    final primary = cs.primary;

    final double cardWidth = MediaQuery.of(context).size.width * 0.88;
    final double circleDiameter = MediaQuery.of(context).size.width * 0.55;
    final double circleBorderWidth = 22;

    return Scaffold(
      backgroundColor: offWhite,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: -circleDiameter * 0.45,
              right: -circleDiameter * 0.4,
              child: SlideTransition(
                position: _topCircleOffset,
                child: Container(
                  width: circleDiameter,
                  height: circleDiameter,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: primary.withOpacity(0.2), width: circleBorderWidth),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -circleDiameter * 0.45,
              left: -circleDiameter * 0.4,
              child: SlideTransition(
                position: _bottomCircleOffset,
                child: Container(
                  width: circleDiameter,
                  height: circleDiameter,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: primary.withOpacity(0.2), width: circleBorderWidth),
                  ),
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Container(
                  width: cardWidth,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: theme.shadowColor.withOpacity(0.10),
                        offset: const Offset(0, 10),
                        blurRadius: 28,
                      ),
                    ],
                    border: Border.all(color: cs.outline.withOpacity(0.15)),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Login",
                          style: t.headlineMedium?.copyWith(
                            color: cs.onSurface,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 28),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            hintText: 'Email / ID',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          autofillHints: const [
                            AutofillHints.username,
                            AutofillHints.email,
                          ],
                          validator: (value) => value == null || value.isEmpty
                              ? "Please enter your email/ID"
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            hintText: 'Password',
                            prefixIcon: Icon(Icons.lock_outline_rounded),
                          ),
                          autofillHints: const [AutofillHints.password],
                          validator: (value) => value == null || value.isEmpty
                              ? "Please enter your password"
                              : null,
                        ),
                        if (_loginError != null) ...[
                          const SizedBox(height: 16),
                          Text(
                            _loginError!,
                            style: t.bodyMedium?.copyWith(color: cs.error),
                          ),
                        ],
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: FilledButton(
                            onPressed: _isLoading
                                ? null
                                : () {
                                    if (_formKey.currentState?.validate() ?? false) {
                                      _login(context);
                                    }
                                  },
                            child: _isLoading
                                ? const SizedBox(
                                    width: 28,
                                    height: 28,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : const Text(
                                    'Login',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.1,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
