CREATE TABLE IF NOT EXISTS tecnicos (
  id              UUID         PRIMARY KEY,
  nombre          VARCHAR(80),
  negocio         VARCHAR(80),
  telefono        VARCHAR(20),
  creado_en       TIMESTAMPTZ  NOT NULL DEFAULT now(),
  actualizado_en  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS reportes (
  id              BIGSERIAL     PRIMARY KEY,
  codigo          CHAR(9)       NOT NULL UNIQUE
                  CHECK (codigo ~ '^[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}$'),
  tecnico_id      UUID          NOT NULL
                  REFERENCES tecnicos(id) ON DELETE CASCADE,
  folio           VARCHAR(20)   NOT NULL
                  CHECK (folio ~ '^BC-[0-9]{4}-[0-9]{4,}$'),
  emitido_en      TIMESTAMP     NOT NULL,
  lugar           VARCHAR(120)  NOT NULL,
  entradas        INTEGER       NOT NULL CHECK (entradas >= 1),
  fotos           INTEGER       NOT NULL CHECK (fotos >= 0),
  latitud         DOUBLE PRECISION CHECK (latitud  BETWEEN -90  AND 90),
  longitud        DOUBLE PRECISION CHECK (longitud BETWEEN -180 AND 180),
  proxima_visita  DATE,
  garantia_dias   INTEGER       CHECK (garantia_dias BETWEEN 0 AND 3650),
  registrado_en   TIMESTAMPTZ   NOT NULL DEFAULT now(),

  CONSTRAINT uq_reportes_tecnico_folio UNIQUE (tecnico_id, folio),
  CONSTRAINT ck_reportes_coordenadas
    CHECK ((latitud IS NULL) = (longitud IS NULL)),
  CONSTRAINT ck_reportes_proxima_visita
    CHECK (proxima_visita IS NULL OR proxima_visita > emitido_en::date)
);

CREATE INDEX IF NOT EXISTS idx_reportes_tecnico_fecha
  ON reportes (tecnico_id, emitido_en DESC);
