import 'package:campus_domain/campus_domain.dart';
import 'package:test/test.dart';

Result<CampusArea, DomainError> _create({
  double southWestLatitude = 36.5840,
  double southWestLongitude = 36.1715,
  double northEastLatitude = 36.5900,
  double northEastLongitude = 36.1770,
}) => CampusArea.create(
  southWestLatitude: southWestLatitude,
  southWestLongitude: southWestLongitude,
  northEastLatitude: northEastLatitude,
  northEastLongitude: northEastLongitude,
);

Location _gps(double latitude, double longitude) => switch (Location.create(
  latitude: latitude,
  longitude: longitude,
  source: 'Gps',
)) {
  Success(:final value) => value,
  Failure() => throw StateError('geçersiz konum: $latitude, $longitude'),
};

void main() {
  test('create_swappedLatitude_returnsInvalidLocation', () {
    expect(
      _create(southWestLatitude: 36.5900, northEastLatitude: 36.5840),
      isA<Failure<CampusArea, DomainError>>(),
    );
  });

  test('create_swappedLongitude_returnsInvalidLocation', () {
    expect(
      _create(southWestLongitude: 36.1770, northEastLongitude: 36.1715),
      isA<Failure<CampusArea, DomainError>>(),
    );
  });

  test('contains_insideAndOnBoundary_isTrue', () {
    final area = (_create() as Success<CampusArea, DomainError>).value;

    expect(area.contains(_gps(36.5871, 36.1742)), isTrue);
    expect(area.contains(_gps(36.5840, 36.1715)), isTrue);
    expect(area.contains(_gps(36.5900, 36.1770)), isTrue);
  });

  test('contains_outsideAnyEdge_isFalse', () {
    final area = (_create() as Success<CampusArea, DomainError>).value;

    expect(area.contains(_gps(36.5839, 36.1742)), isFalse);
    expect(area.contains(_gps(36.5901, 36.1742)), isFalse);
    expect(area.contains(_gps(36.5871, 36.1714)), isFalse);
    expect(area.contains(_gps(36.5871, 36.1771)), isFalse);
  });
}
