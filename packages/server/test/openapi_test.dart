import 'dart:io';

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
