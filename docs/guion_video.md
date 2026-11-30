# Guion del video — Proyecto final (≈ 8–10 min)

Antes de grabar: `cd api && docker compose up -d --build`, emulador abierto,
`flutter run`. Ten abiertos en VS Code los archivos de cada parte.

## 1. Funcionamiento de la app (≈ 4 min)
1. **Mis ubicaciones** (lista con scroll, portadas, menú lateral).
2. **Nueva entrada**: el GPS detecta el lugar → foto con la **cámara** → **dictado** por micrófono → Guardar.
3. Abrir el lugar (transición Hero): conversación, mosaico de fotos, mapa.
4. **Compartir → Reporte formal**: desmarcar una entrada (checkbox), switch de coordenadas,
   **próxima visita** con el calendario, **garantía** con teclado numérico → Enviar → WhatsApp/correo.
   Señalar el aviso "constancia registrada".
5. Abrir el PDF: código de verificación en el pie, próxima visita y garantía.
6. Menú lateral → **Reportes emitidos** (viene del servidor) → tocar uno → detalle (paso de datos entre pantallas).
7. En el navegador de la PC: `http://localhost:3000/verificar/<código>`.
8. (Opcional) Modo avión → enviar otro reporte → "se registrará cuando haya conexión" → quitar modo avión → abrir Reportes emitidos → ya aparece.

## 2. Almacenamiento en el dispositivo (≈ 2 min)
- `lib/data/db/app_database.dart`: SQLite, 6 tablas, migraciones v1→v5, `PRAGMA foreign_keys`, `ON DELETE CASCADE`.
- `lib/data/repositories/sqlite_ubicacion_repository.dart` y `sqlite_constancia_repository.dart`: insert/query con try-catch → `AppException`.
- `lib/data/services/image_picker_media_service.dart`: copia de fotos a la carpeta privada (RN-08).
- `lib/domain/usecases/registrar_reporte.dart`: guarda primero en local (pendiente) y luego intenta el servidor.

## 3. Artefactos web y base de datos (≈ 3 min)
- `api/db/01_esquema.sql`: tablas `tecnicos` y `reportes`, CHECK de garantía y próxima visita, UNIQUE del código.
- `api/src/reportes/reportes.controller.ts`: endpoints POST y GET.
- `api/src/reportes/dto/registrar-reporte.dto.ts`: validación; rechaza campos extra (no fotos ni notas).
- `api/src/reportes/reportes.service.ts` → `reportes.repository.ts`: transacción e `ON CONFLICT (codigo)`.
- `lib/data/services/http_registro_reportes_api.dart`: cliente `http`, timeout, errores.
- Mostrar los datos en la base:
  `docker compose exec db psql -U bitacora -d bitacora -c "SELECT folio, codigo, lugar, garantia_dias FROM reportes;"`
