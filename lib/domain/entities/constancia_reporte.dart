import 'dart:math';

import 'paquete_evidencia.dart';

/// Datos de portada de un reporte formal enviado (spec 006, D-033).
///
/// Es lo único que se registra en el servidor: NO contiene fotos, textos de
/// entradas, observaciones ni datos del cliente (RN-12).
class ConstanciaReporte {
  /// Código de verificación `XXXX-XXXX` impreso en el PDF (D-034).
  final String codigo;

  /// `BC-AAAA-NNNN` (D-020).
  final String folio;
  final DateTime emitidoEn;

  /// Nombre de la ubicación.
  final String lugar;
  final int entradas;
  final int fotos;

  /// Solo si el técnico incluyó coordenadas (FR-005).
  final double? latitud;
  final double? longitud;

  /// Día sugerido para regresar (RN-10). Solo importa la fecha.
  final DateTime? proximaVisita;

  /// 0–3650 (RN-11).
  final int? garantiaDias;

  /// `false` mientras el servidor no la confirme (D-037).
  final bool registrada;

  const ConstanciaReporte({
    required this.codigo,
    required this.folio,
    required this.emitidoEn,
    required this.lugar,
    required this.entradas,
    required this.fotos,
    this.latitud,
    this.longitud,
    this.proximaVisita,
    this.garantiaDias,
    this.registrada = false,
  });

  /// Toma del paquete solo los datos permitidos (RN-12, FR-005).
  factory ConstanciaReporte.desde(
    PaqueteEvidencia p, {
    required String folio,
    required String codigo,
  }) =>
      ConstanciaReporte(
        codigo: codigo,
        folio: folio,
        emitidoEn: p.generadoEn,
        lugar: p.ubicacion.nombre,
        entradas: p.entradas.length,
        fotos: p.totalFotos,
        latitud: p.incluirCoordenadas ? p.ubicacion.latitud : null,
        longitud: p.incluirCoordenadas ? p.ubicacion.longitud : null,
        proximaVisita: p.proximaVisita,
        garantiaDias: p.garantiaDias,
      );

  bool get tieneCoordenadas => latitud != null && longitud != null;

  ConstanciaReporte copyWith({bool? registrada}) => ConstanciaReporte(
        codigo: codigo,
        folio: folio,
        emitidoEn: emitidoEn,
        lugar: lugar,
        entradas: entradas,
        fotos: fotos,
        latitud: latitud,
        longitud: longitud,
        proximaVisita: proximaVisita,
        garantiaDias: garantiaDias,
        registrada: registrada ?? this.registrada,
      );
}

/// Qué pasó con el registro de la constancia al enviar un reporte.
enum EstadoRegistro {
  /// El servidor la confirmó.
  registrada,

  /// Quedó guardada en el teléfono; se reintenta al abrir "Reportes
  /// emitidos" (D-037).
  pendiente,
}

/// Códigos de verificación de 8 caracteres sin letras ambiguas (D-034).
abstract final class CodigoVerificacion {
  /// Sin 0/O ni 1/I para que se puedan dictar y escribir sin errores.
  static const alfabeto = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static final _patron = RegExp(r'^[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}$');

  /// [azar] se puede fijar en pruebas; por defecto es criptográficamente seguro.
  static String generar([Random? azar]) {
    final r = azar ?? Random.secure();
    String bloque() =>
        List.generate(4, (_) => alfabeto[r.nextInt(alfabeto.length)]).join();
    return '${bloque()}-${bloque()}';
  }

  static bool esValido(String codigo) => _patron.hasMatch(codigo);
}
