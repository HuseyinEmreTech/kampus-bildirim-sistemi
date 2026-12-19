import 'dart:convert';

import 'package:campus_app/mobil/features/reports/data/report_assigner.dart';
import 'package:campus_app/mobil/features/reports/data/report_list_item.dart';
import 'package:campus_app/mobil/features/reports/data/report_resolver.dart';
import 'package:campus_app/mobil/features/reports/data/reports_source.dart';
import 'package:campus_app/mobil/features/reports/data/staff_reports_source.dart';
import 'package:campus_app/mobil/shared/photo/photo_picker.dart';

// Görevli ekranlarının testlerinde ortak kullanılan sahte sınıflar.

/// Her sekme için sırayla verilen sonuçları döndüren ve istekleri kaydeden sahte kaynak.
class FakeStaffReportsSource implements StaffReportsSource {
  FakeStaffReportsSource(this.results);

  final Map<StaffReportsView, List<ReportsPageResult>> results;

  /// İstenen sekme ve kategori (`null`: tüm kategoriler).
  final requested = <(StaffReportsView, ReportCategory?)>[];

  /// İstenen sayfaların başlangıç sırası.
  final offsets = <int>[];

  @override
  Future<ReportsPageResult> fetchPage(
    StaffReportsView view, {
    ReportCategory? category,
    required int offset,
    required int limit,
  }) async {
    requested.add((view, category));
    offsets.add(offset);
    return results[view]!.removeAt(0);
  }
}

/// Verilen sonucu döndüren ve üstlenilen bildirimleri kaydeden sahte kaynak.
class FakeReportAssigner implements ReportAssigner {
  FakeReportAssigner([this.result = const ReportAssigned()]);

  final ReportAssignResult result;
  final assignedIds = <String>[];

  @override
  Future<ReportAssignResult> assign(String reportId) async {
    assignedIds.add(reportId);
    return result;
  }
}

/// Bu testlerde çözme ekranı yalnızca açılıyor; gönderim kendi testinde.
class UnusedResolver implements ReportResolver {
  @override
  Future<ReportResolveResult> resolve({
    required String reportId,
    required PickedPhoto photo,
    String? note,
  }) async => const ReportResolveFailed();
}

/// Her çözme isteğini kabul eden sahte kaynak.
class AcceptingResolver implements ReportResolver {
  @override
  Future<ReportResolveResult> resolve({
    required String reportId,
    required PickedPhoto photo,
    String? note,
  }) async => const ReportResolved();
}

/// Her seferinde 1x1 PNG veren sahte seçici.
class PngPicker implements PhotoPicker {
  @override
  Future<PhotoPickResult> pick(PhotoSource source) async => PhotoPicked(
    PickedPhoto(
      bytes: base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
      ),
      contentType: 'image/png',
    ),
  );
}

/// Hiç seçim yapmayan sahte seçici.
class UnusedPicker implements PhotoPicker {
  @override
  Future<PhotoPickResult> pick(PhotoSource source) async =>
      const PhotoPickCancelled();
}
