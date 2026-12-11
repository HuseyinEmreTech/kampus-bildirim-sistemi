import 'dart:io';

import 'package:campus_infrastructure/campus_infrastructure.dart';
import 'package:campus_application/campus_application.dart';
import 'package:campus_domain/campus_domain.dart'
    show CampusArea, Clock, Failure, Success;
import 'package:campus_server/src/endpoint/file_endpoints.dart';
import 'package:campus_server/src/endpoint/report_creation_endpoint.dart';
import 'package:campus_server/src/endpoint/report_endpoints.dart';
import 'package:campus_server/src/endpoint/report_resolution_endpoint.dart';
import 'package:campus_server/src/service/auth_service.dart';
import 'package:campus_server/src/service/password_hasher.dart';
import 'package:campus_server/src/service/token_service.dart';
import 'package:campus_server/src/config/jwt_config.dart';
import 'package:campus_server/src/endpoint/auth_endpoints.dart';
import 'package:campus_server/src/endpoint/building_endpoints.dart';
import 'package:campus_server/src/endpoint/notification_endpoints.dart';
import 'package:campus_server/src/endpoint/user_endpoints.dart';
import 'package:campus_server/src/http/route_cascade.dart';
import 'package:campus_server/src/lifecycle/graceful_shutdown.dart';
import 'package:campus_server/src/logging/logger.dart';
import 'package:campus_server/src/middleware/audit_log_middleware.dart';
import 'package:campus_server/src/middleware/body_limit_middleware.dart';
import 'package:campus_server/src/middleware/auth_middleware.dart';
import 'package:campus_server/src/middleware/rate_limit_middleware.dart';
import 'package:campus_server/src/middleware/request_log_middleware.dart';
import 'package:campus_server/src/middleware/security_headers_middleware.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';

// CORS ayarlarını sağlayan middleware
Middleware corsHeaders() {
  return (Handler innerHandler) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok(
          '',
          headers: {
            'Access-Control-Allow-Origin': '*',
            'Access-Control-Allow-Methods':
                'GET, POST, PUT, DELETE, PATCH, OPTIONS',
            'Access-Control-Allow-Headers':
                'Origin, Content-Type, Authorization',
          },
        );
      }

      final response = await innerHandler(request);
      return response.change(
        headers: {
          'Access-Control-Allow-Origin': '*',
          'Access-Control-Allow-Methods':
              'GET, POST, PUT, DELETE, PATCH, OPTIONS',
          'Access-Control-Allow-Headers': 'Origin, Content-Type, Authorization',
        },
      );
    };
  };
}

void main() async {
  final env = Platform.environment;
  final jwtConfig = JwtConfig.fromEnvironment(env);
  final databaseUrl = env['DATABASE_URL'];
  final filesDir = env['FILES_DIR'];
  if (jwtConfig == null ||
      databaseUrl == null ||
      databaseUrl.isEmpty ||
      filesDir == null ||
      filesDir.isEmpty) {
    serverLog(
      'Sunucu açılamadı: DATABASE_URL, FILES_DIR, JWT_ACCESS_SECRET ve '
      'JWT_REFRESH_SECRET tanımlı olmalı (sırlar en az '
      '${JwtConfig.minSecretLength} karakter ve birbirinden farklı).',
    );
    exitCode = 1;
    return;
  }

  final loginRule = RateLimitRule.loginFromEnvironment(env);
  if (loginRule == null) {
    serverLog(
      'Sunucu açılamadı: ${RateLimitRule.loginLimitKey} pozitif tam sayı olmalı.',
    );
    exitCode = 1;
    return;
  }

  final campus = _campusArea(env);
  if (campus == null) {
    exitCode = 1;
    return;
  }

  final db = Database.fromUrl(databaseUrl);
  final tokens = TokenService(jwtConfig);
  final auth = AuthEndpoints(
    AuthService(
      users: UserRepositoryImpl(db),
      sessions: SessionRepositoryImpl(db),
      tokens: tokens,
      hasher: PasswordHasher(),
    ),
  );
  final users = UserEndpoints(UserRepositoryImpl(db));
  final buildings = BuildingEndpoints(BuildingRepositoryImpl(db));
  final notifications = NotificationEndpoints(NotificationRepositoryImpl(db));
  final reports = PostgresReportRepository(db);
  final photos = LocalFileStorage(Directory(filesDir));
  final reportEndpoints = ReportEndpoints(
    listReports: ListReportsUseCase(reports),
    assignReport: ReportAssignUseCase(reports),
    getReport: GetReportUseCase(reports),
  );
  final fileEndpoints = FileEndpoints(
    getReport: GetReportUseCase(reports),
    photos: photos,
  );
  final reportCreation = ReportCreationEndpoint(
    createReport: ReportCreateUseCase(reports, const SystemClock(), campus),
    photos: photos,
    buildings: BuildingRepositoryImpl(db),
  );
  final reportResolution = ReportResolutionEndpoint(
    resolveReport: ReportResolveUseCase(reports),
    photos: photos,
  );
  final protected = const Pipeline()
      .addMiddleware(authMiddleware(tokens))
      .addMiddleware(auditLog())
      .addHandler(
        routeAll([
          users.router.call,
          buildings.router.call,
          notifications.router.call,
          reportEndpoints.router.call,
          fileEndpoints.router.call,
          reportCreation.router.call,
          reportResolution.router.call,
        ]),
      );

  final health = Router()
    ..get('/health', (Request request) => Response.ok('OK'));

  final clientKey = clientIpBehind(trustedProxiesFrom(env));
  final handler = const Pipeline()
      .addMiddleware(requestLog())
      .addMiddleware(corsHeaders())
      .addMiddleware(securityHeaders())
      .addMiddleware(bodyLimit())
      .addMiddleware(rateLimit(RateLimitRule.general, keyOf: clientKey))
      .addMiddleware(
        rateLimit(loginRule, appliesTo: _isLogin, keyOf: clientKey),
      )
      .addHandler(
        Cascade().add(health.call).add(auth.router.call).add(protected).handler,
      );

  final server = await io.serve(handler, InternetAddress.anyIPv4, 8080);
  serverLog('Server listening on port ${server.port}');

  var stopping = false;
  for (final signals in shutdownSignals()) {
    signals.listen((_) async {
      if (stopping) return;
      stopping = true;
      await shutDown(server: server, closeDatabase: db.close);
      exit(0);
    });
  }
}

bool _isLogin(Request request) =>
    request.method == 'POST' && request.url.path == 'api/auth/login';

/// Gerçek saat (UTC). Bildirimin oluşturulma zamanı buradan alınır;
/// testlerde yerine sabit saat verilir.
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now().toUtc();
}

/// `CAMPUS_*` değerlerinden kampüs dikdörtgeni (Rule 06). Eksik ya da hatalıysa
/// hangi değişkenin düzeltileceğini günlüğe yazar ve `null` döner.
CampusArea? _campusArea(Map<String, String> environment) {
  switch (loadCampusBounds(environment)) {
    case CampusBoundsInvalid(:final key, :final reason):
      serverLog('Sunucu açılamadı: $key geçersiz (${reason.name}).');
      return null;
    case CampusBoundsLoaded(:final bounds):
      return switch (CampusArea.create(
        southWestLatitude: bounds.southWestLatitude,
        southWestLongitude: bounds.southWestLongitude,
        northEastLatitude: bounds.northEastLatitude,
        northEastLongitude: bounds.northEastLongitude,
      )) {
        Success(:final value) => value,
        Failure() => null,
      };
  }
}
