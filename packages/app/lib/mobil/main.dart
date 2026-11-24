import 'package:flutter/material.dart';

import 'app/mobil_app.dart';
import 'demo/demo_backend.dart';
import 'features/auth/data/secure_session_store.dart';
import 'features/auth/state/auth_controller.dart';
import 'shared/location/geolocator_location_provider.dart';
import 'shared/photo/image_picker_photo_picker.dart';

/// Mobil uygulamanın giriş noktası: `flutter run -t lib/mobil/main.dart`.
///
/// Sunucu hazır olana kadar demo verisiyle çalışır; giriş için e-posta
/// "gorevli" ile başlıyorsa görevli, değilse öğrenci (şifre en az 6 karakter).
/// Fotoğraf telefonun gerçek kamerasından ya da galerisinden, konum GPS'inden
/// alınır (bina listesi demo). Oturum telefonda şifreli saklanır; uygulama
/// yeniden açılınca kayıtlı oturumla devam eder.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthController(SecureSessionStore());
  await auth.restore();
  runApp(
    MobilApp(
      auth: auth,
      sources: MobilSources.demo(
        DemoBackend(),
        photoPicker: ImagePickerPhotoPicker(),
        gps: GeolocatorLocationProvider(),
      ),
    ),
  );
}
