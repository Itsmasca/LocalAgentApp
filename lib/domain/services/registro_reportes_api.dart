import '../entities/constancia_reporte.dart';
import '../entities/responsable.dart';

/// Servicio web de constancias (contracts/api.md). Lanza `AppException`
/// si no hay conexión o el servidor rechaza la petición.
abstract interface class RegistroReportesApi {
  /// POST /api/reportes. Idempotente por código (RN-13).
  Future<void> registrar(
    ConstanciaReporte constancia, {
    required String dispositivoId,
    Responsable? responsable,
  });

  /// GET /api/tecnicos/{dispositivoId}/reportes, más reciente primero.
  Future<List<ConstanciaReporte>> listar(String dispositivoId);
}
