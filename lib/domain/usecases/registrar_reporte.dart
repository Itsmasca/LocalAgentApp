import '../../core/errors/app_exception.dart';
import '../entities/constancia_reporte.dart';
import '../repositories/ajustes_repository.dart';
import '../repositories/constancia_repository.dart';
import '../services/registro_reportes_api.dart';

/// Registra la constancia de un reporte enviado (spec 006, US1).
///
/// Primero la guarda en el teléfono y después intenta el servidor: sin
/// conexión queda pendiente y el envío del reporte nunca falla por esto
/// (principios II y IV, D-037).
class RegistrarReporte {
  final ConstanciaRepository _local;
  final RegistroReportesApi _api;
  final AjustesRepository _ajustes;

  RegistrarReporte(this._local, this._api, this._ajustes);

  /// Lanza [AppException] solo si no se pudo guardar en el teléfono.
  Future<EstadoRegistro> call(ConstanciaReporte constancia) async {
    await _local.guardar(constancia.copyWith(registrada: false));
    return _enviar(constancia);
  }

  /// Reintenta las constancias pendientes (FR-008). Devuelve cuántas
  /// siguen pendientes.
  Future<int> enviarPendientes() async {
    final pendientes = await _local.pendientes();
    var siguen = 0;
    for (final c in pendientes) {
      if (await _enviar(c) == EstadoRegistro.pendiente) siguen++;
    }
    return siguen;
  }

  Future<EstadoRegistro> _enviar(ConstanciaReporte c) async {
    try {
      await _api.registrar(
        c,
        dispositivoId: await _ajustes.dispositivoId(),
        responsable: await _ajustes.obtenerResponsable(),
      );
      await _local.marcarRegistrada(c.codigo);
      return EstadoRegistro.registrada;
    } on AppException {
      return EstadoRegistro.pendiente;
    }
  }
}
