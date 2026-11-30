import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Post,
  Res,
} from '@nestjs/common';
import type { Response } from 'express';
import { RegistrarReporteDto } from './dto/registrar-reporte.dto';
import { ReportesService } from './reportes.service';

@Controller('api')
export class ReportesController {
  constructor(private readonly servicio: ReportesService) {}

  @Post('reportes')
  async registrar(
    @Body() dto: RegistrarReporteDto,
    @Res({ passthrough: true }) res: Response,
  ) {
    const r = await this.servicio.registrar(dto);
    res.status(r.nuevo ? HttpStatus.CREATED : HttpStatus.OK);
    return r;
  }

  @Get('tecnicos/:dispositivoId/reportes')
  listar(@Param('dispositivoId', new ParseUUIDPipe({ version: '4' })) id: string) {
    return this.servicio.listar(id);
  }

  @Get('verificar/:codigo')
  @HttpCode(HttpStatus.OK)
  verificar(@Param('codigo') codigo: string) {
    return this.servicio.verificar(codigo);
  }
}
