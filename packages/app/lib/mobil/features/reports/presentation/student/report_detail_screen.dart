import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../shared/form_padding.dart';
import '../../../../shared/date_format.dart';
import '../../data/report_detail.dart';
import '../../data/report_detail_source.dart';
import 'widgets/report_card.dart';

/// Detayın altındaki işlem düğmelerini kurar; [reload] detayı yeniden yükler.
typedef ReportActionBuilder = Widget Function(
  ReportDetail detail,
  Future<void> Function() reload,
);

/// Fotoğrafların ekrandaki yüksekliği.
const _photoHeight = 200.0;

/// Bildirim detayı: bilgiler, fotoğraf ve durum geçmişi (USR 02); çözüldüyse
/// görevlinin sonuç fotoğrafı ve notu (USR 03).
class ReportDetailScreen extends StatefulWidget {
  const ReportDetailScreen({
    super.key,
    required this.reportId,
    required this.source,
    this.actionBuilder,
  });

  final String reportId;
  final ReportDetailSource source;

  /// Görevlinin Üstlen / Çöz düğmeleri; öğrencide `null`.
  final ReportActionBuilder? actionBuilder;

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  /// `null` iken yükleniyor.
  ReportDetailResult? _result;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _result = null);
    final result = await widget.source.fetch(widget.reportId);
    if (!mounted) return;
    setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bildirim detayı')),
      body: switch (_result) {
        null => const Center(child: CircularProgressIndicator()),
        ReportDetailLoaded(:final detail) => _DetailView(
          detail: detail,
          actions: widget.actionBuilder?.call(detail, _load),
        ),
        ReportDetailNotFound() => const Center(
          child: Text('Bildirim bulunamadı'),
        ),
        ReportDetailFailed() => Center(
          child: TextButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('Tekrar dene'),
          ),
        ),
      },
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.detail, this.actions});

  final ReportDetail detail;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final resolution = detail.resolution;
    return ListView(
      padding: scrollPadding(context),
      children: [
        _Photo(url: detail.photoUrl, headers: detail.photoHeaders),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(label: Text(reportCategoryLabel(detail.category))),
                    Chip(label: Text(reportStatusLabel(detail.status))),
                  ],
                ),
                const SizedBox(height: 12),
                Text(detail.place, style: textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  formatDate(detail.createdAt),
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Text(detail.description),
              ],
            ),
          ),
        ),
        if (actions case final actions?) ...[
          const SizedBox(height: 16),
          actions,
        ],
        if (resolution != null) ...[
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sonuç', style: textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _Photo(
                    url: resolution.photoUrl,
                    headers: detail.photoHeaders,
                  ),
                  if (resolution.note case final note?) ...[
                    const SizedBox(height: 12),
                    Text(note),
                  ],
                ],
              ),
            ),
          ),
        ],
        if (detail.history.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text('Durum geçmişi', style: textTheme.titleMedium),
                ),
                for (final change in detail.history)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.circle, size: 12),
                    title: Text(reportStatusLabel(change.to)),
                    subtitle: Text(
                      [formatDate(change.changedAt), ?change.note].join(' · '),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Fotoğraf; yüklenemezse yerinde kırık resim simgesi.
class _Photo extends StatelessWidget {
  const _Photo({required this.url, required this.headers});

  final String url;
  final Map<String, String> headers;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      headers: headers,
      height: _photoHeight,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const SizedBox(
        height: _photoHeight,
        child: Center(child: Icon(Icons.broken_image)),
      ),
    );
  }
}
