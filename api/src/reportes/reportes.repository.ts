import { Inject, Injectable } from '@nestjs/common';
import { Pool, PoolClient } from 'pg';
import { POOL } from '../db/db.module';
import { RegistrarReporteDto } from './dto/registrar-reporte.dto';

/** Fila de `reportes` tal como la devuelve la API (contracts/api.md). */
export interface ReporteFila {
  codigo: string;
  folio: string;
  emitidoEn: string;
  lugar: string;
  entradas: number;
  fotos: number;
  latitud: number | null;
  longitud: number | null;
  proximaVisita: string | null;
  garantiaDias: number | null;
  registradoEn: string;
}

export interface VerificacionFila {
  codigo: string;
  folio: string;
  emitidoEn: string;
  lugar: string;
  entradas: number;
  fotos: number;
  responsable: string | null;
  registradoEn: string;
}

const COLUMNAS = `
  codigo, folio, emitido_en AS "emitidoEn", lugar, entradas, fotos,
  latitud, longitud, proxima_visita AS "proximaVisita",
  garantia_dias AS "garantiaDias", registrado_en AS "registradoEn"`;

/**
 * Capa de datos: SQL parametrizado contra el esquema de db/01_esquema.sql
 * (D-039). Ninguna regla de negocio vive aquí.
 */
@Injectable()
export class ReportesRepository {
  constructor(@Inject(POOL) private readonly pool: Pool) {}

  /**
   * Inserta técnico (o actualiza sus datos) y reporte en una sola transacción.
   * Devuelve `nuevo: false` si el código ya estaba registrado (RN-13).
   */
  async registrar(
    dto: RegistrarReporteDto,
  ): Promise<{ registradoEn: string; nuevo: boolean }> {
    const cliente: PoolClient = await this.pool.connect();
    try {
      await cliente.query('BEGIN');
      const r = dto.responsable;
      if (r) {
        // Con datos del responsable: se crean o se actualizan.
        await cliente.query(
          `INSERT INTO tecnicos (id, nombre, negocio, telefono)
           VALUES ($1, $2, $3, $4)
           ON CONFLICT (id) DO UPDATE
             SET nombre = EXCLUDED.nombre,
                 negocio = EXCLUDED.negocio,
                 telefono = EXCLUDED.telefono,
                 actualizado_en = now()`,
          [dto.dispositivoId, r.nombre, r.negocio ?? null, r.telefono ?? null],
        );
      } else {
        // Sin ellos (el técnico los omitió en este reporte): no se borran
        // los que ya hubiera; solo se asegura que el técnico exista.
        await cliente.query(
          'INSERT INTO tecnicos (id) VALUES ($1) ON CONFLICT (id) DO NOTHING',
          [dto.dispositivoId],
        );
      }

      const p = dto.reporte;
      const insertado = await cliente.query<{ registradoEn: string }>(
        `INSERT INTO reportes
           (codigo, tecnico_id, folio, emitido_en, lugar, entradas, fotos,
            latitud, longitud, proxima_visita, garantia_dias)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)
         ON CONFLICT (codigo) DO NOTHING
         RETURNING registrado_en AS "registradoEn"`,
        [
          p.codigo,
          dto.dispositivoId,
          p.folio,
          p.emitidoEn,
          p.lugar.trim(),
          p.entradas,
          p.fotos,
          p.latitud ?? null,
          p.longitud ?? null,
          p.proximaVisita ?? null,
          p.garantiaDias ?? null,
        ],
      );

      let resultado: { registradoEn: string; nuevo: boolean };
      if (insertado.rowCount === 1) {
        resultado = { registradoEn: insertado.rows[0].registradoEn, nuevo: true };
      } else {
        const previo = await cliente.query<{ registradoEn: string }>(
          'SELECT registrado_en AS "registradoEn" FROM reportes WHERE codigo = $1',
          [p.codigo],
        );
        resultado = { registradoEn: previo.rows[0].registradoEn, nuevo: false };
      }
      await cliente.query('COMMIT');
      return resultado;
    } catch (e) {
      await cliente.query('ROLLBACK');
      throw e;
    } finally {
      cliente.release();
    }
  }

  /** Reportes de un dispositivo, del más reciente al más antiguo (FR-007). */
  async listarPorTecnico(tecnicoId: string): Promise<ReporteFila[]> {
    const r = await this.pool.query<ReporteFila>(
      `SELECT ${COLUMNAS} FROM reportes
       WHERE tecnico_id = $1
       ORDER BY emitido_en DESC, id DESC`,
      [tecnicoId],
    );
    return r.rows;
  }

  /** Verificación pública: sin coordenadas ni teléfono (RN-14). */
  async buscarParaVerificar(codigo: string): Promise<VerificacionFila | null> {
    const r = await this.pool.query<VerificacionFila>(
      `SELECT r.codigo, r.folio, r.emitido_en AS "emitidoEn", r.lugar,
              r.entradas, r.fotos, r.registrado_en AS "registradoEn",
              NULLIF(concat_ws(' · ', t.nombre, t.negocio), '') AS responsable
       FROM reportes r JOIN tecnicos t ON t.id = r.tecnico_id
       WHERE r.codigo = $1`,
      [codigo],
    );
    return r.rows[0] ?? null;
  }
}
