# Arquitectura — base para el reporte técnico

## Diagrama de clases

```mermaid
classDiagram
    direction LR

    class Ubicacion {
      +int id
      +String nombre
      +double latitud
      +double longitud
      +double radioMetros
      +String fotoPortada
      +DateTime creadaEn
    }
    class Entrada {
      +int id
      +int ubicacionId
      +String texto
      +String imagenPath
      +double latitud
      +double longitud
      +DateTime creadaEn
    }
    Ubicacion "1" --> "*" Entrada : contiene

    class UbicacionRepository {
      <<interface>>
      +obtenerTodas()
      +crear(Ubicacion)
      +actualizarPortada(id, ruta)
      +eliminar(id)
    }
    class EntradaRepository {
      <<interface>>
      +obtenerPorUbicacion(id)
      +crear(Entrada)
    }
    class LocationService { <<interface>> +obtenerPosicionActual() }
    class MediaService { <<interface>> +tomarFoto() +elegirDeGaleria() }
    class SpeechService { <<interface>> +escuchar(cb) +detener() }
    class MapLauncher { <<interface>> +abrirEnMapas(lat, lng) }

    class ResolverUbicacion { +call(Coordenadas) Ubicacion? }
    class GuardarEntrada { +call(...) Entrada }

    ResolverUbicacion --> UbicacionRepository
    GuardarEntrada --> UbicacionRepository
    GuardarEntrada --> EntradaRepository

    SqliteUbicacionRepository ..|> UbicacionRepository
    SqliteEntradaRepository ..|> EntradaRepository
    SqliteUbicacionRepository --> AppDatabase
    SqliteEntradaRepository --> AppDatabase
    GeolocatorLocationService ..|> LocationService
    ImagePickerMediaService ..|> MediaService
    SpeechToTextService ..|> SpeechService
    UrlMapLauncher ..|> MapLauncher

    class AppContainer
    AppContainer ..> SqliteUbicacionRepository : crea
    AppContainer ..> GuardarEntrada : crea
    AppRouter --> AppContainer
    AppRouter ..> UbicacionesListScreen
    AppRouter ..> UbicacionDetailScreen
    AppRouter ..> NuevaEntradaScreen
    NuevaEntradaScreen --> GuardarEntrada
    NuevaEntradaScreen --> ResolverUbicacion
    NuevaEntradaScreen --> LocationService
    NuevaEntradaScreen --> MediaService
    NuevaEntradaScreen --> SpeechService
    UbicacionDetailScreen --> EntradaRepository
    UbicacionDetailScreen --> MapLauncher
    UbicacionesListScreen --> UbicacionRepository
```

## Flujo de datos — guardar una entrada

```mermaid
sequenceDiagram
    actor T as Técnico
    participant UI as NuevaEntradaScreen
    participant GPS as LocationService
    participant R as ResolverUbicacion
    participant G as GuardarEntrada
    participant DB as SQLite

    T->>UI: Abre "Nueva entrada"
    UI->>GPS: obtenerPosicionActual()
    GPS-->>UI: Coordenadas
    UI->>R: call(coordenadas)
    R->>DB: SELECT ubicaciones
    R-->>UI: Ubicación dentro del radio / null
    T->>UI: Foto (cámara/galería) + dictado
    T->>UI: Guardar
    UI->>G: call(coords, texto, imagen, ubicación?)
    alt No hay ubicación cercana
        G->>DB: INSERT ubicaciones
    end
    G->>DB: INSERT entradas
    G->>DB: UPDATE portada (si es la primera foto)
    G-->>UI: Entrada
    UI-->>T: Regresa a la lista (recarga con FutureBuilder)
```

## Principios SOLID aplicados

