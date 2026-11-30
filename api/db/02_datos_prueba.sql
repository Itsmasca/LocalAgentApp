-- =====================================================================
-- Datos de prueba (opcional). Un técnico con dos reportes, para ver la
-- pantalla "Reportes emitidos" sin generar PDFs.
--   psql -U bitacora -d bitacora -f db/02_datos_prueba.sql
-- Para verlos en la app, copia este UUID como dispositivo en la app o
-- consulta GET /api/tecnicos/00000000-0000-4000-8000-000000000001/reportes
-- =====================================================================

INSERT INTO tecnicos (id, nombre, negocio, telefono)
VALUES ('00000000-0000-4000-8000-000000000001',
        'Técnico de prueba', 'Clima Mérida', '999 000 0000')
ON CONFLICT (id) DO NOTHING;

INSERT INTO reportes (codigo, tecnico_id, folio, emitido_en, lugar,
                      entradas, fotos, latitud, longitud,
                      proxima_visita, garantia_dias)
VALUES
  ('TEST-AAAA', '00000000-0000-4000-8000-000000000001', 'BC-2026-0001',
   '2026-11-20 10:30', 'Casa Sra. López', 3, 5, 20.96737, -89.62370,
   '2027-05-20', 90),
  ('TEST-BBBB', '00000000-0000-4000-8000-000000000001', 'BC-2026-0002',
   '2026-11-25 16:10', 'Oficina Centro', 1, 2, NULL, NULL,
   NULL, 30)
ON CONFLICT (codigo) DO NOTHING;
