import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../shared/photo/photo_picker.dart';
import '../../data/report_assigner.dart';
import '../../data/report_list_item.dart';
import '../../data/report_resolver.dart';
import '../../data/staff_reports_source.dart';
import '../../state/report_pager.dart';
import '../student/widgets/report_card.dart';
import '../widgets/report_list_body.dart';
import 'resolve_screen.dart';
import 'staff_report_actions.dart';

const _filterPadding = EdgeInsets.fromLTRB(12, 8, 12, 4);
const _filterGap = 12.0;
const _categoryFieldPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 4);

/// Karttaki düğme tema varsayılanı gibi tüm satırı kaplamaz.
final _cardButtonStyle = FilledButton.styleFrom(
  minimumSize: const Size(96, 44),
);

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

  /// [reportId] kimlikli bildirimi üstlenir, sonucu söyler ve listeyi
  /// yeniler.
  Future<void> _assign(String reportId) async {
    setState(() => _assigningId = reportId);
    final result = await widget.assigner.assign(reportId);
    if (!mounted) return;

    setState(() => _assigningId = null);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(assignResultMessage(result))));
    if (result is ReportAssignFailed) return;
    await _pager.reload();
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
    return FilledButton.tonal(
      style: _cardButtonStyle,
      onPressed: () => _openResolve(reportId),
      child: const Text('Çöz'),
    );
  }

  /// Kimliği olmayan bildirim üstlenilemez; düğme gösterilmez.
  Widget? _buildAssignButton(ReportListItem report) {
    final reportId = report.id;
    if (reportId == null) return null;
    return FilledButton.tonal(
      style: _cardButtonStyle,
      onPressed: _assigningId == null ? () => _assign(reportId) : null,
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

  /// "Kategori" başlıklı açılır liste. `isExpanded`: dar ekranda büyük
  /// yazıyla seçenek metni taşmasın.
  Widget _buildCategoryFilter() {
    return InputDecorator(
      decoration: const InputDecoration(
        labelText: 'Kategori',
        contentPadding: _categoryFieldPadding,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ReportCategory?>(
          value: _category,
          isExpanded: true,
          onChanged: _selectCategory,
          items: [
            const DropdownMenuItem(child: Text('Tüm kategoriler')),
            for (final category in ReportCategory.values)
              DropdownMenuItem(
                value: category,
                child: Text(reportCategoryLabel(category)),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bildirimler')),
      body: Column(
        children: [
          Padding(
            padding: _filterPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<StaffReportsView>(
                  segments: const [
                    ButtonSegment(
                      value: StaffReportsView.incoming,
                      label: Text('Gelen'),
                    ),
                    ButtonSegment(
                      value: StaffReportsView.mine,
                      label: Text('Benimkiler'),
                    ),
                  ],
                  selected: {_view},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) =>
                      _selectView(selection.first),
                ),
                const SizedBox(height: _filterGap),
                _buildCategoryFilter(),
              ],
            ),
          ),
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
    );
  }
}
