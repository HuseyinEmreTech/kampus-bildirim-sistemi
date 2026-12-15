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
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Giriş')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < _compactHeightThreshold;
            final pagePadding = compact ? _compactPagePadding : _pagePadding;
            final sectionGap = compact ? _compactSectionGap : _sectionGap;
            final heroSize = compact ? _compactHeroIconSize : _heroIconSize;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _autovalidate,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      pagePadding,
                      compact ? 16 : 24,
                      pagePadding,
                      compact ? 16 : 32,
                    ),
                    children: [
                      Container(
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
                      ),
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
                        controller: _emailController,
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
                        controller: _passwordController,
                        decoration: const InputDecoration(
                          labelText: 'Şifre',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _login(),
                        validator: _validatePassword,
                      ),
                      SizedBox(height: sectionGap),
                      if (_errorMessage case final message?)
                        Container(
                          margin: const EdgeInsets.only(bottom: _fieldGap),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: colorScheme.onErrorContainer,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  message,
                                  style: TextStyle(
                                    color: colorScheme.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      FilledButton(
                        onPressed: _isLoading ? null : _login,
                        child: Text(
                          _isLoading ? 'Giriş yapılıyor…' : 'Giriş yap',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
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
