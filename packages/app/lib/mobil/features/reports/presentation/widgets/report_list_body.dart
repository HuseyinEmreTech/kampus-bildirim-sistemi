import 'package:flutter/material.dart';

import '../../data/report_list_item.dart';
import '../student/widgets/report_card.dart';

/// Listenin sonuna bu kadar (piksel) kala bir sonraki sayfa istenir.
const loadMoreThreshold = 200.0;

/// Boş listedeki simgenin boyutu.
const _emptyIconSize = 64.0;

/// Bildirim listelerinin ortak gövdesi: yükleniyor, hata ve "Tekrar dene",
/// boş durum ya da aşağı çekip yenilenebilen liste; sonunda sonraki sayfa
/// yükleniyor ya da yüklenemedi satırı.
class ReportListBody extends StatelessWidget {
  const ReportListBody({
    super.key,
    required this.isLoading,
    required this.loadFailed,
    required this.items,
    required this.emptyMessage,
    required this.onRefresh,
    required this.onRetry,
    this.emptyHint,
    this.actionBuilder,
    this.onTap,
    this.controller,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
    this.onRetryMore,
  });

  final bool isLoading;
  final bool loadFailed;
  final List<ReportListItem> items;
  final String emptyMessage;

  /// Boş durumda mesajın altına yazılan ipucu; `null` ise gösterilmez.
  final String? emptyHint;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;

  /// Verilirse her kartın altına bu düğme konur.
  /// `null` dönerse o kartta düğme olmaz.
  final Widget? Function(ReportListItem report)? actionBuilder;

  /// Verilirse karta dokununca çağrılır.
  final ValueChanged<ReportListItem>? onTap;

  /// Listenin kaydırma denetleyicisi (sona yaklaşınca sonraki sayfa için).
  final ScrollController? controller;
  final bool isLoadingMore;
  final bool loadMoreFailed;
  final VoidCallback? onRetryMore;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Bildirimler yükleniyor'),
          ],
        ),
      );
    }
    if (loadFailed && items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: _emptyIconSize,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Bildirimler yüklenemedi',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Tekrar dene')),
          ],
        ),
      );
    }
    if (items.isEmpty) return _buildEmpty(context);
    final showFooter = isLoadingMore || loadMoreFailed;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
        itemCount: items.length + (showFooter ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == items.length) return _buildFooter();
          return ReportCard(
            report: items[index],
            action: actionBuilder?.call(items[index]),
            onTap: _tapOf(items[index]),
          );
        },
      ),
    );
  }

  /// Boş durum da kaydırılabilir olmalı ki aşağı çekip yenilenebilsin.
  Widget _buildEmpty(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 120, 24, 32),
            child: Column(
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: _emptyIconSize,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(height: 12),
                Text(
                  emptyMessage,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (emptyHint != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    emptyHint!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Listenin sonu: sonraki sayfa yükleniyor ya da yüklenemedi.
  Widget _buildFooter() {
    if (!loadMoreFailed) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text('Daha fazlası yüklenemedi'),
          TextButton(onPressed: onRetryMore, child: const Text('Tekrar dene')),
        ],
      ),
    );
  }

  VoidCallback? _tapOf(ReportListItem report) {
    final onTap = this.onTap;
    return onTap == null ? null : () => onTap(report);
  }
}
