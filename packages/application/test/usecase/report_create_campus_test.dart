import 'package:campus_application/campus_application.dart';
import 'package:campus_domain/campus_domain.dart';
import 'package:test/test.dart';

import '../support/campus.dart';
import '../support/fake_clock.dart';
import '../support/fake_report_repository.dart';

/// Rule 06: konum kampüs dışındaysa bildirim oluşturulmaz (#164).
void main() {
  late FakeReportRepository repository;
  late ReportCreateUseCase useCase;

  setUp(() {
    repository = FakeReportRepository();
    useCase = ReportCreateUseCase(
      repository,
      FakeClock(DateTime.utc(2026, 12, 11)),
      exampleCampus,
    );
  });

  Future<Result<ReportId, AppError>> createAt(
    double latitude,
    double longitude,
  ) => useCase.execute(
    CreateReportCommand(
      reporterId: '5c98741b-64c8-49de-9e68-3d7a2f44802b',
      category: 'Ariza',
      description: 'B blok lambası yanmıyor',
      photoUrl: '/files/lamba.jpg',
      photoContentType: 'image/jpeg',
      photoSizeBytes: 812345,
      latitude: latitude,
      longitude: longitude,
      locationSource: 'Gps',
    ),
  );

  test('gpsOutsideBounds_isRejected', () async {
    // Her kenarın hemen dışı.
    for (final (latitude, longitude) in const [
      (36.5839, 36.1742),
      (36.5901, 36.1742),
      (36.5871, 36.1714),
      (36.5871, 36.1771),
    ]) {
      final result = await createAt(latitude, longitude);

      expect(
        result,
        isA<Failure<ReportId, AppError>>().having(
          (failure) => failure.error,
          'error',
          isA<OutsideCampusError>(),
        ),
        reason: '$latitude, $longitude',
      );
    }
  });

  test('gpsOnBoundary_isAccepted', () async {
    for (final (latitude, longitude) in const [
      (36.5840, 36.1715),
      (36.5900, 36.1770),
    ]) {
      expect(
        await createAt(latitude, longitude),
        isA<Success<ReportId, AppError>>(),
        reason: '$latitude, $longitude',
      );
    }
  });

  test('gpsInsideBounds_isAccepted', () async {
    expect(
      await createAt(36.5871, 36.1742),
      isA<Success<ReportId, AppError>>(),
    );
  });

  test('gpsAtDemoLocation_isAccepted', () async {
    // Demo verisindeki kütüphane noktası. Sunumun yapılacağı sınıfın gerçek
    // koordinatı henüz doğrulanmadı (00-index, "Kampüs sınırı").
    expect(
      await createAt(36.5878, 36.1750),
      isA<Success<ReportId, AppError>>(),
    );
  });
}
