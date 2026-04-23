import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_mode.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/language_menu_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.isLoading,
    required this.baseUrl,
    required this.onChangeBaseUrl,
    this.errorMessage,
    required this.onLogin,
    required this.localeMode,
    required this.onLocaleModeChanged,
  });

  final bool isLoading;
  final String baseUrl;
  final VoidCallback onChangeBaseUrl;
  final String? errorMessage;
  final Future<void> Function({
    required String username,
    required String password,
  })
  onLogin;
  final AppLocaleMode localeMode;
  final Future<void> Function(AppLocaleMode mode) onLocaleModeChanged;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  Future<void> _submit() async {
    final l10n = context.l10n;
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.loginValidation)));
      return;
    }

    await widget.onLogin(username: username, password: password);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    theme.colorScheme.primary.withValues(alpha: 0.18),
                    const Color(0xFFF8FBF9),
                    theme.colorScheme.secondary.withValues(alpha: 0.16),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -80,
            left: -70,
            child: _BackdropCircle(
              size: 220,
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
            ),
          ),
          Positioned(
            bottom: -90,
            right: -60,
            child: _BackdropCircle(
              size: 250,
              color: theme.colorScheme.secondary.withValues(alpha: 0.12),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 24,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: theme.colorScheme.primary,
                              child: const Icon(
                                Icons.business,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'NUZUM',
                                    style: theme.textTheme.headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  Text(
                                    l10n.loginHeader,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            LanguageMenuButton(
                              localeMode: widget.localeMode,
                              onSelected: widget.onLocaleModeChanged,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          l10n.currentServer,
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F6F4),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            widget.baseUrl,
                            textDirection: TextDirection.ltr,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton.icon(
                            onPressed: widget.isLoading
                                ? null
                                : widget.onChangeBaseUrl,
                            icon: const Icon(Icons.settings_ethernet),
                            label: Text(l10n.changeServerUrl),
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _usernameController,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.employeeNumber,
                            prefixIcon: const Icon(Icons.badge_outlined),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          onSubmitted: (_) => _submit(),
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.nationalId,
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: widget.isLoading ? null : _submit,
                            icon: widget.isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.login),
                            label: Text(
                              widget.isLoading
                                  ? l10n.authenticating
                                  : l10n.login,
                            ),
                          ),
                        ),
                        if (widget.errorMessage != null &&
                            widget.errorMessage!.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 12),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              widget.errorMessage!,
                              style: TextStyle(
                                color: theme.colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackdropCircle extends StatelessWidget {
  const _BackdropCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
