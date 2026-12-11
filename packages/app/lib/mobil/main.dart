import 'package:flutter/material.dart';

import 'app/mobil_app.dart';
import 'features/auth/data/secure_session_store.dart';
import 'shared/location/geolocator_location_provider.dart';
import 'shared/photo/image_picker_photo_picker.dart';

/// Sunucunun adresi: `--dart-define=API_URL=https://194-62-52-90.sslip.io`.
/// Verilmezse uygulama demo verisiyle çalışır.
const apiUrl = String.fromEnvironment('API_URL');

/// Mobil uygulamanın giriş noktası (`flutter run`).
///
/// [apiUrl] yoksa demo: e-posta "gorevli" ile başlıyorsa görevli, değilse
/// öğrenci (şifre en az 6 karakter); bina listesi demo. Her iki modda
/// fotoğraf telefonun kamerasından ya da galerisinden, konum GPS'inden
/// alınır. Oturum telefonda şifreli saklanır; uygulama yeniden açılınca
/// kayıtlı oturumla devam eder.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final setup = mobilSetup(
    apiUrl: apiUrl,
    store: SecureSessionStore(),
    photoPicker: ImagePickerPhotoPicker(),
    gps: GeolocatorLocationProvider(),
  );
  await setup.auth.restore();
  runApp(MobilApp(auth: setup.auth, sources: setup.sources));
}
