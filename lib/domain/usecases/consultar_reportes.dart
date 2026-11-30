import '../../core/errors/app_exception.dart';
import '../entities/constancia_reporte.dart';
import '../repositories/ajustes_repository.dart';
import '../repositories/constancia_repository.dart';
import '../services/registro_reportes_api.dart';
import 'registrar_reporte.dart';

/// Lo que muestra la pantalla "Reportes emitidos".
class ConsultaReportes {
  /// De la más reciente a la más antigua.
  final List<ConstanciaReporte> reportes;

  /// `false` si el servidor no respondió y se muestra lo del teléfono (FR-009).
  final bool desdeServidor;

  /// Constancias que siguen sin registrarse en el servidor.
  final int pendientes;

  const ConsultaReportes({
    required this.reportes,
    required this.desdeServidor,
    required this.pendientes,
  });
}

/// Consulta los reportes emitidos en el servidor (spec 006, US2).
///
/// 1. Reintenta las constancias pendientes (FR-008).
/// 2. Pide la lista al servidor.
/// 3. Sin conexión, devuelve las del teléfono en lugar de fallar (FR-009).
class ConsultarReportes {
  final RegistrarReporte _registrar;
  final RegistroReportesApi _api;
  final ConstanciaRepository _local;
  final AjustesRepository _ajustes;

  ConsultarReportes(this._registrar, this._api, this._local, this._ajustes);

  Future<ConsultaReportes> call() async {
    final siguenPendientes = await _registrar.enviarPendientes();
    try {
      final remotos = await _api.listar(await _ajustes.dispositivoId());
      final codigos = {for (final r in remotos) r.codigo};
      // Las pendientes todavía no están en el servidor; se muestran igual.
      final pendientes = (await _local.pendientes())
          .where((p) => !codigos.contains(p.codigo));
      final todos = [
        for (final r in remotos) r.copyWith(registrada: true),
        ...pendientes,
      ]..sort((a, b) => b.emitidoEn.compareTo(a.emitidoEn));
      return ConsultaReportes(
          reportes: todos, desdeServidor: true, pendientes: siguenPendientes);
    } on AppException {
      return ConsultaReportes(
        reportes: await _local.todas(),
        desdeServidor: false,
        pendientes: siguenPendientes,
      );
    }
  }
}
