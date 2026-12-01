import 'dart:async';
import 'dart:convert';

import 'package:mime/mime.dart';
import 'package:shelf/shelf.dart';

/// `multipart/form-data` isteğinin bir parçası: alan adı, istemcinin
/// bildirdiği içerik türü (dosyada) ve gövde akışı.
typedef FormPart = ({String name, String? contentType, Stream<List<int>> body});

/// Gövdeden iki bayt grubu arasında beklenen en uzun süre; bundan uzun sessizlikte
/// istek zaman aşımına uğrar (#231). Toplam süre değil, boşta kalma süresidir:
/// yavaş ama akan bir yükleme kesilmez.
const bodyReadTimeout = Duration(seconds: 30);

final _boundary = RegExp(r'boundary="?([^";]+)"?', caseSensitive: false);
final _fieldName = RegExp(r'(?:^|;)\s*name="([^"]*)"');

/// İstek `multipart/form-data` ise sınır (boundary) değerini, değilse `null`
/// döner.
String? multipartBoundary(Request request) {
  final type = request.headers['content-type'] ?? '';
  if (!type.toLowerCase().startsWith('multipart/form-data')) return null;
  return _boundary.firstMatch(type)?.group(1);
}

/// İsteğin parçalarını sırayla verir. Her parçanın gövdesi, bir sonraki
/// parçaya geçmeden okunmalı ya da [drain] ile atılmalıdır.
///
/// Gövde bozuksa [MimeMultipartException], [idleTimeout] boyunca bayt gelmezse
/// [TimeoutException] fırlatılır. Parçaların kendi akışına da zaman aşımı konur:
/// gövde yarıda kesilince `mime` paketi parçanın akışını hiç kapatmaz, okuyan
/// (örneğin fotoğraf kaydı) sonsuza kadar beklerdi.
Stream<FormPart> formParts(
  Request request,
  String boundary, {
  Duration idleTimeout = bodyReadTimeout,
}) =>
    MimeMultipartTransformer(boundary)
        .bind(_idleLimited(request.read(), idleTimeout))
        .map(
          (part) => (
            name:
                _fieldName
                    .firstMatch(part.headers['content-disposition'] ?? '')
                    ?.group(1) ??
                '',
            contentType: part.headers['content-type'],
            body: _idleLimited(part, idleTimeout),
          ),
        );

/// Metin alanını okur. [maxBytes]'ı aşarsa kalanı atar ve `null` döner;
/// büyük bir alan belleği doldurmasın diye aşan kısım saklanmaz.
Future<String?> readTextField(Stream<List<int>> body, int maxBytes) async {
  final bytes = <int>[];
  var tooLong = false;
  await for (final chunk in body) {
    if (tooLong) continue;
    bytes.addAll(chunk);
    tooLong = bytes.length > maxBytes;
  }
  return tooLong ? null : utf8.decode(bytes, allowMalformed: true);
}

/// [limit] boyunca hiç bayt gelmezse akışa [TimeoutException] ekleyip kapatır.
Stream<List<int>> _idleLimited(Stream<List<int>> body, Duration limit) =>
    body.timeout(
      limit,
      onTimeout: (sink) => sink
        ..addError(TimeoutException('Gövde zamanında gelmedi.', limit))
        ..close(),
    );
