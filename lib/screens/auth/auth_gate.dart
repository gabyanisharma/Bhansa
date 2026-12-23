import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';
import '../../core/app_settings.dart';
import '../../services/auth_service.dart';
import '../main_shell.dart';
import '../onboarding/onboarding_flow.dart';
import 'login_screen.dart';

/// Decides what to show:
///  - not logged in            -> Login
///  - logged in, not onboarded -> Onboarding (once)
///  - logged in, onboarded     -> MainShell (Home + bottom nav)
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().userChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _Loading();
        }
        if (snapshot.hasData) {
          // The key makes a different user re-run the onboarding check.
          return _SignedInGate(key: ValueKey(snapshot.data!.uid));
        }
        return const LoginScreen();
      },
    );
  }
}

enum _Status { loading, onboarding, home, error }

class _SignedInGate extends StatefulWidget {
  const _SignedInGate({super.key});

  @override
  State<_SignedInGate> createState() => _SignedInGateState();
}

class _SignedInGateState extends State<_SignedInGate> {
  _Status _status = _Status.loading;

  @override
  void initState() {
    super.initState();
    _check();
  }

  /// Checked once per login. Also loads the saved answers for the whole app
  /// (AppSettings.profile) so allergy flags work everywhere.
  Future<void> _check() async {
    setState(() => _status = _Status.loading);
    try {
      final p = await AppSettings.reloadProfile()
          .timeout(const Duration(seconds: 10));
      if (!mounted) return;
      setState(
              () => _status = p.onboardingSeen ? _Status.home : _Status.onboarding);
    } catch (_) {
      if (!mounted) return;
      setState(() => _status = _Status.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_status) {
      case _Status.loading:
        return const _Loading();
      case _Status.onboarding:
        return OnboardingFlow(
          onFinished: () async {
            // Pick up the answers just saved, so flags work straight away.
            try {
              await AppSettings.reloadProfile()
                  .timeout(const Duration(seconds: 5));
            } catch (_) {}
            if (mounted) setState(() => _status = _Status.home);
          },
        );
      case _Status.home:
        return const MainShell();
      case _Status.error:
        return _buildError();
    }
  }

  Widget _buildError() {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded,
                    size: 48, color: AppColors.forest),
                const SizedBox(height: 16),
                Text(
                  // TODO wording: team to confirm
                  'Could not load your profile.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.forest,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _check,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text('Try again', // TODO wording
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600)),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _status = _Status.home),
                  child: Text(
                    'Continue to app', // TODO wording
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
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

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: CircularProgressIndicator(color: AppColors.orange),
      ),
    );
  }
}