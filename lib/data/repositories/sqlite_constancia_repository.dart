import 'package:sqflite/sqflite.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/constancia_reporte.dart';
import '../../domain/repositories/constancia_repository.dart';
import '../db/app_database.dart';
import '../models/constancia_model.dart';

/// Constancias en la tabla `reportes_emitidos` (D-037).
class SqliteConstanciaRepository implements ConstanciaRepository {
  final AppDatabase _appDb;

  SqliteConstanciaRepository(this._appDb);

  @override
  Future<void> guardar(ConstanciaReporte c) async {
    try {
      final db = await _appDb.database;
      await db.insert(AppDatabase.tablaReportes, ConstanciaModel.aFila(c),
          conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      throw AppException('No se pudo guardar la constancia del reporte.',
          causa: e);
    }
  }

  @override
  Future<void> marcarRegistrada(String codigo) async {
    try {
      final db = await _appDb.database;
      await db.update(AppDatabase.tablaReportes, {'registrado': 1},
          where: 'codigo = ?', whereArgs: [codigo]);
    } catch (e) {
      throw AppException('No se pudo actualizar la constancia.', causa: e);
    }
  }

  @override
  Future<List<ConstanciaReporte>> pendientes() =>
      _consultar(where: 'registrado = 0', orderBy: 'emitido_en ASC');

  @override
  Future<List<ConstanciaReporte>> todas() =>
      _consultar(orderBy: 'emitido_en DESC');

  Future<List<ConstanciaReporte>> _consultar(
      {String? where, required String orderBy}) async {
    try {
      final db = await _appDb.database;
      final filas = await db.query(AppDatabase.tablaReportes,
          where: where, orderBy: orderBy);
      return filas.map(ConstanciaModel.deFila).toList();
    } catch (e) {
      throw AppException('No se pudieron leer los reportes emitidos.',
          causa: e);
    }
  }
}
