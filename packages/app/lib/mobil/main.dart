import 'package:flutter/material.dart';

import 'app/missing_server_app.dart';
import 'app/mobil_app.dart';
import 'features/auth/data/secure_session_store.dart';
import 'shared/location/geolocator_location_provider.dart';
import 'shared/photo/image_picker_photo_picker.dart';

/// Sunucunun adresi: `--dart-define=API_URL=https://194-62-52-90.sslip.io`.
/// Verilmezse uygulama yalnızca bunu söyleyen bir ekran açar.
const apiUrl = String.fromEnvironment('API_URL');

/// Mobil uygulamanın giriş noktası (`flutter run`). Bütün veri sunucudan
/// gelir; fotoğraf telefonun kamerasından ya da galerisinden, konum GPS'inden
/// alınır. Oturum telefonda şifreli saklanır.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final setup = mobilSetup(
    apiUrl: apiUrl,
    store: SecureSessionStore(),
    photoPicker: ImagePickerPhotoPicker(),
    gps: GeolocatorLocationProvider(),
  );
  if (setup == null) {
    runApp(const MissingServerApp());
    return;
  }
  await setup.auth.restore();
  runApp(MobilApp(auth: setup.auth, sources: setup.sources));
}
