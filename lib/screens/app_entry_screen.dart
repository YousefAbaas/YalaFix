import 'package:flutter/material.dart';

import '../services/auth_api.dart';
import '../theme.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';
import 'welcome_screen.dart';

typedef SessionRestore = Future<AuthSession?> Function();

/// Chooses the correct first screen from the locally saved authentication
/// state. Session restoration is local; it does not depend on network access.
class AppEntryScreen extends StatefulWidget {
  final SessionRestore? restoreSession;

  const AppEntryScreen({super.key, this.restoreSession});

  @override
  State<AppEntryScreen> createState() => _AppEntryScreenState();
}

class _AppEntryScreenState extends State<AppEntryScreen> {
  AuthSession? _session;
  bool _isLoading = true;
  bool _hasError = false;
  bool _loggedOut = false;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    try {
      final restore = widget.restoreSession ?? AuthApi.instance.restoreSession;
      final session = await restore();
      if (!mounted) return;

      setState(() {
        _session = session;
        _isLoading = false;
        _hasError = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _retry() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    await _restore();
  }

  Future<void> _logout() async {
    try {
      await AuthApi.instance.logout();
      if (!mounted) return;
      setState(() {
        _session = null;
        _loggedOut = true;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر تسجيل الخروج. حاول مجدداً.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: SafeArea(
          child: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ),
      );
    }

    if (_hasError) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 44,
                    color: AppColors.orange,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'تعذّر تحميل بيانات الجلسة',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'أغلق التطبيق وافتحه مجدداً، أو حاول إعادة المحاولة.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.hint),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _retry,
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_session != null) {
      return HomeScreen(
        userName: 'بك',
        userEmail: _session!.user.email,
        onLogout: () {
          _logout();
        },
      );
    }

    return _loggedOut ? const WelcomeScreen() : const OnboardingScreen();
  }
}
