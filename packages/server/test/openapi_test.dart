import 'dart:io';

import 'package:campus_contracts/campus_contracts.dart';
import 'package:test/test.dart';

/// Router'lardaki her yol `openapi.yaml`'da belgelenmiş mi (#220).
///
/// Yollar uç dosyalarının kaynağından okunur; böylece yeni bir uç eklenip
/// belgeye yazılmazsa test kırılır (05-api-design: uç eklenince
/// `openapi.yaml` aynı PR'da güncellenir).
void main() {
  test('openapi_listsEveryRoute', () {
    final routes = _routesInSource();
    final documented = _operationsInSpec(
      File('openapi.yaml').readAsStringSync(),
    );

    expect(routes, isNotEmpty, reason: 'uç dosyalarında yol bulunamadı');
    expect(
      routes.difference(documented),
      isEmpty,
      reason: "openapi.yaml'da olmayan yollar",
    );
  });

  // Yol eşlemesi parametre ve yanıt eksikliğini görmez; bu ikisi #160 ve #231
  // ile davranışa eklendi.
  test('openapi_reportLists_documentBuildingIdFilter', () {
    for (final path in ['/api/reports', '/api/me/reports']) {
      expect(
        _operationBlock(path, 'get'),
        contains('name: buildingId'),
        reason: 'GET $path',
      );
    }
  });

  test('openapi_photoUploads_document408', () {
    for (final (path, method) in [
      ('/api/reports', 'post'),
      ('/api/reports/{id}/resolution', 'put'),
    ]) {
      expect(
        _operationBlock(path, method),
        allOf(contains("'408':"), contains('REQUEST_TIMEOUT')),
        reason: '${method.toUpperCase()} $path',
      );
    }
  });

  // Sözleşme DTO'ları (campus_contracts) ile openapi.yaml aynı alanları
  // tanımlamalı (#305): biri değişip öteki değişmezse test kırılır.
  test('openapi_schemas_matchContractsDtos', () {
    final authUser = AuthUserDto(
      userId: 'u1',
      fullName: 'Ayşe Yılmaz',
      role: 'Student',
    );
    final listItem = ReportListItemDto(
      reportId: 'r1',
      category: 'Ariza',
      description: 'Koridor lambası yanmıyor',
      status: 'Yeni',
      place: 'B blok',
      buildingName: null,
      photoUrl: '/files/r1/foto.jpg',
      assigneeId: null,
      createdAt: DateTime.utc(2026, 10, 15),
    );
    final detail = ReportDetailDto(
      reportId: 'r1',
      category: 'Ariza',
      description: 'Koridor lambası yanmıyor',
      status: 'Cozuldu',
      place: null,
      buildingName: 'B Blok',
      photoUrl: '/files/r1/foto.jpg',
      createdAt: DateTime.utc(2026, 10, 15),
      history: [
        StatusChangeDto(
          status: 'Yeni',
          changedAt: DateTime.utc(2026, 10, 15),
          note: null,
        ),
      ],
      resolutionPhotoUrl: '/files/r1/sonuc.jpg',
      resolutionNote: null,
    );
    final notification = NotificationDto(
      notificationId: 'n1',
      reportId: 'r1',
      type: 'ReportResolved',
      message: 'Bildiriminiz çözüldü',
      createdAt: DateTime.utc(2026, 10, 15),
      readAt: null,
    );
    final building = BuildingDto(
      buildingId: 'b1',
      name: 'B Blok',
      latitude: 36.0,
      longitude: 36.0,
    );
    final error = ApiErrorDto(
      error: const ApiErrorDetailDto(
        code: 'NOT_FOUND',
        message: 'Yok',
        details: null,
      ),
    );

    final expected = <String, Set<String>>{
      'AuthUser': authUser.toJson().keys.toSet(),
      'AuthResponse': AuthResponseDto(
        accessToken: 'a',
        refreshToken: 'r',
        user: authUser,
      ).toJson().keys.toSet(),
      'ReportSummary': listItem.toJson().keys.toSet(),
      'ReportDetail': detail.toJson().keys.toSet(),
      'Notification': notification.toJson().keys.toSet(),
      'Building': building.toJson().keys.toSet(),
      'Error': error.toJson().keys.toSet(),
    };

    for (final MapEntry(key: schema, value: fields) in expected.entries) {
      expect(
        _schemaProperties(schema),
        unorderedEquals(fields),
        reason: '$schema şeması DTO alanlarıyla uyuşmuyor',
      );
    }
  });
}

