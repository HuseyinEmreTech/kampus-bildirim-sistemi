import 'package:shelf/shelf.dart';

/// Virgülle ayrılmış tam origin listesi. Eksik ayar hiçbir kaynağa izin vermez.
/// Joker, yol, sorgu ve kullanıcı bilgisi içeren değerler başlangıçta reddedilir.
Set<String>? corsOriginsFromEnvironment(Map<String, String> env) {
  final raw = env['CORS_ORIGINS'];
  if (raw == null || raw.trim().isEmpty) return const {};
  final origins = <String>{};
  for (final part in raw.split(',')) {
    final origin = part.trim();
    final uri = Uri.tryParse(origin);
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.path.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        origin.contains('*')) {
      return null;
    }
    origins.add(origin);
  }
  return origins;
}

/// Yalnızca izin listesindeki Origin yanıt başlığı alır; CORS yetkilendirme değildir.
Middleware corsHeaders({Set<String> allowedOrigins = const {}}) =>
    (Handler inner) {
      return (Request request) async {
        final response = request.method == 'OPTIONS'
            ? Response(204)
            : await inner(request);
        final vary = response.headers['vary'];
        final origin = request.headers['origin'];
        return response.change(
          headers: {
            'vary': vary == null ? 'Origin' : '$vary, Origin',
            'access-control-allow-origin': allowedOrigins.contains(origin)
                ? origin
                : null,
            if (allowedOrigins.contains(origin)) ...{
              'access-control-allow-methods':
                  'GET, POST, PUT, DELETE, PATCH, OPTIONS',
              'access-control-allow-headers':
                  'Origin, Content-Type, Authorization',
            },
          },
        );
      };
    };