- **S** — cada clase tiene una responsabilidad: repositorios persisten, servicios hablan con el hardware, casos de uso aplican reglas, pantallas muestran.
- **O** — se puede cambiar SQLite por otra persistencia creando otra implementación del repositorio, sin tocar dominio ni UI.
- **L** — cualquier implementación de `LocationService` (real o falsa para pruebas) funciona igual en la pantalla.
- **I** — un servicio por gadget, en lugar de una interfaz "Dispositivo" gigante.
- **D** — dominio y UI dependen de interfaces; solo `AppContainer` conoce las clases concretas, y las pantallas reciben dependencias por constructor.

## Vista de implementación (spec 006 · proyecto final)

Qué se ejecuta dónde y cómo se comunican las piezas. Los registros (fotos, notas,
coordenadas) se quedan en el teléfono; al servidor solo llega la constancia de los
reportes enviados (D-033).

```mermaid
flowchart LR
    subgraph Tel["📱 Teléfono Android · app Flutter (bitacora_campo)"]
        direction TB
        UI["presentation/<br/>pantallas y widgets"]
        DOM["domain/<br/>entidades · casos de uso · interfaces"]
        DATA["data/<br/>repositorios SQLite · servicios"]
        UI --> DOM
        DATA -. implementa .-> DOM
        SQL[("SQLite<br/>bitacora_campo.db<br/>ubicaciones · entradas · fotos ·<br/>observaciones · ajustes · reportes_emitidos")]
        FS[["Carpeta privada<br/>fotos · PDF temporales"]]
        HW{{"Gadgets<br/>GPS · cámara · micrófono"}}
        DATA --> SQL
        DATA --> FS
        DATA --> HW
    end

    subgraph Srv["🖥️ Servidor · Docker Compose"]
        direction TB
        subgraph Api["contenedor api · NestJS 11 (:3000)"]
            CTRL["ReportesController<br/>VerificacionController"]
            SVC["ReportesService<br/>RN-10 · RN-13"]
            REPO["ReportesRepository<br/>SQL parametrizado (pg)"]
            CTRL --> SVC --> REPO
        end
        PG[("contenedor db · PostgreSQL 16<br/>tecnicos · reportes")]
        REPO -->|TCP 5432| PG
    end

    DATA -->|"HTTP/JSON<br/>POST /api/reportes<br/>GET /api/tecnicos/:id/reportes"| CTRL
    Cliente["🌐 Navegador del cliente"] -->|"GET /verificar/:codigo"| CTRL
    DATA -. "solo al compartir:<br/>PDF o mensaje" .-> Apps["Apps del sistema<br/>WhatsApp · correo"]
```

| Artefacto | Tecnología | Dónde |
|---|---|---|
| App móvil | Flutter / Dart 3, sqflite, http | `lib/` |
| Base local | SQLite (esquema v5) | `lib/data/db/app_database.dart` |
| Servicio web | NestJS 11 (TypeScript) | `api/src/` |
| Base del servidor | PostgreSQL 16 | `api/db/01_esquema.sql` |
| Orquestación | Docker Compose | `api/docker-compose.yml` |

### Flujo — enviar un reporte y registrar su constancia

```mermaid
sequenceDiagram
    actor T as Técnico
    participant UI as CompartirScreen
    participant C as CompartirEvidencia
    participant R as RegistrarReporte
    participant L as SQLite (reportes_emitidos)
    participant API as API NestJS
    participant PG as PostgreSQL

    T->>UI: Próxima visita, garantía → Enviar
    UI->>C: call(paquete)
    C->>C: validarDatosReporte (RN-10, RN-11)
    C->>C: folio + código de verificación
    C->>UI: PDF → menú de compartir
    alt Enviado
        C->>R: constancia (solo datos de portada)
        R->>L: INSERT (pendiente)
        R->>API: POST /api/reportes
        API->>PG: INSERT tecnicos / reportes (transacción)
        alt Respuesta 200/201
            R->>L: UPDATE registrado = 1
        else Sin conexión
            Note over R,L: queda pendiente; se reintenta en "Reportes emitidos"
        end
    end
```
