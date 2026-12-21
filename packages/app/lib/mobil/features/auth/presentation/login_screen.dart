import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../shared/app_theme.dart';
import '../../../shared/error_text.dart';
import '../../../shared/readable_width.dart';
import '../../../shared/ui/app_logo.dart';
import '../../../shared/ui/buttons.dart';
import '../../../shared/ui/motion.dart';
import '../data/auth_source.dart';
import '../data/session.dart';

/// Form alanları arasındaki boşluk.
const _fieldGap = 14.0;

/// Ekran kenarından boşluk.
const _sidePadding = 24.0;

/// Formun oturduğu levhanın üst köşelerinin yuvarlaklığı.
const _sheetRadius = 36.0;

/// Logonun cam levhası ve içindeki logonun boyutu.
const _logoPlate = 112.0;
const _logoSize = 72.0;
const _glassBlur = 14.0;

/// Bu yükseklikten kısa alanda (yatay telefon, açık klavye) başlık küçülür.
const _compactHeight = 700.0;
const _compactLogoPlate = 64.0;
const _compactLogoSize = 40.0;

/// Levhanın aşağıdan kayma mesafesi.
const _sheetOffset = 72.0;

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
  bool _hidePassword = true;
  String? _errorMessage;

  /// Her hatada artar; paneli bir kez salladığı için.
  int _errorTick = 0;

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
        _showError('Geçersiz e-posta veya şifre');
      case LoginFailed():
        _showError('Sunucu hatası, tekrar deneyin');
    }
  }

  void _showError(String message) {
    setState(() {
      _errorMessage = message;
      _errorTick++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Zemin koyu mavi: saat ve pil simgeleri açık renk olsun.
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: campusBlueDeep,
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: campusGradient),
          child: ReadableWidth(
            child: Form(
              key: _formKey,
              autovalidateMode: _autovalidate,
              // ListView değil: ekran dışındaki alanlar da oluşsun ve
              // doğrulansın.
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Hero(
                            compact: constraints.maxHeight < _compactHeight,
                          ),
                          Expanded(child: _buildSheet(theme)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Beyaz levha: alttan süzülerek gelir, içinde form ve hızlı girişler.
  Widget _buildSheet(ThemeData theme) {
    return FadeSlideIn(
      delay: const Duration(milliseconds: 140),
      offset: _sheetOffset,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(_sheetRadius),
          ),
        ),
        // Altta sistem gezinme tuşları kadar boşluk: son düğmeler onların
        // arkasında kalmasın.
        padding:
            const EdgeInsets.fromLTRB(
              _sidePadding,
              28,
              _sidePadding,
              _sidePadding,
            ) +
            EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Hoş geldiniz', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Kampüs e-postanız ve şifrenizle giriş yapın.',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: _sidePadding),
            ..._buildFields(),
            const SizedBox(height: 16),
            if (_errorMessage case final message?)
              Shake(trigger: _errorTick, child: ErrorText(message)),
            const SizedBox(height: 16),
            PrimaryButton(
              label: _isLoading ? 'Giriş yapılıyor…' : 'Giriş yap',
              isLoading: _isLoading,
              onPressed: _login,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFields() {
    return [
      TextFormField(
        controller: _emailController,
        decoration: const InputDecoration(
          labelText: 'E-posta',
          prefixIcon: Icon(Icons.mail_outline_rounded),
        ),
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        validator: _validateEmail,
      ),
      const SizedBox(height: _fieldGap),
      TextFormField(
        controller: _passwordController,
        decoration: InputDecoration(
          labelText: 'Şifre',
          prefixIcon: const Icon(Icons.lock_outline_rounded),
          suffixIcon: IconButton(
            tooltip: _hidePassword ? 'Şifreyi göster' : 'Şifreyi gizle',
            onPressed: () => setState(() => _hidePassword = !_hidePassword),
            icon: Icon(
              _hidePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
        ),
        obscureText: _hidePassword,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => _login(),
        validator: _validatePassword,
      ),
    ];
  }
}

/// Üstte logo, uygulamanın adı ve ne işe yaradığı. Logo yumuşakça belirir.
/// Belli bir üniversitenin adı yok; her kampüs kullanabilir.
class _Hero extends StatelessWidget {
  const _Hero({required this.compact});

  /// Kısa ekranda küçük logo, tek satır başlık; açıklama gizlenir.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final topInset = MediaQuery.paddingOf(context).top;
    final plate = compact ? _compactLogoPlate : _logoPlate;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        _sidePadding,
        topInset + (compact ? 12 : 40),
        _sidePadding,
        compact ? 16 : 44,
      ),
      child: FadeSlideIn(
        child: Column(
          children: [
            // Cam levha: arkadaki degradeyi bulanıklaştırır.
            ClipRRect(
              borderRadius: BorderRadius.circular(plate * 0.3),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: _glassBlur,
                  sigmaY: _glassBlur,
                ),
                child: Container(
                  width: plate,
                  height: plate,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(plate * 0.3),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.32),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: AppLogo(
                    size: compact ? _compactLogoSize : _logoSize,
                    showTile: false,
                  ),
                ),
              ),
            ),
            SizedBox(height: compact ? 10 : 22),
            Text(
              'Kampüs Bildirim',
              textAlign: TextAlign.center,
              style: text.headlineLarge?.copyWith(color: Colors.white),
            ),
            if (!compact) ...[
              const SizedBox(height: 8),
              Text(
                'Kampüste gördüğün sorunu fotoğraf ve konumla birkaç saniyede bildir.',
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.82),
                ),
              ),
            ],
          ],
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
