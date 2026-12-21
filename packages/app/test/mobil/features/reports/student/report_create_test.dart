import 'dart:convert';

import 'package:campus_app/mobil/features/reports/data/new_report.dart';
import 'package:campus_app/mobil/features/reports/data/report_creator.dart';
import 'package:campus_app/mobil/features/reports/data/report_list_item.dart';
import 'package:campus_app/mobil/features/reports/presentation/student/report_create_screen.dart';
import 'package:campus_app/mobil/shared/location/location_source.dart';
import 'package:campus_app/mobil/shared/photo/photo_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Verilen sonucu döndüren ve gelen bildirimleri saklayan sahte kaynak.
class FakeReportCreator implements ReportCreator {
  FakeReportCreator(this.result);

  final ReportCreateResult result;
  final received = <NewReport>[];

  @override
  Future<ReportCreateResult> create(NewReport report) async {
    received.add(report);
    return result;
  }
}

/// Sonuçları sırayla veren sahte kaynak (art arda iki ret için).
class SequenceReportCreator implements ReportCreator {
  SequenceReportCreator(this.results);

  final List<ReportCreateResult> results;
  final received = <NewReport>[];

  @override
  Future<ReportCreateResult> create(NewReport report) async {
    received.add(report);
    return results.removeAt(0);
  }
}

final tinyPng = PickedPhoto(
  bytes: base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  ),
  contentType: 'image/png',
);

class FakePicker implements PhotoPicker {
  @override
  Future<PhotoPickResult> pick(PhotoSource source) async =>
      PhotoPicked(tinyPng);
}

/// Android'in kapattığı uygulamadan kalan fotoğrafı veren sahte seçici.
class LostPhotoPicker implements PhotoPicker, LostPhotoRecovery {
  @override
  Future<PhotoPickResult> pick(PhotoSource source) async =>
      const PhotoPickCancelled();

  @override
  Future<PickedPhoto?> recoverLostPhoto() async => tinyPng;
}

class FakeGps implements LocationProvider {
  @override
  Future<GpsResult> current() async =>
      const GpsFix(latitude: 36.5871, longitude: 36.1742);
}

class FakeBuildings implements BuildingsSource {
  @override
  Future<BuildingsResult> fetch() async => const BuildingsLoaded([]);
}

