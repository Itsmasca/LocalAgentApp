import { Type } from 'class-transformer';
import {
  IsDateString,
  IsDefined,
  IsInt,
  IsISO8601,
  IsLatitude,
  IsLongitude,
  IsNotEmpty,
  IsOptional,
  IsString,
  IsUUID,
  Matches,
  Max,
  MaxLength,
  Min,
  ValidateIf,
  ValidateNested,
} from 'class-validator';

/** Mismo alfabeto que la app: sin 0/O ni 1/I (D-034). */
export const PATRON_CODIGO = /^[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}$/;

/** Datos del responsable; los mismos límites que `Responsable` en la app. */
export class ResponsableDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(80)
  nombre: string;

  @IsOptional()
  @IsString()
  @MaxLength(80)
  negocio?: string | null;

  @IsOptional()
  @IsString()
  @MaxLength(20)
  @Matches(/^[0-9 +\-()]+$/, {
    message: 'El teléfono solo puede tener dígitos, espacios y + - ( ).',
  })
  telefono?: string | null;
}

/**
 * Datos de portada del reporte. Deliberadamente NO hay campos para fotos,
 * textos ni cliente: el `ValidationPipe` rechaza cualquier campo extra (RN-12).
 */
export class ReporteDto {
  @Matches(PATRON_CODIGO, { message: 'El código debe tener el formato XXXX-XXXX.' })
  codigo: string;

  @Matches(/^BC-\d{4}-\d{4,}$/, { message: 'El folio debe tener el formato BC-AAAA-NNNN.' })
  folio: string;

  /** Hora local del teléfono, ISO 8601 sin zona (p. ej. 2026-11-28T17:05:00.000). */
  @IsISO8601({ strict: true })
  emitidoEn: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(120)
  lugar: string;

  @IsInt()
  @Min(1)
  entradas: number;

  @IsInt()
  @Min(0)
  fotos: number;

  // Coordenadas juntas o ninguna (FR-005).
  @ValidateIf((o: ReporteDto) => o.latitud != null || o.longitud != null)
  @IsDefined({ message: 'Faltan coordenadas: se envían latitud y longitud juntas.' })
  @IsLatitude()
  latitud?: number | null;

  @ValidateIf((o: ReporteDto) => o.latitud != null || o.longitud != null)
  @IsDefined({ message: 'Faltan coordenadas: se envían latitud y longitud juntas.' })
  @IsLongitude()
  longitud?: number | null;

  /** AAAA-MM-DD. La regla "posterior a la emisión" la aplica el servicio (RN-10). */
  @IsOptional()
  @IsDateString({ strict: true })
  @Matches(/^\d{4}-\d{2}-\d{2}$/, { message: 'proximaVisita debe ser AAAA-MM-DD.' })
  proximaVisita?: string | null;

  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(3650, { message: 'La garantía puede ser de máximo 3650 días.' }) // RN-11
  garantiaDias?: number | null;
}

/** Cuerpo de POST /api/reportes (contracts/api.md). */
export class RegistrarReporteDto {
  @IsUUID('4')
  dispositivoId: string;

  @IsOptional()
  @ValidateNested()
  @Type(() => ResponsableDto)
  responsable?: ResponsableDto | null;

  @ValidateNested()
  @Type(() => ReporteDto)
  @IsDefined()
  reporte: ReporteDto;
}
