import 'package:flutter/material.dart';

import '../../../../shared/error_text.dart';
import '../../../../shared/form_padding.dart';
import '../../../../shared/location/location_field.dart';
import '../../../../shared/location/location_source.dart';
import '../../../../shared/photo/photo_field.dart';
import '../../../../shared/photo/photo_picker.dart';
import '../../../../shared/readable_width.dart';
import '../../../../shared/ui/buttons.dart';
import '../../../../shared/ui/motion.dart';
import '../../data/new_report.dart';
import '../../data/report_creator.dart';
import '../../data/report_list_item.dart';
import '../report_labels.dart';

/// Oluşturma ekranının kullandığı kaynaklar.
class ReportCreateSources {
  const ReportCreateSources({
    required this.creator,
    required this.photoPicker,
    required this.gps,
    required this.buildings,
  });

  final ReportCreator creator;
  final PhotoPicker photoPicker;
  final LocationProvider gps;
  final BuildingsSource buildings;
}

/// Öğrencinin yeni bildirim oluşturduğu ekran (USR 01): kategori, açıklama,
/// yer tarifi, fotoğraf ve konum. Buradaki kontroller yalnızca kullanıcıya
/// erken uyarı içindir; asıl doğrulama sunucudadır.
class ReportCreateScreen extends StatefulWidget {
  const ReportCreateScreen({super.key, required this.sources});

  final ReportCreateSources sources;

  @override
  State<ReportCreateScreen> createState() => _ReportCreateScreenState();
}

class _ReportCreateScreenState extends State<ReportCreateScreen> {
  final _formKey = GlobalKey<FormState>();

  /// İlk başarısız gönderimden sonra alanlar her değişiklikte yeniden
  /// denetlenir: düzeltilen alanın uyarısı hemen kalkar.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  final _photoKey = GlobalKey<FormFieldState<PickedPhoto>>();
  final _locationKey = GlobalKey<FormFieldState<LocationChoice>>();
  final _descriptionController = TextEditingController();
  final _placeController = TextEditingController();
  final _scrollController = ScrollController();
  ReportCategory? _category;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _descriptionController.dispose();
    _placeController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final category = _category;
    final photo = _photoKey.currentState?.value;
    final location = _locationKey.currentState?.value;
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.always);
      _scrollController.jumpTo(0);
      return;
    }
    if (category == null || photo == null || location == null) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final result = await widget.sources.creator.create(
      NewReport(
        category: category,
        description: _descriptionController.text.trim(),
        photo: photo,
        location: location,
        place: _placeOrNull(),
      ),
    );
    if (!mounted) return;

    switch (result) {
      case ReportCreated():
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Bildirim oluşturuldu')));
        Navigator.of(context).pop(true);
      case ReportRejected(:final message):
        _showError(message);
      case ReportCreateFailed():
        _showError('Gönderilemedi, tekrar deneyin');
    }
  }

  void _clearServerError() {
    if (_errorMessage == null) return;
    setState(() => _errorMessage = null);
  }

  void _showError(String message) {
    setState(() {
      _isSubmitting = false;
      _errorMessage = message;
    });
  }

  /// Yazılan yer tarifi; boşsa `null` (yer tarifi isteğe bağlı).
  String? _placeOrNull() {
    final place = _placeController.text.trim();
    return place.isEmpty ? null : place;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni bildirim')),
      body: ReadableWidth(
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          // Kullanıcı bir alanı değiştirince eski sunucu hatası kalkar.
          onChanged: _clearServerError,
          // Bütün alanlar her zaman oluşturulsun ki ekran dışında kalanların
          // doğrulaması da çalışsın (ListView görünmeyeni oluşturmaz).
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: scrollPadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeSlideIn.staggered(
                  index: 0,
                  child: _SectionCard(
                    title: 'Sorun türü',
                    child: _buildCategoryField(),
                  ),
                ),
                FadeSlideIn.staggered(
                  index: 1,
                  child: _SectionCard(
                    title: 'Bildirim bilgileri',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _descriptionController,
                          decoration: const InputDecoration(
                            labelText: 'Açıklama',
                            alignLabelWithHint: true,
                          ),
                          maxLines: 4,
                          maxLength: reportDescriptionMaxLength,
                          validator: _validateDescription,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _placeController,
                          maxLength: reportPlaceMaxLength,
                          decoration: const InputDecoration(
                            labelText: 'Yer tarifi',
                            hintText: 'ör. B Blok 2. kat (isteğe bağlı)',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                FadeSlideIn.staggered(
                  index: 2,
                  child: _SectionCard(
                    title: 'Fotoğraf ve konum',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Fotoğrafta kişi olmasın.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ),
                        PhotoField(
                          key: _photoKey,
                          picker: widget.sources.photoPicker,
                          requiredMessage: 'Fotoğraf ekleyin',
                          recoverLost: true,
                        ),
                        const SizedBox(height: 16),
                        LocationField(
                          key: _locationKey,
                          gps: widget.sources.gps,
                          buildings: widget.sources.buildings,
                        ),
                      ],
                    ),
                  ),
                ),
                if (_errorMessage case final message?) ErrorText(message),
              ],
            ),
          ),
        ),
      ),
      // "Gönder" her zaman altta sabit durur, kaydırınca kaybolmaz.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: PrimaryButton(
            onPressed: _isSubmitting ? null : _submit,
            label: _isSubmitting ? 'Gönderiliyor…' : 'Gönder',
          ),
        ),
      ),
    );
  }

  /// Kategori seçici; seçilmezse form doğrulamasında hata gösterir.
  Widget _buildCategoryField() {
    return FormField<ReportCategory>(
      validator: (_) => _category == null ? 'Kategori seçin' : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final value in ReportCategory.values)
                ChoiceChip(
                  avatar: Icon(categoryIcon(value)),
                  label: Text(categoryLabel(value)),
                  selected: _category == value,
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() => _category = value);
                    if (field.hasError) field.validate();
                  },
                ),
            ],
          ),
          if (field.errorText case final error?) ErrorText(error),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

String? _validateDescription(String? value) {
  final length = value?.trim().length ?? 0;
  if (length < reportDescriptionMinLength) {
    return 'Açıklama en az $reportDescriptionMinLength karakter olmalı';
  }
  return null;
}
