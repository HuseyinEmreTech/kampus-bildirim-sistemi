import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/report_list_item.dart';
import '../../data/reports_source.dart';
import '../../state/report_pager.dart';
import '../../../../shared/ui/buttons.dart';
import '../widgets/report_list_body.dart';
import 'widgets/status_summary.dart';
import 'report_create_screen.dart';
import '../../../../shared/app_theme.dart';
import '../../../../shared/readable_width.dart';

/// Öğrencinin kendi bildirimlerini listeleyen ekran; aşağı kaydırdıkça
/// sonraki sayfa yüklenir, "+" ile yeni bildirim açılır.
class ReportsListScreen extends StatefulWidget {
  const ReportsListScreen({
    super.key,
    required this.source,
    required this.createSources,
    this.onReportTap,
    this.greetingName,
  });

  final ReportsSource source;

  /// "Bildirim oluştur" ekranına verilen kaynaklar.
  final ReportCreateSources createSources;

  /// Karta dokununca (ör. detayı açmak için).
  final ValueChanged<ReportListItem>? onReportTap;

  /// Giriş yapanın adı; verilirse başlıkta "Merhaba, Ayşe" (ilk ad) yazar.
  final String? greetingName;

  @override
  State<ReportsListScreen> createState() => _ReportsListScreenState();
}

class _ReportsListScreenState extends State<ReportsListScreen> {
  late final _pager = ReportPager(widget.source.fetchPage);
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    unawaited(_pager.reload());
  }

  @override
  void dispose() {
    _scroll.dispose();
    _pager.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.extentAfter > loadMoreThreshold) return;
    unawaited(_pager.loadMore());
  }

  /// Oluşturma ekranını açar; bildirim oluşturulduysa listeyi baştan yükler.
  Future<void> _openCreateScreen() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ReportCreateScreen(sources: widget.createSources),
      ),
    );
    if (created != true) return;
    await _pager.reload();
  }

  /// "Ayşe Yılmaz" → "Merhaba, Ayşe"; ad yoksa ekranın adı.
  String get _title {
    final first = widget.greetingName?.trim().split(RegExp(r'\s+')).first;
    if (first == null || first.isEmpty) return 'Sorunlarım';
    return 'Merhaba, $first';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ReadableWidth(
        child: ListenableBuilder(
          listenable: _pager,
          builder: (context, _) => ReportListBody(
            headerSlivers: [
              SliverAppBar.medium(title: Text(_title), pinned: true),
              if (!_pager.isLoading)
                SliverToBoxAdapter(child: StatusSummary(items: _pager.items)),
            ],
            isLoading: _pager.isLoading,
            loadFailed: _pager.loadFailed,
            items: _pager.items,
            emptyMessage: 'Henüz bildiriminiz yok',
            emptyAction: PrimaryButton(
              label: 'Sorun bildir',
              icon: Icons.add_location_alt_rounded,
              onPressed: _openCreateScreen,
            ),
            onRefresh: _pager.reload,
            onRetry: () => unawaited(_pager.reset()),
            onTap: widget.onReportTap,
            controller: _scroll,
            isLoadingMore: _pager.isLoadingMore,
            loadMoreFailed: _pager.loadMoreFailed,
            onRetryMore: () => unawaited(_pager.retryMore()),
          ),
        ),
      ),
      // Yüzen alt menü sayfanın arkasına uzandığı için düğme onun üstünde durur.
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: FloatingActionButton.extended(
          onPressed: _openCreateScreen,
          tooltip: 'Yeni bildirim',
          icon: const _PinPlusIcon(),
          label: const Text('Sorun bildir'),
        ),
      ),
    );
  }
}

/// Konum iğnesinin içinde artı: "yeni yer bildir". Testler ve ekran okuyucu
/// için artı simgesi (`Icons.add`) gerçek bir simge olarak durur.
class _PinPlusIcon extends StatelessWidget {
  const _PinPlusIcon();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 28,
      child: Stack(
        alignment: Alignment(0, -0.3),
        children: [
          Icon(Icons.location_on_rounded, size: 30),
          Icon(Icons.add, size: 13, color: campusAmber),
        ],
      ),
    );
  }
}
