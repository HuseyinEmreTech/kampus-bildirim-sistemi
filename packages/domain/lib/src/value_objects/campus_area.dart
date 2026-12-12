import '../core/domain_error.dart';
import '../core/result.dart';
import 'location.dart';

/// Kampüs dikdörtgeni: güneybatı ve kuzeydoğu köşeleri (Rule 06).
final class CampusArea {
  const CampusArea._({
    required this.southWestLatitude,
    required this.southWestLongitude,
    required this.northEastLatitude,
    required this.northEastLongitude,
  });

  final double southWestLatitude;
  final double southWestLongitude;
  final double northEastLatitude;
  final double northEastLongitude;

  /// Köşeler yer değiştirmişse dikdörtgen boş kalır ve her konum reddedilirdi;
  /// bu yüzden güneybatı, kuzeydoğudan küçük olmak zorunda.
  static Result<CampusArea, DomainError> create({
    required double southWestLatitude,
    required double southWestLongitude,
    required double northEastLatitude,
    required double northEastLongitude,
  }) {
    if (!(southWestLatitude < northEastLatitude) ||
        !(southWestLongitude < northEastLongitude)) {
      return const Failure(InvalidLocation('kampüs sınırı köşeleri hatalı'));
    }
    return Success(
      CampusArea._(
        southWestLatitude: southWestLatitude,
        southWestLongitude: southWestLongitude,
        northEastLatitude: northEastLatitude,
        northEastLongitude: northEastLongitude,
      ),
    );
  }

  /// Sınırın üstündeki konum kampüsün içindedir.
  bool contains(Location location) =>
      location.latitude >= southWestLatitude &&
      location.latitude <= northEastLatitude &&
      location.longitude >= southWestLongitude &&
      location.longitude <= northEastLongitude;
}
