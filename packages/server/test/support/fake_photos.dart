import 'package:campus_infrastructure/campus_infrastructure.dart';

/// Diske yazmayan sahte fotoğraf deposu. Gelen baytları sayar, [nextReject]
/// doluysa o nedenle reddeder; silinen adresleri [deleted]'da tutar.
/// Kaydedilenler ve [files]'a elle konanlar [openRead] ile okunur (adres -> baytlar).
class FakePhotos implements LocalFileStorage {
  PhotoError? nextReject;
  final saved = <String>[];
  final deleted = <String>[];
  final files = <String, List<int>>{};

  @override
  int get maxSizeBytes => maxPhotoSizeBytes;

  @override
  int get maxPixels => maxPhotoPixels;

  @override
  Future<SavePhotoResult> save(
    String reportId,
    Stream<List<int>> bytes,
    String contentType,
  ) async {
    final data = await bytes.expand((chunk) => chunk).toList();
    final reject = nextReject;
    if (reject != null) return PhotoRejected(reject);
    final url = '/files/$reportId/foto-${saved.length + 1}.jpg';
    saved.add(url);
    files[url] = data;
    return PhotoSaved((
      url: url,
      contentType: contentType,
      sizeBytes: data.length,
    ));
  }

  @override
  Future<bool> delete(String url) async {
    deleted.add(url);
    return true;
  }

  @override
  Future<Stream<List<int>>?> openRead(String url) async {
    final bytes = files[url];
    return bytes == null ? null : Stream.value(bytes);
  }
}
