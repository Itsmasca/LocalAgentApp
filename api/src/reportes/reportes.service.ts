import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { DatabaseError } from 'pg';
import { PATRON_CODIGO, RegistrarReporteDto } from './dto/registrar-reporte.dto';
import { ReportesRepository, ReporteFila, VerificacionFila } from './reportes.repository';

/** Reglas de negocio del registro (data-model.md, RN-09 a RN-14). */
@Injectable()
export class ReportesService {
  constructor(private readonly repo: ReportesRepository) {}

  async registrar(dto: RegistrarReporteDto) {
    const p = dto.reporte;
    // RN-10: la próxima visita es posterior al día de emisión.
    if (p.proximaVisita && p.proximaVisita <= p.emitidoEn.slice(0, 10)) {
      throw new BadRequestException(
        'La próxima visita debe ser posterior a la fecha del reporte.',
      );
    }
    try {
      const r = await this.repo.registrar(dto);
      return { codigo: p.codigo, ...r };
    } catch (e) {
      // El folio ya existía para ese dispositivo con otro código.
      if (e instanceof DatabaseError && e.constraint === 'uq_reportes_tecnico_folio') {
        throw new ConflictException(
          `El folio ${p.folio} ya está registrado para este dispositivo.`,
        );
      }
      if (e instanceof DatabaseError && e.code === '23514') {
        throw new BadRequestException(`Dato fuera de rango (${e.constraint}).`);
      }
      throw e;
    }
  }

  listar(dispositivoId: string): Promise<ReporteFila[]> {
    return this.repo.listarPorTecnico(dispositivoId);
  }

  async verificar(codigo: string): Promise<VerificacionFila> {
    const normalizado = codigo.trim().toUpperCase();
    const fila = PATRON_CODIGO.test(normalizado)
      ? await this.repo.buscarParaVerificar(normalizado)
      : null;
    if (!fila) {
      throw new NotFoundException('No hay ningún reporte registrado con ese código.');
    }
    return fila;
  }
}
