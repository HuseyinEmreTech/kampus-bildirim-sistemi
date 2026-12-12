import 'package:campus_application/campus_application.dart';
import 'package:campus_domain/campus_domain.dart';
import 'package:test/test.dart';

import '../support/campus.dart';
import '../support/fake_clock.dart';
import '../support/fake_report_repository.dart';

void main() {
  late FakeReportRepository repository;
  late FakeClock clock;
  late ReportCreateUseCase useCase;

  setUp(() {
    repository = FakeReportRepository();
    clock = FakeClock(DateTime.utc(2026, 10, 12, 10, 0, 0));
    useCase = ReportCreateUseCase(repository, clock, exampleCampus);
  });

  test('execute_validCommand_returnsReportIdAndSavesReport', () async {
    final command = CreateReportCommand(
      reporterId: '5c98741b-64c8-49de-9e68-3d7a2f44802b',
      category: 'Ariza',
      description: 'B blok lambası yanmıyor',
      photoUrl: '/files/lamba.jpg',
      photoContentType: 'image/jpeg',
      photoSizeBytes: 812345,
      latitude: 36.5871,
      longitude: 36.1742,
      locationSource: 'Gps',
      place: 'B Blok 2. kat',
    );

    final result = await useCase.execute(command);

    expect(result, isA<Success<ReportId, AppError>>());
    final reportId = (result as Success<ReportId, AppError>).value;
    expect(reportId.value, isNotEmpty);

    final found = await repository.findById(reportId);
    expect(found, isA<Success<Report?, AppError>>());
    final report = (found as Success<Report?, AppError>).value;
    expect(report, isNotNull);
    expect(report!.status, ReportStatus.yeni);
    expect(report.reporterId.value, command.reporterId);
  });

  // #209: hata hangi alanda olduğunu söylesin (API'de `details`).
  test('execute_invalidCategory_returnsValidationErrorOnCategory', () async {
    final result = await useCase.execute(_command(category: 'Yok'));

    final error = (result as Failure<ReportId, AppError>).error;
    expect(error, isA<ValidationError>());
    expect((error as ValidationError).field, 'category');
  });

  test('execute_placeOver100_returnsValidationErrorOnPlace', () async {
    final result = await useCase.execute(_command(place: 'a' * 101));

    final error = (result as Failure<ReportId, AppError>).error;
    expect(error, isA<ValidationError>());
    expect((error as ValidationError).field, 'place');
  });

  // #304: sunucu fotoğrafı bildirimin kimliğiyle klasörler; kayıt aynı
  // kimlikle yapılmazsa /files/<kimlik>/<ad> bildirimi bulamaz.
  test('execute_withReportId_savesReportUnderThatId', () async {
    final id = ReportId.generate();

    final result = await useCase.execute(_command(reportId: id));

    expect((result as Success<ReportId, AppError>).value.value, id.value);
    final found = await repository.findById(id);
    expect((found as Success<Report?, AppError>).value, isNotNull);
  });

  test('execute_descriptionTooShort_returnsValidationError', () async {
    final command = CreateReportCommand(
      reporterId: '5c98741b-64c8-49de-9e68-3d7a2f44802b',
      category: 'Ariza',
      description: 'Kısa',
      photoUrl: '/files/lamba.jpg',
      photoContentType: 'image/jpeg',
      photoSizeBytes: 812345,
      latitude: 36.5871,
      longitude: 36.1742,
      locationSource: 'Gps',
    );

    final result = await useCase.execute(command);

    expect(result, isA<Failure<ReportId, AppError>>());
    final error = (result as Failure<ReportId, AppError>).error;
    expect(error, isA<ValidationError>());
  });

  test('execute_invalidPhoto_returnsValidationError', () async {
    final command = CreateReportCommand(
      reporterId: '5c98741b-64c8-49de-9e68-3d7a2f44802b',
      category: 'Ariza',
      description: 'B blok lambası yanmıyor',
      photoUrl: '/files/lamba.jpg',
      photoContentType: 'image/gif',
      photoSizeBytes: 812345,
      latitude: 36.5871,
      longitude: 36.1742,
      locationSource: 'Gps',
    );

    final result = await useCase.execute(command);

    expect(result, isA<Failure<ReportId, AppError>>());
    expect(
      (result as Failure<ReportId, AppError>).error,
      isA<ValidationError>(),
    );
  });
}

CreateReportCommand _command({
  String category = 'Ariza',
  String? place,
  ReportId? reportId,
}) => CreateReportCommand(
  reporterId: '5c98741b-64c8-49de-9e68-3d7a2f44802b',
  category: category,
  description: 'B blok lambası yanmıyor',
  photoUrl: '/files/lamba.jpg',
  photoContentType: 'image/jpeg',
  photoSizeBytes: 812345,
  latitude: 36.5871,
  longitude: 36.1742,
  locationSource: 'Gps',
  place: place,
  reportId: reportId,
);
