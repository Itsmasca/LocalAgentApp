import { Module } from '@nestjs/common';
import { ReportesController } from './reportes.controller';
import { ReportesRepository } from './reportes.repository';
import { ReportesService } from './reportes.service';
import { VerificacionController } from './verificacion.controller';

/** Capas: controlador (HTTP) → servicio (reglas) → repositorio (SQL). */
@Module({
  controllers: [ReportesController, VerificacionController],
  providers: [ReportesService, ReportesRepository],
})
export class ReportesModule {}
