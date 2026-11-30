# Data Model: 006-registro-reportes

## En el teléfono (SQLite, esquema v5)

### ConstanciaReporte (`lib/domain/entities/constancia_reporte.dart`)

| Campo | Tipo | Regla |
|---|---|---|
| codigo | String | `XXXX-XXXX`, único (D-034) |
| folio | String | `BC-AAAA-NNNN` (D-020) |
| emitidoEn | DateTime | Momento de generación del reporte |
| lugar | String | Nombre de la ubicación |
| entradas, fotos | int | Conteo de lo incluido |
| latitud, longitud | double? | Solo si se incluyeron coordenadas (FR-005) |
| proximaVisita | DateTime? | Posterior al día de emisión (RN-10) |
| garantiaDias | int? | 0–3650 (RN-11) |
| registrada | bool | `false` hasta que el servidor confirma (D-037) |

```sql
CREATE TABLE reportes_emitidos (
  codigo          TEXT    PRIMARY KEY,
  folio           TEXT    NOT NULL,
  emitido_en      TEXT    NOT NULL,
  lugar           TEXT    NOT NULL,
  entradas        INTEGER NOT NULL,
  fotos           INTEGER NOT NULL,
  latitud         REAL,
  longitud        REAL,
  proxima_visita  TEXT,
  garantia_dias   INTEGER,
  registrado      INTEGER NOT NULL DEFAULT 0
);
```

`ajustes` gana la clave `dispositivo.id` (UUID v4, D-035).

## En el servidor (PostgreSQL)

Script completo: `api/db/01_esquema.sql`.

- **tecnicos**: `id UUID PK` (el del dispositivo), `nombre`, `negocio`, `telefono`
  (todos opcionales), `creado_en`, `actualizado_en`.
- **reportes**: `id BIGSERIAL PK`, `codigo UNIQUE`, `tecnico_id FK → tecnicos`,
  `folio`, `emitido_en`, `lugar`, `entradas`, `fotos`, `latitud`, `longitud`,
  `proxima_visita DATE`, `garantia_dias`, `registrado_en`.
  Único `(tecnico_id, folio)`; `CHECK` de rangos.

## Reglas de negocio nuevas

| ID | Regla | Implementación |
|---|---|---|
| RN-09 | Solo los reportes enviados generan constancia | `CompartirEvidencia` (D-036) |
| RN-10 | Próxima visita posterior al día de emisión | `PaqueteEvidencia.validarDatosReporte` |
| RN-11 | Garantía entera entre 0 y 3650 días | dominio + `CHECK` en Postgres + DTO |
| RN-12 | Al servidor no van fotos, notas ni datos del cliente | `ConstanciaReporte.desde` (no los tiene) |
| RN-13 | Registro idempotente por código | `ON CONFLICT (codigo) DO NOTHING` |
| RN-14 | La verificación pública no expone coordenadas | `ReportesService.verificar` |
