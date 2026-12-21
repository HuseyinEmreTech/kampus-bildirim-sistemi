import 'package:flutter/material.dart';

import '../../../../../shared/app_theme.dart';
import '../../../../../shared/date_format.dart';
import '../../../../../shared/ui/motion.dart';
import '../../../data/report_list_item.dart';
import '../../report_labels.dart';
import '../../widgets/category_badge.dart';
import '../../widgets/status_pill.dart';

export '../../../../../../ortak/features/reports/presentation/report_card.dart'
    show
        largeTextScaleThreshold,
        reportCategoryLabel,
        reportCategoryColor,
        reportStatusLabel;

/// Küçük fotoğrafın ve kategori simgesinin kenarı.
const _thumbnailSize = 64.0;

/// İlerleme çizgisinin kalınlığı ve parçalar arası boşluk.
const _stepHeight = 5.0;
const _stepGap = 6.0;

/// Bu yazı büyütmesinden sonra ya da bu ekran genişliğinin altında durum hapı
/// başlığın yanına sığmaz, altına iner.
const _largeTextScale = 1.3;
const _narrowWidth = 360.0;

/// Listede tek bir bildirimi gösteren kart: solda fotoğraf (ya da kategori
/// simgesi), yer adı, kategori ve tarih; sağ üstte durum hapı; altta üç
/// adımlı ilerleme çizgisi ve isteğe bağlı düğme.
class ReportCard extends StatelessWidget {
  const ReportCard({
    super.key,
    required this.report,
    this.action,
    this.onTap,
    this.isSelected = false,
  });

  final ReportListItem report;

  /// Kartın altında gösterilen isteğe bağlı düğme (ör. görevlinin "Üstlen"i).
  final Widget? action;

  /// Karta dokununca (ör. detayı açmak için).
  final VoidCallback? onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    return Pressable(
      enabled: onTap != null,
      child: Card(
        color: isSelected
            ? Theme.of(context).colorScheme.secondaryContainer
            : null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfo(context),
                const SizedBox(height: 16),
                ProgressSteps(status: report.status),
                if (action != null) ...[
                  const SizedBox(height: 14),
                  // Sığmazsa düğme alt satıra iner (büyük yazı).
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(runSpacing: 8, children: [action]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfo(BuildContext context) {
    final theme = Theme.of(context);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    final largeText =
        MediaQuery.textScalerOf(context).scale(1) >= _largeTextScale ||
        MediaQuery.sizeOf(context).width < _narrowWidth;
    final pill = AnimatedSwitcher(
      duration: switchDuration,
      child: KeyedSubtree(
        key: ValueKey(report.status),
        child: StatusPill(status: report.status),
      ),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(report.place, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Wrap(
          spacing: 12,
          children: [
            Text(categoryLabel(report.category), style: muted),
            // Tarih ortadan bölünmesin; sığmazsa alt satıra geçer.
            Text(formatDate(report.createdAt), style: muted, softWrap: false),
          ],
        ),
        if (largeText) ...[const SizedBox(height: 8), pill],
      ],
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Thumbnail(
          url: report.imageUrl,
          headers: report.imageHeaders,
          fallback: CategoryBadge(
            category: report.category,
            size: _thumbnailSize,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(child: details),
        if (!largeText) ...[const SizedBox(width: 8), pill],
      ],
    );
  }
}

/// Üç adımlı ilerleme çizgisi: Yeni → Üstlenildi → Çözüldü. Ulaşılan adımlar
/// kendi durum renginde dolar; durum değişince renk yumuşakça geçer.
class ProgressSteps extends StatelessWidget {
  const ProgressSteps({super.key, required this.status});

  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final track = Theme.of(context).colorScheme.outlineVariant;
    final animate = !MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: 'Durum: ${statusLabel(status)}',
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (final (index, step) in ReportStatus.values.indexed) ...[
              if (index > 0) const SizedBox(width: _stepGap),
              Expanded(
                child: AnimatedContainer(
                  key: Key('progress-step-$index'),
                  duration: animate ? switchDuration : Duration.zero,
                  height: _stepHeight,
                  decoration: BoxDecoration(
                    color: index <= status.index ? statusColor(step) : track,
                    borderRadius: BorderRadius.circular(_stepHeight),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Bildirimin küçük fotoğrafı; adres yoksa, yüklenirken ya da yüklenemezse
/// [fallback] (kategori simgesi). Kartın yazısı bildirimi anlattığı için
/// ekran okuyucuya ayrıca okunmaz.
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.url,
    required this.headers,
    required this.fallback,
  });

  final String? url;
  final Map<String, String> headers;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    if (url == null || url.isEmpty) return fallback;
    return ClipRRect(
      key: const Key('report-thumbnail'),
      // Kategori kutusuyla aynı köşe yuvarlaklığı.
      borderRadius: BorderRadius.circular(_thumbnailSize / 3),
      child: Image.network(
        url,
        headers: headers,
        width: _thumbnailSize,
        height: _thumbnailSize,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : fallback,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
