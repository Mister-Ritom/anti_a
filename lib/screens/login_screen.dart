import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;

  Future<void> _handleLogin(Future<void> Function() loginMethod) async {
    setState(() => _isLoading = true);
    try {
      await loginMethod();
      // Navigation is handled by AuthWrapper stream in main.dart
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login Failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              // Logo / Title
              Column(
                children: [
                  Icon(
                    Icons.diamond_outlined,
                    size: 80,
                    color: theme.colorScheme.secondary,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Anti-A',
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(color: theme.colorScheme.primary, blurRadius: 20),
                      ]
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Turn Impulse into Wealth',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.grey,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              const Spacer(),

              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Google Sign In
                    _LoginButton(
                      text: 'Sign in with Google',
                      icon: Icons.g_mobiledata, // Using a generic icon for now
                      color: Colors.white,
                      textColor: Colors.black,
                      onPressed: () => _handleLogin(authService.signInWithGoogle),
                    ),
                    const SizedBox(height: 15),
                    
                    // Email Sign In (Placeholder for now, could open dialog)
                    _LoginButton(
                      text: 'Sign in with Email',
                      icon: Icons.email_outlined,
                      color: Colors.transparent,
                      textColor: Colors.white,
                      borderColor: Colors.white54,
                      onPressed: () {
                         // Simple MVP Email login
                         // For MVP we can just show a snackbar or implement dialog
                         // Using Anon for quick access if email not fully built UI wise
                         ScaffoldMessenger.of(context).showSnackBar(
                           const SnackBar(content: Text('Email Login UI would open here. Using Guest for now.')),
                         );
                         _handleLogin(authService.signInAnonymously);
                      },
                    ),
                    const SizedBox(height: 15),

                    // Guest
                    TextButton(
                      onPressed: () => _handleLogin(authService.signInAnonymously),
                      child: const Text('Continue as Guest', style: TextStyle(color: Colors.grey)),
                    ),
                  ],
                ),
              
              const SizedBox(height: 30),
              
              // Legal Text
              const Text(
                'By signing in, you agree to our Terms of Service and Privacy Policy.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white24,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  final Color textColor;
  final Color? borderColor;
  final VoidCallback onPressed;

  const _LoginButton({
    required this.text,
    required this.icon,
    required this.color,
    required this.textColor,
    this.borderColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: borderColor != null ? BorderSide(color: borderColor!) : BorderSide.none,
          ),
          elevation: 0,
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24),
            const SizedBox(width: 10),
            Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
