import 'dart:math';

import 'package:bitacora_campo/core/errors/app_exception.dart';
import 'package:bitacora_campo/domain/entities/constancia_reporte.dart';
import 'package:bitacora_campo/domain/entities/paquete_evidencia.dart';
import 'package:bitacora_campo/domain/usecases/consultar_reportes.dart';
import 'package:bitacora_campo/domain/usecases/registrar_reporte.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

/// Spec 006: reglas de la constancia, registro y consulta.
void main() {
  ConstanciaReporte constancia(String codigo, DateTime emitido) =>
      ConstanciaReporte(
        codigo: codigo,
        folio: 'BC-2026-0001',
        emitidoEn: emitido,
        lugar: casa.nombre,
        entradas: 1,
        fotos: 0,
      );

  PaqueteEvidencia paquete({DateTime? proximaVisita, int? garantia}) =>
      PaqueteEvidencia(
        ubicacion: casa,
        entradas: [entrada(1, DateTime(2026, 11, 3), texto: 'Uno')],
        formato: FormatoCompartir.reporteFormal,
        incluirCoordenadas: true,
        generadoEn: DateTime(2026, 11, 28, 17, 5),
        proximaVisita: proximaVisita,
        garantiaDias: garantia,
      );

  group('datos del trabajo (RN-10, RN-11)', () {
    test('vacíos son válidos', () => paquete().validarDatosReporte());

    test('garantía de 0 a 3650 días', () {
      paquete(garantia: 0).validarDatosReporte();
      paquete(garantia: 3650).validarDatosReporte();
      expect(() => paquete(garantia: 3651).validarDatosReporte(),
          throwsA(isA<AppException>()));
    });

    test('la próxima visita debe ser posterior al día del reporte', () {
      paquete(proximaVisita: DateTime(2026, 11, 29)).validarDatosReporte();
      expect(
          () => paquete(proximaVisita: DateTime(2026, 11, 28, 23))
              .validarDatosReporte(),
          throwsA(isA<AppException>()));
    });
  });

  group('código de verificación (D-034)', () {
    test('formato XXXX-XXXX sin caracteres ambiguos', () {
      final r = Random(7);
      for (var i = 0; i < 200; i++) {
        final c = CodigoVerificacion.generar(r);
        expect(CodigoVerificacion.esValido(c), isTrue, reason: c);
        expect(c, isNot(matches(RegExp('[01OI]'))));
      }
    });
  });

  test('la constancia solo toma datos de portada (RN-12)', () {
    final c = ConstanciaReporte.desde(
        paquete(proximaVisita: DateTime(2027, 5, 28), garantia: 90),
        folio: 'BC-2026-0007',
        codigo: 'K7QM-3XRP');
    expect(c.lugar, casa.nombre);
    expect(c.entradas, 1);
    expect(c.garantiaDias, 90);
    expect(c.tieneCoordenadas, isTrue);
    expect(c.registrada, isFalse);
  });

  group('registro y consulta', () {
    late FakeConstanciaRepository local;
    late FakeRegistroReportesApi api;
    late FakeAjustesRepository ajustes;
    late RegistrarReporte registrar;
    late ConsultarReportes consultar;

    setUp(() {
      local = FakeConstanciaRepository();
      api = FakeRegistroReportesApi();
      ajustes = FakeAjustesRepository();
      registrar = RegistrarReporte(local, api, ajustes);
      consultar = ConsultarReportes(registrar, api, local, ajustes);
    });

    test('envía el identificador del dispositivo', () async {
      await registrar(constancia('AAAA-BBBB', DateTime(2026, 11, 20)));
      expect(api.registros.single.$2, FakeAjustesRepository.idDispositivo);
    });

    test('las pendientes se registran al consultar (FR-008)', () async {
      api.enLinea = false;
      await registrar(constancia('AAAA-BBBB', DateTime(2026, 11, 20)));
      expect((await local.pendientes()).length, 1);

      api.enLinea = true;
      final r = await consultar();
      expect(r.desdeServidor, isTrue);
      expect(r.pendientes, 0);
      expect(r.reportes.single.codigo, 'AAAA-BBBB');
      expect(r.reportes.single.registrada, isTrue);
      expect(await local.pendientes(), isEmpty);
    });

    test('sin conexión muestra lo del teléfono, sin error (FR-009)', () async {
      api.enLinea = false;
      await registrar(constancia('AAAA-BBBB', DateTime(2026, 11, 20)));
      await registrar(constancia('CCCC-DDDD', DateTime(2026, 11, 25)));

      final r = await consultar();
      expect(r.desdeServidor, isFalse);
      expect(r.pendientes, 2);
      expect(r.reportes.map((c) => c.codigo), ['CCCC-DDDD', 'AAAA-BBBB']);
    });

    test('la lista del servidor va de la más reciente a la más antigua',
        () async {
      await registrar(constancia('AAAA-BBBB', DateTime(2026, 11, 20)));
      await registrar(constancia('CCCC-DDDD', DateTime(2026, 11, 25)));
      final r = await consultar();
      expect(r.reportes.map((c) => c.codigo), ['CCCC-DDDD', 'AAAA-BBBB']);
    });
  });
}
