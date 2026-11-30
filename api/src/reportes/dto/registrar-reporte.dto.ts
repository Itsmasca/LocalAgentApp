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

export const PATRON_CODIGO = /^[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}$/;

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

export class ReporteDto {
  @Matches(PATRON_CODIGO, { message: 'El código debe tener el formato XXXX-XXXX.' })
  codigo: string;

  @Matches(/^BC-\d{4}-\d{4,}$/, { message: 'El folio debe tener el formato BC-AAAA-NNNN.' })
  folio: string;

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

  @ValidateIf((o: ReporteDto) => o.latitud != null || o.longitud != null)
  @IsDefined({ message: 'Faltan coordenadas: se envían latitud y longitud juntas.' })
  @IsLatitude()
  latitud?: number | null;

  @ValidateIf((o: ReporteDto) => o.latitud != null || o.longitud != null)
  @IsDefined({ message: 'Faltan coordenadas: se envían latitud y longitud juntas.' })
  @IsLongitude()
  longitud?: number | null;

  @IsOptional()
  @IsDateString({ strict: true })
  @Matches(/^\d{4}-\d{2}-\d{2}$/, { message: 'proximaVisita debe ser AAAA-MM-DD.' })
  proximaVisita?: string | null;

  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(3650, { message: 'La garantía puede ser de máximo 3650 días.' })
  garantiaDias?: number | null;
}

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
