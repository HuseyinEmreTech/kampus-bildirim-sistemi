import 'package:campus_domain/campus_domain.dart';

import '../core/app_error.dart';
import '../core/error_mapper.dart';
import '../dto/create_report_command.dart';
import '../repository/report_repository.dart';

final class ReportCreateUseCase {
  ReportCreateUseCase(this._repository, this._clock, this._campus);

  final ReportRepository _repository;
  final Clock _clock;
  final CampusArea _campus;

  Future<Result<ReportId, AppError>> execute(
    CreateReportCommand command,
  ) async {
    final reportResult = Report.create(
      ReportDraft(
        reporterId: command.reporterId,
        category: command.category,
        description: command.description,
        photoUrl: command.photoUrl,
        photoContentType: command.photoContentType,
        photoSizeBytes: command.photoSizeBytes,
        latitude: command.latitude,
        longitude: command.longitude,
        locationSource: command.locationSource,
        place: command.place,
        buildingId: command.buildingId,
        createdAt: _clock.now(),
        id: command.reportId,
      ),
    );

    return switch (reportResult) {
      Success(value: final report) when !_campus.contains(report.location) =>
        const Failure(OutsideCampusError()),
      Success(value: final report) => await _repository.create(report),
      Failure(error: final error) => Failure(mapDomainError(error)),
    };
  }
}
