import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../shared/app_theme.dart';
import '../../../../shared/photo/photo_picker.dart';
import '../../../../shared/readable_width.dart';
import '../../../../shared/ui/sliding_segments.dart';
import '../../data/report_assigner.dart';
import '../../data/report_list_item.dart';
import '../../data/report_resolver.dart';
import '../../data/staff_reports_source.dart';
import '../../state/report_pager.dart';
import '../report_labels.dart';
import '../widgets/report_list_body.dart';
import 'resolve_screen.dart';
import 'staff_report_actions.dart';

/// Görevlinin bildirim listesi: "Gelen" ve "Benimkiler" sekmeleri ve kategori
/// filtresi (USR 04); "Gelen"deki bildirimler buradan üstlenilir (USR 05),
/// "Benimkiler"deki üstlenilmiş bildirimler çözülür (USR 06). Aşağı
/// kaydırdıkça sonraki sayfa yüklenir.
class StaffReportsScreen extends StatefulWidget {
  const StaffReportsScreen({
    super.key,
    required this.source,
    required this.assigner,
    required this.resolver,
    required this.photoPicker,
    this.onReportTap,
  });

  final StaffReportsSource source;
  final ReportAssigner assigner;

  /// "Çöz" ekranı için (USR 06).
  final ReportResolver resolver;
  final PhotoPicker photoPicker;

  /// Karta dokununca (ör. detayı açmak için); ekran kapanınca liste yenilenir
  /// (detayda Üstlen / Çöz yapılmış olabilir).
  final Future<void> Function(ReportListItem report)? onReportTap;

  @override
  State<StaffReportsScreen> createState() => _StaffReportsScreenState();
}

class _StaffReportsScreenState extends State<StaffReportsScreen> {
  StaffReportsView _view = StaffReportsView.incoming;

  /// Seçili kategori; `null` ise tüm kategoriler.
  ReportCategory? _category;

  /// Sekme ya da kategori değişince `reset` ile baştan yüklenir; eski
  /// seçimin geç gelen cevabı yok sayılır.
  late final _pager = ReportPager(
    ({required offset, required limit}) => widget.source.fetchPage(
      _view,
      category: _category,
      offset: offset,
      limit: limit,
    ),
  );
  final _scroll = ScrollController();

  /// Üstlenme isteği süren bildirim; o kartın düğmesi kilitlenir.
  String? _assigningId;