/// Ekranı bir önceki sayfadan açar; böylece kapanınca geri dönüş görülebilir.
Future<void> openScreen(
  WidgetTester tester,
  ReportCreator creator, {
  PhotoPicker? picker,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<bool>(
                builder: (_) => ReportCreateScreen(
                  sources: ReportCreateSources(
                    creator: creator,
                    photoPicker: picker ?? FakePicker(),
                    gps: FakeGps(),
                    buildings: FakeBuildings(),
                  ),
                ),
              ),
            ),
            child: const Text('Aç'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Aç'));
  await tester.pumpAndSettle();
}

const validDescription = 'Koridor lambası yanmıyor';

/// Ekranın altında kalabilecek bir öğeye kaydırıp dokunur.
Future<void> tapVisible(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

Future<void> fillForm(
  WidgetTester tester,
  String description, {
  bool withPhoto = true,
  bool withLocation = true,
}) async {
  await tester.tap(find.text('Temizlik'));
  await tester.enterText(field('Açıklama'), description);
  await tester.enterText(field('Yer tarifi'), 'B Blok 2. kat');
  if (withPhoto) await tapVisible(tester, 'Fotoğraf çek');
  if (withLocation) await tapVisible(tester, 'Konumumu al');
}

Future<void> submit(WidgetTester tester) => tapVisible(tester, 'Gönder');

void main() {
  testWidgets('photoSection_warnsNotToIncludePeople', (tester) async {
    await openScreen(tester, FakeReportCreator(const ReportCreated()));

    await tester.ensureVisible(find.text('Fotoğraf çek'));

    expect(find.text('Fotoğrafta kişi olmasın.'), findsOneWidget);
  });

  testWidgets('showsValidationError_whenCategoryMissing', (tester) async {
    final creator = FakeReportCreator(const ReportCreated());
    await openScreen(tester, creator);

    await tester.enterText(field('Açıklama'), validDescription);
    await submit(tester);

    expect(find.text('Kategori seçin'), findsOneWidget);
    expect(creator.received, isEmpty);
  });

  testWidgets('showsValidationError_whenDescriptionTooShort', (tester) async {
    final creator = FakeReportCreator(const ReportCreated());
    await openScreen(tester, creator);

    await fillForm(tester, 'abc');
    await submit(tester);

    expect(find.text('Açıklama en az 5 karakter olmalı'), findsOneWidget);
    expect(creator.received, isEmpty);
  });

  testWidgets('submits_withoutPlace_becausePlaceIsOptional', (tester) async {
    // Arrange
    final creator = FakeReportCreator(const ReportCreated());
    await openScreen(tester, creator);
    await fillForm(tester, validDescription);
    await tester.enterText(field('Yer tarifi'), '');

    // Act
    await submit(tester);

    // Assert: domain'de place isteğe bağlı; boşsa null gönderilir.
    expect(creator.received.single.place, isNull);
  });

  testWidgets('placeField_limitsTo100Characters', (tester) async {
    // Arrange
    await openScreen(tester, FakeReportCreator(const ReportCreated()));

    // Act
    await tester.enterText(
      field('Yer tarifi'),
      'a' * (reportPlaceMaxLength + 20),
    );

    // Assert
    final input = tester.widget<TextField>(
      find.descendant(
        of: field('Yer tarifi'),
        matching: find.byType(TextField),
      ),
    );
    expect(input.controller!.text.length, reportPlaceMaxLength);
  });

  testWidgets('submitsSuccessfully_withValidData', (tester) async {
    final creator = FakeReportCreator(const ReportCreated());
    await openScreen(tester, creator);

    await fillForm(tester, validDescription);
    await submit(tester);

    expect(creator.received.single.category, ReportCategory.temizlik);
    expect(creator.received.single.description, validDescription);
    expect(creator.received.single.photo, same(tinyPng));
    expect(creator.received.single.place, 'B Blok 2. kat');
    expect(creator.received.single.location, isA<GpsChoice>());
    expect(find.byType(ReportCreateScreen), findsNothing);
    expect(find.text('Bildirim oluşturuldu'), findsOneWidget);
  });

  testWidgets('create_shows400And413Message_andKeepsForm', (tester) async {
    // Arrange: sunucu önce 400, sonra 413 ile reddeder.
    final creator = SequenceReportCreator([
      const ReportRejected('Açıklama en az 5 karakter olmalı.'),
      const ReportRejected('Fotoğraf en fazla 5 MB olabilir.'),
    ]);
    await openScreen(tester, creator);
    await fillForm(tester, validDescription);

    // Act / Assert: her ret mesajı görünür, form ve yazılanlar korunur.
    await submit(tester);
    expect(find.text('Açıklama en az 5 karakter olmalı.'), findsOneWidget);
    await submit(tester);
    expect(find.text('Fotoğraf en fazla 5 MB olabilir.'), findsOneWidget);
    expect(find.byType(ReportCreateScreen), findsOneWidget);
    expect(find.text(validDescription), findsOneWidget);
  });

  testWidgets('create_clearsServerError_whenFormChanges', (tester) async {
    // Arrange: sunucu fotoğrafı reddeder.
    final creator = FakeReportCreator(
      const ReportRejected('Fotoğraf yalnızca JPEG veya PNG olabilir.'),
    );
    await openScreen(tester, creator);
    await fillForm(tester, validDescription);
    await submit(tester);
    expect(find.text('Fotoğraf yalnızca JPEG veya PNG olabilir.'), findsOne);

    // Act: kullanıcı fotoğrafı kaldırır.
    await tapVisible(tester, 'Kaldır');

    // Assert: eski sunucu hatası ekranda kalmaz.
    expect(
      find.text('Fotoğraf yalnızca JPEG veya PNG olabilir.'),
      findsNothing,
    );
  });

  testWidgets('showsValidationError_whenPhotoMissing', (tester) async {
    final creator = FakeReportCreator(const ReportCreated());
    await openScreen(tester, creator);

    await fillForm(tester, validDescription, withPhoto: false);
    await submit(tester);

    expect(find.text('Fotoğraf ekleyin'), findsOneWidget);
    expect(creator.received, isEmpty);
  });

  testWidgets('errors_clear_whenFieldsFixed_afterFailedSubmit', (tester) async {
    // Arrange: boş formla gönderilince uyarılar çıkar.
    await openScreen(tester, FakeReportCreator(const ReportCreated()));
    await submit(tester);
    expect(find.text('Açıklama en az 5 karakter olmalı'), findsOneWidget);
    expect(find.text('Fotoğraf ekleyin'), findsOneWidget);
    expect(find.text('Kategori seçin'), findsOneWidget);

    // Act: alanlar düzeltilir, yeniden gönderilmez.
    await tester.tap(find.text('Temizlik'));
    await tester.enterText(field('Açıklama'), validDescription);
    await tapVisible(tester, 'Fotoğraf çek');
    await tapVisible(tester, 'Konumumu al');

    // Assert: uyarılar hemen kalkar.
    expect(find.text('Açıklama en az 5 karakter olmalı'), findsNothing);
    expect(find.text('Fotoğraf ekleyin'), findsNothing);
    expect(find.text('Kategori seçin'), findsNothing);
    expect(find.textContaining('Konum seçin'), findsNothing);
  });

  testWidgets('createScreen_requiresLocation', (tester) async {
    final creator = FakeReportCreator(const ReportCreated());
    await openScreen(tester, creator);

    await fillForm(tester, validDescription, withLocation: false);
    await submit(tester);

    expect(
      find.text('Konum seçin: konumunuzu alın ya da bina seçin'),
      findsOneWidget,
    );
    expect(creator.received, isEmpty);
  });

  testWidgets('createScreen_restoresLostPhoto', (tester) async {
    // Arrange / Act: önceki çekimden kalan fotoğraf var, oluşturma açılır.
    await openScreen(
      tester,
      FakeReportCreator(const ReportCreated()),
      picker: LostPhotoPicker(),
    );

    // Assert: yalnızca oluşturmada geri konur ve kullanıcıya söylenir.
    expect(find.text('Önceki çekimden kalan fotoğraf eklendi'), findsOneWidget);
  });
}
