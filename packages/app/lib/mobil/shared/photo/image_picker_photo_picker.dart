import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'photo_picker.dart';

/// Fotoğraf en fazla bu genişlikte istenir; telefon fotoğrafı 5 MB sınırını
/// (Rule 07) aşmasın.
const _maxPhotoWidth = 1920.0;

/// JPEG sıkıştırma kalitesi (0-100).
const _photoQuality = 85;

/// Eklentinin "izin verilmedi" hata kodları (kamera ve galeri).
const _deniedCodes = {'camera_access_denied', 'photo_access_denied'};

/// `ImagePicker().pickImage` biçiminde fotoğraf alma fonksiyonu; testte
/// sahtesi verilir.
typedef PickImage = Future<XFile?> Function({
  required ImageSource source,
  double? maxWidth,
  int? imageQuality,
});

/// Kameradan ya da galeriden gerçek fotoğraf alan kaynak (`image_picker`).
///
/// Eklentinin hatası (izin yok, kamera yok) burada yakalanıp sonuç tipine
/// çevrilir; ekran istisna görmez. Testte eklenti çağrılarının sahtesi
/// verilir.
class ImagePickerPhotoPicker implements PhotoPicker, LostPhotoRecovery {
  ImagePickerPhotoPicker({
    PickImage? pickImage,
    Future<LostDataResponse> Function()? retrieveLostData,
  }) : _pickImage = pickImage ?? ImagePicker().pickImage,
       _retrieveLostData = retrieveLostData ?? _androidLostData;

  final PickImage _pickImage;
  final Future<LostDataResponse> Function() _retrieveLostData;

  @override
  Future<PickedPhoto?> recoverLostPhoto() async {
    try {
      final file = (await _retrieveLostData()).file;
      if (file == null) return null;
      return await _photoFrom(file);
    } on Exception {
      // Eklenti hatası ya da Android geçici dosyayı silmiş
      // (FileSystemException): geri konacak fotoğraf yok.
      return null;
    }
  }

  @override
  Future<PhotoPickResult> pick(PhotoSource source) async {
    try {
      final file = await _pickImage(
        source: switch (source) {
          PhotoSource.camera => ImageSource.camera,
          PhotoSource.gallery => ImageSource.gallery,
        },
        maxWidth: _maxPhotoWidth,
        imageQuality: _photoQuality,
      );
      if (file == null) return const PhotoPickCancelled();
      return PhotoPicked(await _photoFrom(file));
    } on PlatformException catch (error) {
      if (_deniedCodes.contains(error.code)) return const PhotoPickDenied();
      return const PhotoPickFailed();
    }
  }
}

/// Kaybolan fotoğraf yalnızca Android'de olur; eklenti başka platformda
/// hata verdiği için orada hiç sorulmaz.
Future<LostDataResponse> _androidLostData() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return LostDataResponse.empty();
  }
  return ImagePicker().retrieveLostData();
}

Future<PickedPhoto> _photoFrom(XFile file) async {
  final bytes = await file.readAsBytes();
  return PickedPhoto(
    bytes: bytes,
    contentType: _signatureTypeOf(bytes) ?? _contentTypeOf(file),
  );
}

const _jpegSignature = [0xFF, 0xD8, 0xFF];
const _pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

/// Dosyanın ilk baytlarından türü; sunucu da buna bakar. Eklenti PNG'yi
/// küçültürken JPEG yazıp adını .png bıraktığı için ada güvenilmez (#333).
String? _signatureTypeOf(Uint8List bytes) {
  bool startsWith(List<int> signature) =>
      bytes.length >= signature.length &&
      listEquals(bytes.sublist(0, signature.length), signature);
  if (startsWith(_jpegSignature)) return 'image/jpeg';
  if (startsWith(_pngSignature)) return 'image/png';
  return null;
}

/// İmza tanınmadıysa: platform türü verdiyse o; vermediyse dosya uzantısından. Bilinmeyen tür
/// `photoProblem` tarafından reddedilir.
String _contentTypeOf(XFile file) {
  final mimeType = file.mimeType;
  if (mimeType != null) return mimeType;
  // Telefonda ad yoldan gelir; boşsa yolun kendisine bakılır.
  final name = (file.name.isEmpty ? file.path : file.name).toLowerCase();
  if (name.endsWith('.jpg') || name.endsWith('.jpeg')) return 'image/jpeg';
  if (name.endsWith('.png')) return 'image/png';
  return 'application/octet-stream';
}
