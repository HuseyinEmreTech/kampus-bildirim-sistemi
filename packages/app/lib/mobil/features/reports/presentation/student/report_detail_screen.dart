import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../shared/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../../shared/readable_width.dart';
import '../../../../shared/section_title.dart';
import '../../../../shared/ui/skeleton.dart';
import '../../data/report_detail.dart';
import '../../data/report_detail_source.dart';
import '../report_labels.dart';
import '../widgets/category_badge.dart';
import '../widgets/status_pill.dart';

/// Detayın altındaki işlem düğmelerini kurar; [reload] detayı yeniden yükler.
typedef ReportActionBuilder = Widget Function(
  ReportDetail detail,
  Future<void> Function() reload,
);

/// Fotoğrafların ekrandaki yüksekliği.
const _photoHeight = 260.0;

/// Zaman çizelgesindeki nokta ve bağlayan çizgi ölçüleri.
const _dotSize = 14.0;
const _lineWidth = 2.0;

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
      body: ReadableWidth(
        child: switch (_result) {
          null => const _DetailSkeleton(),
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
      ),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.detail, this.actions});

  final ReportDetail detail;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    final resolution = detail.resolution;
    return ListView(
      padding:
          const EdgeInsets.all(16) +
          EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      children: [
        _Photo(
          url: detail.photoUrl,
          headers: detail.photoHeaders,
          label: 'Bildirim fotoğrafı',
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            CategoryBadge(category: detail.category),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(detail.place, style: theme.textTheme.titleLarge),
                  Wrap(
                    spacing: 12,
                    children: [
                      Text(categoryLabel(detail.category), style: muted),
                      Text(formatDate(detail.createdAt), style: muted),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: StatusPill(status: detail.status),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(detail.description),
          ),
        ),
        if (actions case final actions?) ...[
          const SizedBox(height: 16),
          actions,
        ],
        if (resolution != null) ...[
          const SectionTitle('Sonuç'),
          DecoratedBox(
            decoration: BoxDecoration(
              color: campusGreen.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(cardRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Photo(
                    url: resolution.photoUrl,
                    headers: detail.photoHeaders,
                    label: 'Sonuç fotoğrafı',
                  ),
                  if (resolution.note case final note?)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
                      child: Text(note),
                    ),
                ],
              ),
            ),
          ),
        ],
        if (detail.history.isNotEmpty) ...[
          const SectionTitle('Durum geçmişi'),
          for (final (index, change) in detail.history.indexed)
            _HistoryRow(
              change: change,
              isLast: index == detail.history.length - 1,
            ),
        ],
      ],
    );
  }
}

/// Durum geçmişinde zaman çizelgesi satırı: durumun renginde nokta, altına
/// inen çizgi, adı, tarih ve not.
class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.change, required this.isLast});

  final StatusChange change;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = statusColor(change.to);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                const SizedBox(height: 4),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: _dotSize),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: _lineWidth,
                      color: theme.colorScheme.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    statusLabel(change.to),
                    style: theme.textTheme.titleSmall,
                  ),
                  // Not varsa tarihin yanına: "16.10.2026 · Yerine gidiliyor".
                  Text(
                    [formatDate(change.changedAt), ?change.note].join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Detay yüklenirken fotoğraf ve satır biçiminde iskelet.
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(height: _photoHeight, radius: cardRadius),
          SizedBox(height: 16),
          SkeletonBox(height: 22),
          SizedBox(height: 10),
          SkeletonBox(width: 160, height: 14),
          SizedBox(height: 10),
          SkeletonBox(width: 90, height: 28, radius: 14),
        ],
      ),
    );
  }
}

/// Fotoğraf; yüklenemezse yerinde kırık resim simgesi. Ekran okuyucu iki
/// durumda da [label]'ı okur.
class _Photo extends StatelessWidget {
  const _Photo({required this.url, required this.headers, required this.label});

  final String url;
  final Map<String, String> headers;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      image: true,
      label: label,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(cardRadius),
        child: Image.network(
          url,
          headers: headers,
          height: _photoHeight,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          errorBuilder: (context, _, _) => Container(
            height: _photoHeight,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Center(child: Icon(Icons.broken_image_outlined)),
          ),
        ),
      ),
    );
  }
}