  /// Her sekmenin son bilinen bildirim sayısı (sekme rozeti); yalnızca liste
  /// tamamen yüklendiyse bilinir.
  final _counts = <StaffReportsView, int>{};

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _pager.addListener(_rememberCount);
    unawaited(_pager.reload());
  }

  @override
  void dispose() {
    _pager.removeListener(_rememberCount);
    _scroll.dispose();
    _pager.dispose();
    super.dispose();
  }

  void _rememberCount() {
    if (_pager.isLoading || _pager.loadFailed || _pager.hasMore) return;
    // Süzgeç açıkken sayı eksik olur; yalnızca "Tümü" görünümünde saklanır.
    if (_category != null) return;
    final count = _pager.items.length;
    if (_counts[_view] == count) return;
    // Ağaç kurulurken değil, sonra: setState çerçeve içinde çağrılamaz.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _counts[_view] = count);
    });
  }

  void _onScroll() {
    if (_scroll.position.extentAfter > loadMoreThreshold) return;
    unawaited(_pager.loadMore());
  }

  /// [reportId] kimlikli bildirimi üstlenir, sonucu söyler ve listeyi
  /// yeniler.
  Future<void> _assign(String reportId) async {
    setState(() => _assigningId = reportId);
    final result = await widget.assigner.assign(reportId);
    if (!mounted) return;

    setState(() => _assigningId = null);
    _showAssignResult(result);
    if (result is ReportAssignFailed) return;
    await _pager.reload();
  }

  void _showAssignResult(ReportAssignResult result) {
    final message = assignResultMessage(result);
    final content = result is ReportAssigned
        ? Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: campusGreen),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          )
        : Text(message);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: content));
  }

  /// Detay açıksa bekler, dönünce listeyi yeniler.
  Future<void> _openDetail(ReportListItem report) async {
    final onTap = widget.onReportTap;
    if (onTap == null) return;
    await onTap(report);
    if (!mounted) return;
    await _pager.reload();
  }

  /// Çözme ekranını açar; çözüldüyse listeyi yeniler.
  Future<void> _openResolve(String reportId) async {
    final resolved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ResolveScreen(
          reportId: reportId,
          resolver: widget.resolver,
          photoPicker: widget.photoPicker,
        ),
      ),
    );
    if (resolved != true) return;
    await _pager.reload();
  }

  /// Yalnızca üstlenilmiş (henüz çözülmemiş) ve kimliği olan bildirimde
  /// "Çöz".
  Widget? _buildResolveButton(ReportListItem report) {
    final reportId = report.id;
    if (reportId == null || report.status != ReportStatus.ustlenildi) {
      return null;
    }
    return FilledButton(
      onPressed: () => _openResolve(reportId),
      style: FilledButton.styleFrom(
        backgroundColor: campusGreen,
        foregroundColor: Colors.black,
      ),
      child: const Text('Çöz'),
    );
  }

  /// Kimliği olmayan bildirim üstlenilemez; düğme gösterilmez.
  Widget? _buildAssignButton(ReportListItem report) {
    final reportId = report.id;
    if (reportId == null) return null;
    return FilledButton(
      onPressed: _assigningId == null ? () => _assign(reportId) : null,
      style: FilledButton.styleFrom(
        backgroundColor: campusAmber,
        foregroundColor: Colors.black,
      ),
      child: const Text('Üstlen'),
    );
  }

  void _selectCategory(ReportCategory? category) {
    // Açılır liste ListenableBuilder'ın dışında; seçim görünsün diye setState.
    setState(() => _category = category);
    unawaited(_pager.reset());
  }

  void _selectView(StaffReportsView view) {
    setState(() => _view = view);
    unawaited(_pager.reset());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: ReadableWidth(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Bildirimler',
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: SlidingSegments<StaffReportsView>(
                  value: _view,
                  onChanged: _selectView,
                  segments: [
                    Segment(
                      StaffReportsView.incoming,
                      'Gelen',
                      count: _counts[StaffReportsView.incoming],
                    ),
                    Segment(
                      StaffReportsView.mine,
                      'Benimkiler',
                      count: _counts[StaffReportsView.mine],
                    ),
                  ],
                ),
              ),
              _CategoryChips(selected: _category, onSelected: _selectCategory),
              Expanded(
                child: ListenableBuilder(
                  listenable: _pager,
                  builder: (context, _) => ReportListBody(
                    isLoading: _pager.isLoading,
                    loadFailed: _pager.loadFailed,
                    items: _pager.items,
                    emptyMessage: switch (_view) {
                      StaffReportsView.incoming => 'Bekleyen bildirim yok',
                      StaffReportsView.mine => 'Üstlendiğiniz bildirim yok',
                    },
                    onRefresh: _pager.reload,
                    onRetry: () => unawaited(_pager.reset()),
                    actionBuilder: switch (_view) {
                      StaffReportsView.incoming => _buildAssignButton,
                      StaffReportsView.mine => _buildResolveButton,
                    },
                    onTap: _openDetail,
                    controller: _scroll,
                    isLoadingMore: _pager.isLoadingMore,
                    loadMoreFailed: _pager.loadMoreFailed,
                    onRetryMore: () => unawaited(_pager.retryMore()),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kategori süzgeci: yatay kayan renkli seçenekler; "Tümü" süzgeci kaldırır.
class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onSelected});

  final ReportCategory? selected;
  final ValueChanged<ReportCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _chip(context, label: 'Tümü', category: null),
          for (final category in ReportCategory.values)
            _chip(context, label: categoryLabel(category), category: category),
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context, {
    required String label,
    required ReportCategory? category,
  }) {
    final color = category == null ? null : categoryColor(category);
    final isSelected = selected == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        showCheckmark: false,
        avatar: color == null
            ? null
            : Icon(Icons.circle, size: 10, color: color),
        selectedColor: color?.withValues(alpha: 0.22),
        onSelected: (_) => onSelected(category),
      ),
    );
  }
}
