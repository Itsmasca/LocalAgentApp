# Tasks: 006-registro-reportes

## Backend (`api/`)
- [X] T001 Script de base `api/db/01_esquema.sql` (tecnicos, reportes, CHECK de RN-10/RN-11) y datos de prueba
- [X] T002 Proyecto NestJS 11: `DbModule` (pool `pg`), `ValidationPipe` global con `forbidNonWhitelisted`
- [X] T003 DTO `RegistrarReporteDto` con class-validator (sin campos de fotos ni notas, RN-12)
- [X] T004 `ReportesRepository`: upsert de técnico + insert idempotente por código en una transacción (RN-13)
- [X] T005 `ReportesService`: RN-10, conflicto de folio (409), verificación sin coordenadas (RN-14)
- [X] T006 Endpoints `POST /api/reportes`, `GET /api/tecnicos/:id/reportes`, `GET /api/verificar/:codigo`, página `/verificar/:codigo`, `GET /api/salud`
- [X] T007 `docker-compose.yml` + `Dockerfile` + README
- [X] T008 Prueba manual con curl contra Postgres 16 (201/200 idempotente, 400, 409, 404)

## App
- [X] T010 Entidad `ConstanciaReporte` + `CodigoVerificacion` (D-034)
- [X] T011 `PaqueteEvidencia`: próxima visita, garantía y `validarDatosReporte` (RN-10, RN-11)
- [X] T012 Interfaces `ConstanciaRepository` y `RegistroReportesApi`; `AjustesRepository.dispositivoId` (D-035)
- [X] T013 Casos de uso `RegistrarReporte` y `ConsultarReportes` (D-037, FR-008, FR-009)
- [X] T014 `CompartirEvidencia` registra la constancia solo si se envió (D-036)
- [X] T015 Esquema SQLite v5 (`reportes_emitidos`) y `SqliteConstanciaRepository`
- [X] T016 `HttpRegistroReportesApi` con `http`, timeout y `AppException` (D-038, D-040)
- [X] T017 PDF: código de verificación en el pie, próxima visita y garantía en el encabezado
- [X] T018 `CompartirScreen`: selector de fecha, campo numérico, aviso de constancia (FR-010, FR-012)
- [X] T019 Pantallas `ReportesEmitidosScreen` y `DetalleReporteScreen`, rutas y menú lateral
- [X] T020 Pruebas de dominio (`registro_reportes_test.dart`, `compartir_evidencia_test.dart`)
- [ ] T021 `flutter pub get`, `flutter analyze` y `flutter test` en la computadora de desarrollo
- [ ] T022 Recorrido en emulador con la API en Docker (README, sección "Levantar el servidor para la demo")
