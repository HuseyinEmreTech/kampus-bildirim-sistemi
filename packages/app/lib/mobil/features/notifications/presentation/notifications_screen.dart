import 'dart:async';

import 'package:flutter/material.dart';

import '../../../shared/app_theme.dart';
import '../../../shared/date_format.dart';
import '../../../shared/readable_width.dart';
import '../../../shared/ui/breathing.dart';
import '../../../shared/ui/buttons.dart';
import '../../../shared/ui/motion.dart';
import '../../../shared/ui/skeleton.dart';
import '../../../shared/ui/sliding_segments.dart';
import '../data/notification_item.dart';
import '../data/notifications_source.dart';

/// Yüklenirken gösterilen iskelet satır sayısı.
const _skeletonRowCount = 4;

/// Okunmamış satırın solundaki şeridin genişliği.
const _stripWidth = 4.0;

/// Listenin üstünde gösterilen süzgeç.
enum _Filter { all, unread }

/// Bildirimlerin "ayrı bir kutu" olarak gösterildiği bölüm: öğrencinin
/// "çözüldü" bildirimleri, günlere göre gruplanmış (USR 03).
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.source,
    this.onNotificationTap,
    this.onUnreadCountChanged,
    this.now,
  });

  final NotificationsSource source;

  /// Bildirime dokununca (ör. ilgili bildirimin detayını açmak için).
  final ValueChanged<NotificationItem>? onNotificationTap;

  /// Okunmamış sayısı her değiştiğinde (alt menü rozeti için).
  final ValueChanged<int>? onUnreadCountChanged;

  /// "Şimdi"yi veren saat; test sabit bir an verir.
  final DateTime Function()? now;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _items = <NotificationItem>[];
  int _unreadCount = 0;
  bool _isLoading = true;
  bool _loadFailed = false;
  bool _markingAll = false;
  _Filter _filter = _Filter.all;

  DateTime get _now => widget.now?.call() ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final result = await widget.source.fetchFirstPage();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      switch (result) {
        case NotificationsLoaded(:final items, :final unreadCount):
          _loadFailed = false;
          _items
            ..clear()
            ..addAll(items);
          _setUnread(unreadCount);
        case NotificationsFailed():
          _loadFailed = true;
      }
    });
  }

  void _setUnread(int count) {
    _unreadCount = count;
    widget.onUnreadCountChanged?.call(count);
  }

  /// Bildirimi okundu yapar; yapılamazsa mesaj gösterir. Yapıldı mı döner.
  Future<bool> _markRead(NotificationItem item, {bool quiet = false}) async {
    final marked = await widget.source.markRead(item.id);
    if (!mounted) return false;
    if (!marked) {
      if (!quiet) _showFailure();
      return false;
    }
    setState(() {
      final index = _items.indexWhere((i) => i.id == item.id);
      if (index >= 0 && !_items[index].isRead) {
        _items[index] = _items[index].markedRead();
        _setUnread(_unreadCount - 1);
      }
    });
    return true;
  }

  void _showFailure() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('İşaretlenemedi, tekrar deneyin')),
    );
  }

  /// Okunmamışların hepsini sırayla işaretler; olmayanlar listede kalır.
  Future<void> _markAllRead() async {
    setState(() => _markingAll = true);
    var anyFailed = false;
    for (final item in _items.where((i) => !i.isRead).toList()) {
      final marked = await _markRead(item, quiet: true);
      if (!mounted) return;
      if (!marked) anyFailed = true;
    }
    setState(() => _markingAll = false);
    if (anyFailed) _showFailure();
  }

  /// Satıra dokununca detay açılır, okunmamışsa okundu da yapılır.
  void _open(NotificationItem item) {
    widget.onNotificationTap?.call(item);
    if (!item.isRead) unawaited(_markRead(item));
  }

  void _retry() {
    setState(() => _isLoading = true);
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ReadableWidth(
        child: RefreshIndicator(
          onRefresh: _load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(context)),
              ..._buildContent(context),
              // Yüzen alt menünün arkasında kalmasın.
              SliverToBoxAdapter(
                child: SizedBox(
                  height: MediaQuery.paddingOf(context).bottom + 24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Büyük başlık, okunmamış sayısı, "Tümünü okundu yap" ve süzgeç.
  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    'Bildirimler',
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
                if (_unreadCount > 0) ...[
                  const SizedBox(width: 10),
                  Badge(
                    backgroundColor: campusAmber,
                    textColor: Colors.black,
                    // Ekran okuyucu yalnızca "1" demesin.
                    label: Semantics(
                      container: true,
                      child: Text(
                        '$_unreadCount',
                        semanticsLabel: '$_unreadCount okunmamış bildirim',
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (!_isLoading && _items.isNotEmpty) ...[
              const SizedBox(height: 14),
              SlidingSegments<_Filter>(
                value: _filter,
                onChanged: (filter) => setState(() => _filter = filter),
                segments: const [
                  Segment(_Filter.all, 'Tümü'),
                  Segment(_Filter.unread, 'Okunmamış'),
                ],
              ),
              if (_unreadCount > 0)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _markingAll ? null : _markAllRead,
                    icon: const Icon(Icons.done_all_rounded),
                    label: const Text('Tümünü okundu yap'),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context) {
    if (_isLoading) {
      return [
        SliverList.list(
          children: [
            for (var i = 0; i < _skeletonRowCount; i++) const _SkeletonRow(),
          ],
        ),
      ];
    }
    if (_loadFailed && _items.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: _StateMessage(
            icon: Icons.error_outline_rounded,
            title: 'Bildirimler yüklenemedi',
            action: PrimaryButton(
              onPressed: _retry,
              icon: Icons.refresh_rounded,
              label: 'Tekrar dene',
            ),
          ),
        ),
      ];
    }
    if (_items.isEmpty) {
      return const [
        SliverToBoxAdapter(
          child: _StateMessage(
            icon: Icons.notifications_none_rounded,
            title: 'Henüz bildirim yok',
            hint: 'Bildiriminiz çözülünce burada görürsünüz.',
          ),
        ),
      ];
    }
    final shown = _filter == _Filter.all
        ? _items
        : _items.where((item) => !item.isRead).toList();
    if (shown.isEmpty) {
      return const [
        SliverToBoxAdapter(
          child: _StateMessage(
            icon: Icons.done_all_rounded,
            title: 'Okunmamış bildirim yok',
          ),
        ),
      ];
    }
    return _buildGroups(shown);
  }

  /// Günlere göre gruplar: başlık kaydırırken üstte yapışık kalır.
  List<Widget> _buildGroups(List<NotificationItem> shown) {
    final now = _now;
    final slivers = <Widget>[];
    var rowIndex = 0;
    for (final group in DateGroup.values) {
      final inGroup = shown
          .where((item) => dateGroupOf(item.createdAt, now) == group)
          .toList();
      if (inGroup.isEmpty) continue;
      slivers.add(
        SliverMainAxisGroup(
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: _GroupHeader(group.label),
            ),
            SliverList.builder(
              itemCount: inGroup.length,
              itemBuilder: (context, index) {
                final item = inGroup[index];
                return FadeSlideIn.staggered(
                  index: rowIndex + index,
                  child: _NotificationRow(
                    key: ValueKey(item.id),
                    item: item,
                    time: relativeTime(item.createdAt, now),
                    onTap: () => _open(item),
                    onMarkRead: () => _markRead(item),
                  ),
                );
              },
            ),
          ],
        ),
      );
      rowIndex += inGroup.length;
    }
    return slivers;
  }
}

/// Grup başlığının yüksekliği.
const _groupHeaderHeight = 40.0;

/// Kaydırırken üstte yapışan grup başlığı ("Bugün", "Dün", ...).
class _GroupHeader extends SliverPersistentHeaderDelegate {
  const _GroupHeader(this.label);

  final String label;

  @override
  double get minExtent => _groupHeaderHeight;

  @override
  double get maxExtent => _groupHeaderHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Semantics(
            header: true,
            child: Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_GroupHeader oldDelegate) => oldDelegate.label != label;
}

/// Tek bildirim satırı: solda okunmamış şeridi ve noktası, iki satırlık
/// mesaj, göreli zaman ve "Okundu" düğmesi. Sağa kaydırınca okundu olur
/// (satır silinmez).
class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    super.key,
    required this.item,
    required this.time,
    required this.onTap,
    required this.onMarkRead,
  });

  final NotificationItem item;
  final String time;
  final VoidCallback onTap;
  final Future<bool> Function() onMarkRead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = _buildCard(context, theme);
    if (item.isRead) return row;
    return Dismissible(
      key: ValueKey('swipe-${item.id}'),
      direction: DismissDirection.startToEnd,
      // Satır silinmez; yalnızca okundu işaretlenir, sonra yerine döner.
      confirmDismiss: (_) async {
        unawaited(onMarkRead());
        return false;
      },
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.only(left: 24),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: campusGreen.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(cardRadius),
        ),
        child: const Icon(Icons.done_all_rounded, color: campusGreen),
      ),
      child: row,
    );
  }

  Widget _buildCard(BuildContext context, ThemeData theme) {
    final unread = !item.isRead;
    final animate = !MediaQuery.disableAnimationsOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(cardRadius),
          boxShadow: softShadows(context),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(cardRadius),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedContainer(
                  duration: animate ? switchDuration : Duration.zero,
                  width: _stripWidth,
                  color: unread ? campusAmber : Colors.transparent,
                ),
                Expanded(
                  child: Semantics(
                    container: true,
                    button: true,
                    label:
                        '${unread ? 'Okunmadı' : 'Okundu'}, '
                        '${item.message}, $time',
                    child: ExcludeSemantics(
                      child: InkWell(
                        onTap: onTap,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                          child: _buildText(theme, unread),
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: animate ? switchDuration : Duration.zero,
                  child: unread
                      ? Padding(
                          key: const ValueKey('mark'),
                          padding: const EdgeInsets.only(right: 8),
                          child: Center(
                            child: SoftButton(
                              onPressed: () => unawaited(onMarkRead()),
                              label: 'Okundu',
                              expand: false,
                            ),
                          ),
                        )
                      : const SizedBox(key: ValueKey('done'), width: 8),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildText(ThemeData theme, bool unread) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6, right: 10),
          child: Icon(
            unread ? Icons.circle : Icons.check_circle_outline_rounded,
            size: unread ? 10 : 18,
            color: unread ? campusAmber : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: unread
                    ? theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      )
                    : theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 4),
              Text(
                time,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Yüklenirken satır biçiminde iskelet.
class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(height: 16),
              SizedBox(height: 10),
              SkeletonBox(width: 90, height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

/// Boş ya da hata durumu: nefes alan simge, başlık, açıklama ve düğme.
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
      padding: const EdgeInsets.fromLTRB(32, 56, 32, 0),
      child: Column(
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
