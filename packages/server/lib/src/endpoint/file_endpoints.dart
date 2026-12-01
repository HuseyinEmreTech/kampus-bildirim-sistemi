import 'package:campus_application/campus_application.dart';
import 'package:campus_infrastructure/campus_infrastructure.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

/// Fotoğraf sunumu: `GET /files/<reportId>/<ad>` (#166). İskelet: her isteğe 404.
class FileEndpoints {
  FileEndpoints({required this._getReport, required this._photos});

  final GetReportUseCase _getReport;
  final LocalFileStorage _photos;

  Router get router =>
      Router()
        ..get('/files/<id>/<name>', (Request request) => Response.notFound(''));
}
