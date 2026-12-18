import 'package:flutter/material.dart';

import '../data/auth_source.dart';
import '../data/session.dart';

/// Form alanları arasındaki boşluk.
const _fieldGap = 16.0;
const _sectionGap = 32.0;
const _pagePadding = 24.0;
const _heroIconSize = 72.0;
const _compactHeightThreshold = 520.0;
const _compactPagePadding = 16.0;
const _compactSectionGap = 16.0;
const _compactHeroIconSize = 48.0;

/// E-posta biçimi için basit kontrol: `ad@alan.uzanti`.
final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// E-posta ve şifreyle giriş ekranı (USR 07).
///
/// Başarılı girişte oturumu [onLoggedIn] ile verir; role göre hangi ekrana
/// gidileceğine çağıran karar verir.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.source,
    required this.onLoggedIn,
  });

  final AuthSource source;
  final ValueChanged<Session> onLoggedIn;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  /// İlk başarısız gönderimden sonra alanlar her değişiklikte yeniden
  /// denetlenir: düzeltilen alanın uyarısı hemen kalkar.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.always);
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final result = await widget.source.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) return;

    setState(() => _isLoading = false);
    switch (result) {
      case LoginSucceeded(:final session):
        widget.onLoggedIn(session);
      case LoginRejected():
        setState(() => _errorMessage = 'Geçersiz e-posta veya şifre');
      case LoginFailed():
        setState(() => _errorMessage = 'Sunucu hatası, tekrar deneyin');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Giriş')),
      body: SafeArea(
        child: _LoginForm(
          formKey: _formKey,
          autovalidateMode: _autovalidate,
          emailController: _emailController,
          passwordController: _passwordController,
          errorMessage: _errorMessage,
          isLoading: _isLoading,
          onLogin: _login,
        ),
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.formKey,
    required this.autovalidateMode,
    required this.emailController,
    required this.passwordController,
    required this.errorMessage,
    required this.isLoading,
    required this.onLogin,
  });

  final GlobalKey<FormState> formKey;
  final AutovalidateMode autovalidateMode;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String? errorMessage;
  final bool isLoading;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => _buildForm(
        context,
        compact: constraints.maxHeight < _compactHeightThreshold,
      ),
    );
  }

  Widget _buildForm(BuildContext context, {required bool compact}) {
    final colorScheme = Theme.of(context).colorScheme;
    final pagePadding = compact ? _compactPagePadding : _pagePadding;
    final sectionGap = compact ? _compactSectionGap : _sectionGap;
    final heroSize = compact ? _compactHeroIconSize : _heroIconSize;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Form(
          key: formKey,
          autovalidateMode: autovalidateMode,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              pagePadding,
              compact ? 16 : 24,
              pagePadding,
              compact ? 16 : 32,
            ),
            children: [
              _LoginHero(compact: compact, heroSize: heroSize),
              SizedBox(height: compact ? 12 : 20),
              Text(
                'Kampüs Bildirim',
                textAlign: TextAlign.center,
                style: compact
                    ? Theme.of(context).textTheme.titleLarge
                    : Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Kampüs sorunlarını hızlıca bildirin',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
              SizedBox(height: sectionGap),
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'E-posta',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: _validateEmail,
              ),
              SizedBox(height: compact ? 12 : _fieldGap),
              TextFormField(
                controller: passwordController,
                decoration: const InputDecoration(
                  labelText: 'Şifre',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                obscureText: true,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => onLogin(),
                validator: _validatePassword,
              ),
              SizedBox(height: sectionGap),
              _LoginError(message: errorMessage),
              _LoginSubmitButton(isLoading: isLoading, onPressed: onLogin),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginHero extends StatelessWidget {
  const _LoginHero({required this.compact, required this.heroSize});

  final bool compact;
  final double heroSize;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: heroSize,
      height: heroSize,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.campaign_outlined,
        size: compact ? 28 : 36,
        color: colorScheme.onPrimaryContainer,
      ),
    );
  }
}

class _LoginError extends StatelessWidget {
  const _LoginError({required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final errorMessage = message;
    if (errorMessage == null) return const SizedBox.shrink();
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: _fieldGap),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: colorScheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              errorMessage,
              style: TextStyle(color: colorScheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginSubmitButton extends StatelessWidget {
  const _LoginSubmitButton({required this.isLoading, required this.onPressed});

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      child: Text(isLoading ? 'Giriş yapılıyor…' : 'Giriş yap'),
    );
  }
}

String? _validateEmail(String? value) {
  if (_emailPattern.hasMatch(value?.trim() ?? '')) return null;
  return 'Geçerli bir e-posta girin';
}

String? _validatePassword(String? value) {
  if ((value ?? '').length >= passwordMinLength) return null;
  return 'Şifre en az $passwordMinLength karakter olmalı';
}
