import { Controller, Get, Header, NotFoundException, Param, Res } from '@nestjs/common';
import type { Response } from 'express';
import { ReportesService } from './reportes.service';

const escapar = (s: string) =>
  s.replace(/[&<>"']/g, (c) =>
    ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]!,
  );

/** dd/mm/aaaa hh:mm a partir de "AAAA-MM-DDThh:mm…". */
const fecha = (iso: string) => {
  const [d, h = ''] = String(iso).split('T');
  const [a, m, dia] = d.split('-');
  return `${dia}/${m}/${a} ${h.slice(0, 5)}`.trim();
};

/**
 * Página que abre el cliente en el navegador para comprobar un reporte
 * (US4). Misma regla que el JSON: sin coordenadas (RN-14).
 */
@Controller('verificar')
export class VerificacionController {
  constructor(private readonly servicio: ReportesService) {}

  @Get(':codigo')
  @Header('Content-Type', 'text/html; charset=utf-8')
  async pagina(@Param('codigo') codigo: string, @Res() res: Response) {
    try {
      const r = await this.servicio.verificar(codigo);
      res.send(
        plantilla(
          'Reporte registrado',
          `<p class="ok">✔ Este reporte está registrado.</p>
           <table>
             <tr><th>Código</th><td>${escapar(r.codigo)}</td></tr>
             <tr><th>Folio</th><td>${escapar(r.folio)}</td></tr>
             <tr><th>Emitido</th><td>${fecha(r.emitidoEn)}</td></tr>
             <tr><th>Lugar</th><td>${escapar(r.lugar)}</td></tr>
             <tr><th>Contenido</th><td>${r.entradas} entradas · ${r.fotos} fotos</td></tr>
             <tr><th>Responsable</th><td>${escapar(r.responsable ?? 'No indicado')}</td></tr>
           </table>`,
        ),
      );
    } catch (e) {
      if (!(e instanceof NotFoundException)) throw e;
      res.status(404).send(
        plantilla('Reporte no encontrado', `<p class="no">✘ No hay ningún reporte registrado con el código ${escapar(codigo)}.</p>`),
      );
    }
  }
}

const plantilla = (titulo: string, cuerpo: string) => `<!DOCTYPE html>
<html lang="es"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${titulo} · Bitácora de Campo</title>
<style>
  body{font-family:system-ui,sans-serif;max-width:520px;margin:40px auto;padding:0 16px;color:#202124}
  h1{color:#00796b;font-size:1.3rem} .ok{color:#1b5e20;font-weight:600} .no{color:#b71c1c;font-weight:600}
  table{border-collapse:collapse;width:100%} th{text-align:left;width:35%;color:#5f6368}
  th,td{padding:8px 4px;border-bottom:1px solid #e0e0e0}
</style></head>
<body><h1>Bitácora de Campo · Verificación de reporte</h1>${cuerpo}</body></html>`;
