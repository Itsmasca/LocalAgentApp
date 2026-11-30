-- =====================================================================
-- Bitácora de Campo · Registro de reportes emitidos (spec 006)
-- Esquema de PostgreSQL. Docker lo ejecuta al crear la base
-- (carpeta /docker-entrypoint-initdb.d). También se puede correr a mano:
--   psql -U bitacora -d bitacora -f db/01_esquema.sql
--
-- Qué se guarda (D-033): solo los datos de portada de los reportes que el
-- técnico ya envió. Fotos, notas, observaciones y datos del cliente NUNCA
-- llegan aquí (RN-12): siguen viviendo solo en el teléfono.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Técnicos: un registro por dispositivo (identificador anónimo, D-035).
-- Los datos del responsable son opcionales: el técnico puede no haberlos
-- capturado en la app.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS tecnicos (
  id              UUID         PRIMARY KEY,
  nombre          VARCHAR(80),
  negocio         VARCHAR(80),
  telefono        VARCHAR(20),
  creado_en       TIMESTAMPTZ  NOT NULL DEFAULT now(),
  actualizado_en  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- Reportes: la constancia de cada reporte formal enviado.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS reportes (
  id              BIGSERIAL     PRIMARY KEY,
  -- Código de verificación impreso en el PDF (D-034). Clave natural:
  -- hace idempotente el registro (RN-13).
  codigo          CHAR(9)       NOT NULL UNIQUE
                  CHECK (codigo ~ '^[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}$'),
  tecnico_id      UUID          NOT NULL
                  REFERENCES tecnicos(id) ON DELETE CASCADE,
  -- Folio consecutivo del dispositivo, BC-AAAA-NNNN (D-020).
  folio           VARCHAR(20)   NOT NULL
                  CHECK (folio ~ '^BC-[0-9]{4}-[0-9]{4,}$'),
  emitido_en      TIMESTAMP     NOT NULL,  -- hora local del teléfono
  lugar           VARCHAR(120)  NOT NULL,
  entradas        INTEGER       NOT NULL CHECK (entradas >= 1),
  fotos           INTEGER       NOT NULL CHECK (fotos >= 0),
  -- Solo si el técnico eligió incluir coordenadas (FR-005).
  latitud         DOUBLE PRECISION CHECK (latitud  BETWEEN -90  AND 90),
  longitud        DOUBLE PRECISION CHECK (longitud BETWEEN -180 AND 180),
  proxima_visita  DATE,
  garantia_dias   INTEGER       CHECK (garantia_dias BETWEEN 0 AND 3650), -- RN-11
  registrado_en   TIMESTAMPTZ   NOT NULL DEFAULT now(),

  -- Un mismo dispositivo no puede repetir folio.
  CONSTRAINT uq_reportes_tecnico_folio UNIQUE (tecnico_id, folio),
  -- Las coordenadas van juntas o no van.
  CONSTRAINT ck_reportes_coordenadas
    CHECK ((latitud IS NULL) = (longitud IS NULL)),
  -- RN-10: la próxima visita es posterior al día de emisión.
  CONSTRAINT ck_reportes_proxima_visita
    CHECK (proxima_visita IS NULL OR proxima_visita > emitido_en::date)
);

-- La consulta principal: reportes de un técnico, del más reciente al más antiguo.
CREATE INDEX IF NOT EXISTS idx_reportes_tecnico_fecha
  ON reportes (tecnico_id, emitido_en DESC);
