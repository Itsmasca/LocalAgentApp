import '../../domain/entities/constancia_reporte.dart';
import '../../domain/entities/responsable.dart';

/// Mapeo de [ConstanciaReporte] a fila de SQLite y a JSON de la API
/// (data-model.md, contracts/api.md).
abstract final class ConstanciaModel {
  // ---- SQLite -----------------------------------------------------------

  static Map<String, Object?> aFila(ConstanciaReporte c) => {
        'codigo': c.codigo,
        'folio': c.folio,
        'emitido_en': c.emitidoEn.toIso8601String(),
        'lugar': c.lugar,
        'entradas': c.entradas,
        'fotos': c.fotos,
        'latitud': c.latitud,
        'longitud': c.longitud,
        'proxima_visita':
            c.proximaVisita == null ? null : soloFecha(c.proximaVisita!),
        'garantia_dias': c.garantiaDias,
        'registrado': c.registrada ? 1 : 0,
      };

  static ConstanciaReporte deFila(Map<String, Object?> f) => ConstanciaReporte(
        codigo: f['codigo'] as String,
        folio: f['folio'] as String,
        emitidoEn: DateTime.parse(f['emitido_en'] as String),
        lugar: f['lugar'] as String,
        entradas: f['entradas'] as int,
        fotos: f['fotos'] as int,
        latitud: (f['latitud'] as num?)?.toDouble(),
        longitud: (f['longitud'] as num?)?.toDouble(),
        proximaVisita: f['proxima_visita'] == null
            ? null
            : DateTime.parse(f['proxima_visita'] as String),
        garantiaDias: f['garantia_dias'] as int?,
        registrada: f['registrado'] == 1,
      );

  // ---- JSON de la API --------------------------------------------------

  /// Cuerpo de POST /api/reportes. Solo datos de portada (RN-12).
  static Map<String, Object?> aJsonRegistro(
    ConstanciaReporte c, {
    required String dispositivoId,
    Responsable? responsable,
  }) =>
      {
        'dispositivoId': dispositivoId,
        'responsable': responsable == null
            ? null
            : {
                'nombre': responsable.nombre,
                'negocio': responsable.negocio,
                'telefono': responsable.telefono,
              },
        'reporte': {
          'codigo': c.codigo,
          'folio': c.folio,
          // Hora local del teléfono, sin zona (contracts/api.md).
          'emitidoEn': c.emitidoEn.toIso8601String(),
          'lugar': c.lugar,
          'entradas': c.entradas,
          'fotos': c.fotos,
          'latitud': c.latitud,
          'longitud': c.longitud,
          'proximaVisita':
              c.proximaVisita == null ? null : soloFecha(c.proximaVisita!),
          'garantiaDias': c.garantiaDias,
        },
      };

  /// Un elemento de GET /api/tecnicos/{id}/reportes. Lo que viene del
  /// servidor ya está registrado.
  static ConstanciaReporte deJson(Map<String, dynamic> j) => ConstanciaReporte(
        codigo: j['codigo'] as String,
        folio: j['folio'] as String,
        emitidoEn: DateTime.parse(j['emitidoEn'] as String),
        lugar: j['lugar'] as String,
        entradas: (j['entradas'] as num).toInt(),
        fotos: (j['fotos'] as num).toInt(),
        latitud: (j['latitud'] as num?)?.toDouble(),
        longitud: (j['longitud'] as num?)?.toDouble(),
        proximaVisita: j['proximaVisita'] == null
            ? null
            : DateTime.parse(j['proximaVisita'] as String),
        garantiaDias: (j['garantiaDias'] as num?)?.toInt(),
        registrada: true,
      );

  /// `AAAA-MM-DD`.
  static String soloFecha(DateTime f) => '${f.year.toString().padLeft(4, '0')}-'
      '${f.month.toString().padLeft(2, '0')}-${f.day.toString().padLeft(2, '0')}';
}
