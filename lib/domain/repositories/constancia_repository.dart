import '../entities/constancia_reporte.dart';

/// Constancias guardadas en el teléfono (tabla `reportes_emitidos`, D-037).
abstract interface class ConstanciaRepository {
  /// Guarda o reemplaza por código.
  Future<void> guardar(ConstanciaReporte constancia);
  Future<void> marcarRegistrada(String codigo);

  /// Las que el servidor aún no confirma, de la más antigua a la más reciente.
  Future<List<ConstanciaReporte>> pendientes();

  /// Todas, de la más reciente a la más antigua.
  Future<List<ConstanciaReporte>> todas();
}
