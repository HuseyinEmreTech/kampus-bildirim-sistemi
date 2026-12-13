import 'package:campus_domain/campus_domain.dart';

/// `.env.example`'daki örnek dikdörtgen.
final CampusArea exampleCampus = switch (CampusArea.create(
  southWestLatitude: 36.5840,
  southWestLongitude: 36.1715,
  northEastLatitude: 36.5900,
  northEastLongitude: 36.1770,
)) {
  Success(:final value) => value,
  Failure() => throw StateError('örnek kampüs sınırı geçersiz'),
};
