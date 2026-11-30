import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/config/api_config.dart';
import '../../core/errors/app_exception.dart';
import '../../domain/entities/constancia_reporte.dart';
import '../../domain/entities/responsable.dart';
import '../../domain/services/registro_reportes_api.dart';
import '../models/constancia_model.dart';

/// Cliente HTTP del servicio web de constancias (D-038, contracts/api.md).
/// Todo error de red o del servidor se traduce a [AppException].
class HttpRegistroReportesApi implements RegistroReportesApi {
  final String _base;
  final http.Client _cliente;

  HttpRegistroReportesApi({String base = ApiConfig.baseUrl, http.Client? cliente})
      : _base = base,
        _cliente = cliente ?? http.Client();

  static const _json = {'Content-Type': 'application/json; charset=utf-8'};

  @override
  Future<void> registrar(
    ConstanciaReporte c, {
    required String dispositivoId,
    Responsable? responsable,
  }) async {
    final cuerpo = jsonEncode(ConstanciaModel.aJsonRegistro(c,
        dispositivoId: dispositivoId, responsable: responsable));
    final r = await _hacer(() => _cliente.post(Uri.parse('$_base/api/reportes'),
        headers: _json, body: cuerpo));
    // 201 = nueva, 200 = ya estaba registrada (RN-13): ambas son éxito.
    if (r.statusCode != 200 && r.statusCode != 201) {
      throw AppException(_mensajeDelServidor(r));
    }
  }

  @override
  Future<List<ConstanciaReporte>> listar(String dispositivoId) async {
    final r = await _hacer(() => _cliente
        .get(Uri.parse('$_base/api/tecnicos/$dispositivoId/reportes')));
    if (r.statusCode != 200) throw AppException(_mensajeDelServidor(r));
    try {
      final lista = jsonDecode(utf8.decode(r.bodyBytes)) as List<dynamic>;
      return [
        for (final j in lista) ConstanciaModel.deJson(j as Map<String, dynamic>)
      ];
    } catch (e) {
      throw AppException('El servidor respondió con datos inesperados.',
          causa: e);
    }
  }

  Future<http.Response> _hacer(Future<http.Response> Function() peticion) async {
    try {
      return await peticion().timeout(ApiConfig.tiempoMaximo);
    } on TimeoutException catch (e) {
      throw AppException('El servidor tardó demasiado en responder.', causa: e);
    } on SocketException catch (e) {
      throw AppException('Sin conexión con el servidor.', causa: e);
    } on http.ClientException catch (e) {
      throw AppException('Sin conexión con el servidor.', causa: e);
    }
  }

  /// NestJS responde `{"message": "..." | ["..."]}` en los errores.
  static String _mensajeDelServidor(http.Response r) {
    try {
      final m = (jsonDecode(utf8.decode(r.bodyBytes)) as Map)['message'];
      final texto = m is List ? m.join('\n') : '$m';
      return 'El servidor rechazó la petición (${r.statusCode}): $texto';
    } catch (_) {
      return 'El servidor respondió con un error (${r.statusCode}).';
    }
  }
}
