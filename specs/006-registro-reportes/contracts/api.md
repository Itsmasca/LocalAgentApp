# Contrato de la API — 006-registro-reportes

Base: `http://<host>:3000`. JSON en UTF-8. Fechas en ISO 8601.

## POST /api/reportes — registrar una constancia

```json
{
  "dispositivoId": "5f0c…-uuid-v4",
  "responsable": { "nombre": "Kike", "negocio": "Clima Mérida", "telefono": "999 123 4567" },
  "reporte": {
    "codigo": "K7QM-3XRP",
    "folio": "BC-2026-0007",
    "emitidoEn": "2026-11-28T17:05:00.000",
    "lugar": "Casa Sra. López",
    "entradas": 3,
    "fotos": 5,
    "latitud": 20.96737,
    "longitud": -89.62370,
    "proximaVisita": "2027-05-28",
    "garantiaDias": 90
  }
}
```

- `responsable`, `latitud/longitud`, `proximaVisita`, `garantiaDias`: opcionales (`null`).
- **201** `{ "codigo": "...", "registradoEn": "...", "nuevo": true }`
- **200** igual con `"nuevo": false` si el código ya existía (idempotente, RN-13).
- **400** datos inválidos (mensajes de `class-validator`).

## GET /api/tecnicos/:dispositivoId/reportes — reportes de un dispositivo

**200** arreglo ordenado por `emitidoEn` descendente:

```json
[{ "codigo": "K7QM-3XRP", "folio": "BC-2026-0007", "emitidoEn": "...",
   "lugar": "Casa Sra. López", "entradas": 3, "fotos": 5,
   "latitud": 20.96737, "longitud": -89.6237,
   "proximaVisita": "2027-05-28", "garantiaDias": 90, "registradoEn": "..." }]
```

## GET /api/verificar/:codigo — verificación pública (JSON)

**200** `{ codigo, folio, emitidoEn, lugar, entradas, fotos, responsable, registradoEn }`
(sin coordenadas, RN-14). **404** si no existe.

## GET /verificar/:codigo — misma verificación como página HTML

Para abrir desde el navegador del cliente.

## GET /api/salud

**200** `{ "ok": true, "baseDeDatos": true }`.
