import 'package:flutter/material.dart';

import '../../../../shared/form_padding.dart';
import '../../../../shared/photo/photo_field.dart';
import '../../../../shared/photo/photo_picker.dart';
import '../../../../shared/error_text.dart';
import '../../../../shared/readable_width.dart';
import '../../../../shared/ui/buttons.dart';
import '../../../../shared/ui/motion.dart';
import '../../data/report_resolver.dart';

/// Notun en çok karakter sayısı. API'de yazılı bir sınır yok (doğrulanmadı);
/// bildirim açıklamasıyla aynı tutuldu.
const resolutionNoteMaxLength = 500;

const _sectionGap = 16.0;
const _sectionPadding = EdgeInsets.all(16);

/// Görevlinin üstlendiği bildirimi çözüldü işaretlediği ekran (USR 06):
/// sonuç fotoğrafı zorunlu (Rule 04), not isteğe bağlı.
class ResolveScreen extends StatefulWidget {
  const ResolveScreen({
    super.key,
    required this.reportId,
    required this.resolver,
    required this.photoPicker,
  });

  final String reportId;
  final ReportResolver resolver;
  final PhotoPicker photoPicker;

  @override
  State<ResolveScreen> createState() => _ResolveScreenState();
}

class _ResolveScreenState extends State<ResolveScreen> {
  final _formKey = GlobalKey<FormState>();

  /// İlk başarısız gönderimden sonra alanlar her değişiklikte yeniden
  /// denetlenir: düzeltilen alanın uyarısı hemen kalkar.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  final _photoKey = GlobalKey<FormFieldState<PickedPhoto>>();
  final _noteController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final photo = _photoKey.currentState?.value;
    if (!_formKey.currentState!.validate() || photo == null) {
      setState(() => _autovalidate = AutovalidateMode.always);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final note = _noteController.text.trim();
    final result = await widget.resolver.resolve(
      reportId: widget.reportId,
      photo: photo,
      note: note.isEmpty ? null : note,
    );
    if (!mounted) return;

    switch (result) {
      case ReportResolved():
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Bildirim çözüldü')));
        Navigator.of(context).pop(true);
      case ReportResolveRejected(:final message):
        _showError(message);
      case ReportResolveFailed():
        _showError('Gönderilemedi, tekrar deneyin');
    }
  }

  void _showError(String message) {
    setState(() {
      _isSubmitting = false;
      _errorMessage = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Çözüldü işaretle')),
      body: ReadableWidth(
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          // Bütün alanlar her zaman oluşturulsun ki ekran dışında kalanların
          // doğrulaması da çalışsın (ListView görünmeyeni oluşturmaz).
          child: SingleChildScrollView(
            padding: scrollPadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeSlideIn.staggered(
                  index: 0,
                  child: _SectionCard(
                    title: 'Sonuç fotoğrafı',
                    child: PhotoField(
                      key: _photoKey,
                      picker: widget.photoPicker,
                      requiredMessage: 'Sonuç fotoğrafı ekleyin',
                    ),
                  ),
                ),
                const SizedBox(height: _sectionGap),
                FadeSlideIn.staggered(
                  index: 1,
                  child: _SectionCard(
                    title: 'Çözüm notu',
                    child: TextFormField(
                      controller: _noteController,
                      decoration: const InputDecoration(
                        labelText: 'Not (isteğe bağlı)',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                      maxLength: resolutionNoteMaxLength,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildSubmitBar(context),
    );
  }

  /// Gönder düğmesi ekranın altında sabit: kaydırmadan görünür ve açık bir
  /// SnackBar onu örtmez. Scaffold alt çubuğu klavyeyle kaldırmadığı için
  /// klavye yüksekliği kadar alt boşluk eklenir; düğme klavyenin üstünde kalır.
  Widget _buildSubmitBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: _sectionPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_errorMessage case final message?) ...[
                ErrorText(message),
                const SizedBox(height: _sectionGap),
              ],
              PrimaryButton(
                onPressed: _isSubmitting ? null : _submit,
                label: _isSubmitting
                    ? 'Gönderiliyor…'
                    : 'Çözüldü olarak işaretle',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Başlıklı kart; dış boşluğu formun dolgusu verir.
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: _sectionPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
