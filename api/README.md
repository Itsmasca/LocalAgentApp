# Bitácora API — registro de reportes emitidos

Servicio web de la spec [006-registro-reportes](../specs/006-registro-reportes/spec.md).
NestJS 11 + PostgreSQL 16. Guarda **solo la constancia** de los reportes formales que el
técnico envió (folio, código, fecha, lugar, conteos, próxima visita y garantía). Fotos,
notas y datos del cliente nunca llegan aquí (D-033).

## Correr con Docker (recomendado)

```bash
cd api
docker compose up -d --build
curl http://localhost:3000/api/salud      # {"ok":true,"baseDeDatos":true}
```

La primera vez, Postgres ejecuta `db/01_esquema.sql`. Para cargar datos de prueba:

```bash
docker compose exec -T db psql -U bitacora -d bitacora < db/02_datos_prueba.sql
```

Para borrar todo y empezar de cero: `docker compose down -v`.

## Correr sin Docker

Con un Postgres propio, crea la base, ejecuta `db/01_esquema.sql` y luego:

```bash
npm install
DATABASE_URL=postgres://bitacora:bitacora@localhost:5432/bitacora npm run start:dev
```

## Conectar la app

- **Emulador Android**: no hay que hacer nada; la app usa `http://10.0.2.2:3000`.
- **Teléfono físico** en la misma red Wi-Fi que la computadora:
  `flutter run --dart-define=API_URL=http://<IP-de-tu-PC>:3000`
  (en Windows, la IP sale con `ipconfig`; permite el puerto 3000 en el firewall).

## Endpoints

| Método | Ruta | Uso |
|---|---|---|
| POST | `/api/reportes` | Registrar una constancia (201 nueva, 200 ya existía) |
| GET | `/api/tecnicos/:dispositivoId/reportes` | Reportes del dispositivo, más reciente primero |
| GET | `/api/verificar/:codigo` | Verificación pública en JSON (sin coordenadas) |
| GET | `/verificar/:codigo` | La misma verificación como página web |
| GET | `/api/salud` | Estado de la API y de la base |

Detalle de cuerpos y respuestas: [contracts/api.md](../specs/006-registro-reportes/contracts/api.md).

Ejemplo:

```bash
curl -X POST http://localhost:3000/api/reportes -H "Content-Type: application/json" -d '{
  "dispositivoId": "3f2b8c1e-9a4d-4e6f-8b2a-1c3d5e7f9a0b",
  "responsable": {"nombre": "Kike", "negocio": "Clima Mérida"},
  "reporte": {"codigo": "K7QM-3XRP", "folio": "BC-2026-0007",
              "emitidoEn": "2026-11-28T17:05:00.000", "lugar": "Casa Sra. López",
              "entradas": 3, "fotos": 5, "garantiaDias": 90,
              "proximaVisita": "2027-05-28"}
}'
```

## Estructura

```
api/
├── db/
│   ├── 01_esquema.sql         Script de la base (tablas tecnicos y reportes)
│   └── 02_datos_prueba.sql    Datos de ejemplo
├── src/
│   ├── main.ts                Arranque y ValidationPipe global
│   ├── app.module.ts
│   ├── db/db.module.ts        Pool de conexiones (pg)
│   ├── salud/                 GET /api/salud
│   └── reportes/
│       ├── dto/               Validación de entrada (class-validator)
│       ├── reportes.controller.ts     Endpoints JSON          (presentación)
│       ├── verificacion.controller.ts Página de verificación  (presentación)
│       ├── reportes.service.ts        Reglas RN-10, RN-13     (negocio)
│       └── reportes.repository.ts     SQL parametrizado       (datos)
├── docker-compose.yml
└── Dockerfile
```

## Limitaciones conocidas

- Sin autenticación: el identificador del dispositivo es anónimo (D-035). Para un uso
  real harían falta cuentas o tokens y HTTPS.
- HTTP sin cifrar en desarrollo (D-040).
