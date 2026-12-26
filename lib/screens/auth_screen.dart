import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/common.dart';

/// Screen 02 - Log in / Register on one screen (FR-01).
/// There is no backend yet, so this only checks the fields and moves on.
/// Later: replace _submit() with the real login / sign-up call.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  String? _error;

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_isLogin && _name.text.trim().isEmpty) {
      setState(() => _error = 'Please enter your name');
      return;
    }
    if (!_email.text.contains('@')) {
      setState(() => _error = 'Please enter a valid email');
      return;
    }
    if (_password.text.length < 6) {
      setState(() => _error = 'Password must have at least 6 characters');
      return;
    }
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    // Clean layout from the new Figma frames: no logo, no circles,
    // everything centred on the screen.
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Text(
                          _isLogin ? 'Welcome' : 'Create account',
                          style: snText(28, weight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: Text(
                          _isLogin
                              ? 'Log in to connect to your basket'
                              : 'Register to start shopping',
                          style: snText(14, opacity: 0.7),
                        ),
                      ),
                      const SizedBox(height: 28),
                      _Tabs(
                        isLogin: _isLogin,
                        onChanged: (v) => setState(() {
                          _isLogin = v;
                          _error = null;
                        }),
                      ),
                      const SizedBox(height: 24),
                      if (!_isLogin) ...[
                        _Field(label: 'Full name', hint: 'Your name', controller: _name),
                        const SizedBox(height: 16),
                      ],
                      _Field(
                        label: 'Email',
                        hint: 'you@example.com',
                        controller: _email,
                        keyboard: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      _Field(
                        label: 'Password',
                        hint: '••••••••',
                        controller: _password,
                        obscure: true,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          style: snText(13, color: SnColors.pink, weight: FontWeight.w700),
                        ),
                      ],
                      const SizedBox(height: 32),
                      PrimaryButton(
                        label: _isLogin ? 'Log in' : 'Create account',
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The two-part "Log in | Register" switch.
class _Tabs extends StatelessWidget {
  final bool isLogin;
  final ValueChanged<bool> onChanged;

  const _Tabs({required this.isLogin, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget tab(String label, bool selected, VoidCallback onTap) {
      return Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? SnColors.green : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              label,
              style: snText(16, weight: FontWeight.w700, opacity: selected ? 1 : 0.6),
            ),
          ),
        ),
      );
    }

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: SnColors.greenLight,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          tab('Log in', isLogin, () => onChanged(true)),
          tab('Register', !isLogin, () => onChanged(false)),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboard;

  const _Field({
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.keyboard,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label, style: snText(14, weight: FontWeight.w700)),
        ),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboard,
          style: snText(15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: snText(15, opacity: 0.5),
            filled: true,
            fillColor: SnColors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: SnColors.greenLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: SnColors.green, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