/// `openapi.yaml`'daki bir şemanın üst düzey `properties` adları.
Set<String> _schemaProperties(String schema) {
  final lines = File('openapi.yaml').readAsLinesSync();
  final start = lines.indexOf('    $schema:');
  expect(start, isNot(-1), reason: '$schema şeması openapi.yaml\'da yok');
  final properties = <String>{};
  var inProperties = false;
  for (var i = start + 1; i < lines.length; i++) {
    final line = lines[i];
    if (line.trim().isEmpty || line.trimLeft().startsWith('#')) continue;
    final indent = line.length - line.trimLeft().length;
    if (indent <= 4) break;
    if (indent == 6) {
      inProperties = line.trim() == 'properties:';
      continue;
    }
    if (inProperties && indent == 8) {
      final match = RegExp(r'^(\w+):').firstMatch(line.trim());
      if (match != null) properties.add(match.group(1)!);
    }
  }
  return properties;
}

/// `openapi.yaml`'da bir yolun tek bir metoduna ait satırlar.
String _operationBlock(String path, String method) {
  final block = <String>[];
  String? currentPath;
  String? currentMethod;
  for (final line in File('openapi.yaml').readAsLinesSync()) {
    final pathMatch = _specPath.firstMatch(line.trimRight());
    if (pathMatch != null) {
      currentPath = pathMatch.group(1);
      currentMethod = null;
      continue;
    }
    if (_topLevelKey.hasMatch(line)) currentPath = null;
    currentMethod =
        _specMethod.firstMatch(line.trimRight())?.group(1) ?? currentMethod;
    if (currentPath == path && currentMethod == method) block.add(line);
  }
  return block.join('\n');
}

/// Router tanımı: `..get('/api/...'` ya da satır kırılmış `..post(\n '/api/...'`.
final _routePattern = RegExp(r"\.\.(get|post|put|patch|delete)\(\s*'(/[^']*)'");

/// shelf_router'ın `<id>` biçimi OpenAPI'de `{id}` olarak yazılır.
final _routeParameter = RegExp(r'<(\w+)>');

Set<String> _routesInSource() {
  final sources = [
    ...Directory('lib/src/endpoint')
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart')),
    File('bin/server.dart'),
  ];
  return {
    for (final source in sources)
      for (final match in _routePattern.allMatches(source.readAsStringSync()))
        _operation(
          match.group(1)!,
          match
              .group(2)!
              .replaceAllMapped(
                _routeParameter,
                (parameter) => '{${parameter.group(1)}}',
              ),
        ),
  };
}

final _specPath = RegExp(r'^  (/\S*):\s*$');
final _specMethod = RegExp(r'^    (get|post|put|patch|delete):\s*$');
final _topLevelKey = RegExp(r'^\S');

/// `paths:` altındaki her yol ve metodu, yaml paketi eklemeden satır satır okur.
Set<String> _operationsInSpec(String spec) {
  final operations = <String>{};
  String? currentPath;
  for (final line in spec.split('\n').map((line) => line.trimRight())) {
    final path = _specPath.firstMatch(line);
    if (path != null) {
      currentPath = path.group(1);
      continue;
    }
    if (_topLevelKey.hasMatch(line)) {
      currentPath = null;
      continue;
    }
    final method = _specMethod.firstMatch(line);
    if (method != null && currentPath != null) {
      operations.add(_operation(method.group(1)!, currentPath));
    }
  }
  return operations;
}

String _operation(String method, String path) =>
    '${method.toUpperCase()} $path';
