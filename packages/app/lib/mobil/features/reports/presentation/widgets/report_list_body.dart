import 'package:flutter/material.dart';

import '../../../../shared/app_theme.dart';
import '../../../../shared/ui/breathing.dart';
import '../../../../shared/ui/buttons.dart';
import '../../../../shared/ui/motion.dart';
import '../../../../shared/ui/skeleton.dart';
import '../../data/report_list_item.dart';
import '../student/widgets/report_card.dart';

/// Yüklenirken gösterilen iskelet kart sayısı.
const _skeletonCount = 4;

/// Listenin sonuna bu kadar (piksel) kala bir sonraki sayfa istenir.
const loadMoreThreshold = 200.0;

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
    this.headerSlivers = const [],
    this.emptyAction,
    this.leavingId,
  });

  final bool isLoading;
  final bool loadFailed;
  final List<ReportListItem> items;
  final String emptyMessage;

  /// Boş durumda mesajın altına yazılan ipucu; `null` ise varsayılan.
  final String? emptyHint;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;

  /// Verilirse kartın altına döndürdüğü düğme konur (`null`: düğme yok).
  final Widget? Function(ReportListItem report)? actionBuilder;

  /// Verilirse karta dokununca çağrılır.
  final ValueChanged<ReportListItem>? onTap;

  /// Listenin kaydırma denetleyicisi (sona yaklaşınca sonraki sayfa için).
  final ScrollController? controller;
  final bool isLoadingMore;
  final bool loadMoreFailed;
  final VoidCallback? onRetryMore;

  /// Listenin üstüne konan sliver'lar (ör. büyüyüp küçülen başlık).
  final List<Widget> headerSlivers;

  /// Boş durumda mesajın altında gösterilen düğme.
  final Widget? emptyAction;

  /// Listeden kalkmak üzere olan bildirim; kartı sağa kayıp solar.
  final String? leavingId;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          ...headerSlivers,
          ..._buildContent(context),
          // Yüzen alt menünün arkasında kalmasın.
          SliverToBoxAdapter(
            child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 24),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context) {
    if (isLoading) {
      // Dönen daire yerine kartların iskeleti.
      return [
        SliverList.list(
          children: [
            for (var i = 0; i < _skeletonCount; i++) const SkeletonCard(),
          ],
        ),
      ];
    }
    if (loadFailed && items.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 72),
            child: _StateMessage(
              icon: Icons.error_outline_rounded,
              title: 'Bildirimler yüklenemedi',
              action: PrimaryButton(
                onPressed: onRetry,
                icon: Icons.refresh_rounded,
                label: 'Tekrar dene',
              ),
            ),
          ),
        ),
      ];
    }
    if (items.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 56),
            child: _StateMessage(
              icon: Icons.inbox_rounded,
              title: emptyMessage,
              hint: emptyHint ?? 'Yenilemek için aşağı çekin',
              action: emptyAction,
            ),
          ),
        ),
      ];
    }
    final showFooter = isLoadingMore || loadMoreFailed;
    return [
      SliverList.builder(
        itemCount: items.length + (showFooter ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == items.length) return _buildFooter();
          return FadeSlideIn.staggered(
            index: index,
            child: _SlideOut(
              active: items[index].id == leavingId,
              child: ReportCard(
                report: items[index],
                action: actionBuilder?.call(items[index]),
                onTap: _tapOf(items[index]),
              ),
            ),
          );
        },
      ),
    ];
  }

  /// Listenin sonu: sonraki sayfa yükleniyor ya da yüklenemedi.
  Widget _buildFooter() {
    if (!loadMoreFailed) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      children: [
        const Text('Daha fazlası yüklenemedi'),
        TextButton(onPressed: onRetryMore, child: const Text('Tekrar dene')),
      ],
    );
  }

  VoidCallback? _tapOf(ReportListItem report) {
    final onTap = this.onTap;
    return onTap == null ? null : () => onTap(report);
  }
}

/// Boş ya da hata durumu: yuvarlak zeminde simge, başlık, isteğe bağlı
/// açıklama ve düğme.
class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.icon,
    required this.title,
    this.hint,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? hint;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hint = this.hint;
    final action = this.action;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BreathingIcon(icon: icon, size: 40),
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(
              hint,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) ...[const SizedBox(height: 16), action],
        ],
      ),
    );
  }
}

/// [active] olunca çocuğu sağa kaydırıp soldurur ("Üstlen"den sonra kart
/// listeden kayarak çıkar). Animasyonlar kapalıysa hiçbir şey yapmaz.
class _SlideOut extends StatelessWidget {
  const _SlideOut({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return AnimatedSlide(
      duration: switchDuration,
      curve: Curves.easeInCubic,
      offset: active ? const Offset(1, 0) : Offset.zero,
      child: AnimatedOpacity(
        duration: switchDuration,
        opacity: active ? 0 : 1,
        child: child,
      ),
    );
  }
}
