/// PORT verilmezse kullanılan sunucu portu. Sıfır, işletim sistemine seçtirir.
const defaultServerPort = 8080;
const maxServerPort = 65535;

/// Geçersiz yapılandırmada null; sunucu bu durumda dinlemeye başlamaz.
int? serverPortFromEnvironment(Map<String, String> env) {
  final port = int.tryParse(env['PORT'] ?? '$defaultServerPort');
  if (port == null || port < 0 || port > maxServerPort) return null;
  return port;
}
