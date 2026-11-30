# Research: 006-registro-reportes

Decisiones técnicas de la spec 006. Formato: Decisión / Justificación / Alternativas.

## D-033 · Registrar constancias, no la bitácora (principio II)

- **Decisión**: El servidor guarda solo metadatos de los reportes formales enviados:
  código, folio, fecha, nombre del lugar, conteo de entradas y fotos, próxima visita,
  garantía, coordenadas (solo si el técnico las incluyó) y datos del responsable.
- **Justificación**: El principio II dice que los registros se guardan solo en el
  dispositivo y que lo que sale a la red se documenta. El reporte ya sale del teléfono
  por decisión del técnico (spec 003); registrar sus datos de portada no expone nada que
  el técnico no haya decidido entregar. Fotos y notas siguen viviendo solo en el teléfono.
- **Alternativas**: Sincronizar ubicaciones y entradas (rechazada: viola el principio II
  y la spec 001 deja fuera la sincronización); respaldo en la nube (rechazada: mismo
  motivo, y las fotos harían pesado el servidor).

## D-034 · Código de verificación generado en el teléfono

- **Decisión**: Cada reporte formal recibe un código de 8 caracteres `XXXX-XXXX`
  generado con `Random.secure()` sobre un alfabeto sin caracteres ambiguos
  (`ABCDEFGHJKLMNPQRSTUVWXYZ23456789`). Se imprime en el pie del PDF.
- **Justificación**: El PDF se debe poder generar sin internet (spec 003, SC-002), así
  que el código no puede depender del servidor. 32⁸ ≈ 1.1 × 10¹² combinaciones hacen
  despreciable una colisión y difícil adivinar códigos.
- **Alternativas**: Código asignado por el servidor (rechazada: rompe el modo sin
  conexión); UUID completo (rechazada: muy largo para dictarlo o escribirlo a mano).
  Esto retoma la "verificación" que la spec 003 dejó fuera de alcance: allí se decidió
  que bastaban folio y fecha *para esa versión*; aquí el registro lo hace posible sin
  firmas ni huellas de las fotos.

## D-035 · Identificador anónimo del dispositivo en lugar de cuentas

- **Decisión**: La primera vez que se registra una constancia se genera un UUID v4 y se
  guarda en la tabla `ajustes` (`dispositivo.id`). El servidor agrupa los reportes por
  ese identificador.
- **Justificación**: El técnico usa un solo dispositivo (spec 001) y no hay requisito de
  cuentas. Agregar contraseñas sería sumar datos sensibles y alcance (principio V).
- **Alternativas**: Login con correo (rechazada por alcance). Riesgo conocido: quien
  conozca el UUID puede leer la lista de ese dispositivo; aceptable para la entrega y
  documentado en la spec.

## D-036 · Registrar solo cuando el reporte se envía

- **Decisión**: La constancia se crea solo si el menú de compartir devuelve "enviado".
- **Justificación**: La constancia afirma que el reporte fue *entregado*. Si el técnico
  cancela, el folio ya se consumió (D-020), pero no hubo entrega.
- **Alternativas**: Registrar al generar (rechazada: llenaría el servidor de reportes
  nunca entregados).

## D-037 · Cola local de constancias pendientes (esquema v5)

- **Decisión**: Tabla `reportes_emitidos` en SQLite con columna `registrado` (0/1).
  `RegistrarReporte` guarda primero en local y luego intenta el `POST`; si falla, la fila
  queda pendiente. `ConsultarReportes` reintenta las pendientes antes de consultar.
- **Justificación**: Offline primero (principio II) y "ningún gadget rompe la app"
  (principio IV): el envío del reporte nunca falla por el servidor. Esta tabla también es
  la vista sin conexión de "Reportes emitidos".
- **Alternativas**: Reintento en segundo plano con WorkManager (rechazada: paquete y
  permisos extra para una entrega escolar; YAGNI).

## D-038 · Paquete `http` para consumir la API

- **Decisión**: Agregar `http: ^1.2.2`, con timeout de 8 segundos por petición.
- **Justificación**: Es el cliente oficial del equipo de Dart, sin dependencias nativas;
  alcanza para dos endpoints JSON. Queda aprobado aquí según la constitución.
- **Alternativas**: `dio` (rechazada: interceptores y demás no se necesitan).

## D-039 · Backend NestJS + PostgreSQL con SQL explícito

- **Decisión**: API en NestJS 11 (TypeScript) con `pg` y consultas parametrizadas, sin
  ORM. El esquema vive en `api/db/01_esquema.sql`, que Docker ejecuta al crear la base.
  Validación de entrada con `class-validator`.
- **Justificación**: El script SQL es un entregable y queda como única fuente de verdad
  del esquema. La arquitectura en módulos/controladores/servicios de NestJS replica las
  capas de la app (controlador = presentación, servicio = reglas, repositorio = datos).
- **Alternativas**: TypeORM con `synchronize` (rechazada: esconde el esquema); Express
  sin estructura (rechazada: menos claro para explicar en el video).

## D-040 · URL de la API configurable y HTTP en desarrollo

- **Decisión**: `const String.fromEnvironment('API_URL', defaultValue:
  'http://10.0.2.2:3000')`. En Android se permite tráfico HTTP sin cifrar solo para
  desarrollo (`android:usesCleartextTraffic="true"`).
- **Justificación**: `10.0.2.2` es la computadora vista desde el emulador; en un
  teléfono físico se pasa `--dart-define=API_URL=http://<IP-de-la-PC>:3000`.
- **Alternativas**: HTTPS con certificado local (rechazada por complejidad en la demo).
  En producción se quitaría `usesCleartextTraffic` y se usaría HTTPS.

## D-041 · Próxima visita y garantía en el reporte formal

- **Decisión**: Dos campos opcionales en la sección del reporte: "Próxima visita
  sugerida" con `showDatePicker` (de mañana a 2 años) y "Garantía (días)" con teclado
  numérico y `FilteringTextInputFormatter.digitsOnly`. La regla (0–3650 días; fecha
  posterior al día de emisión) vive en el dominio (`PaqueteEvidencia.validarDatosReporte`).
  No se guardan como preferencia: son de cada reporte.
- **Justificación**: Responden al problema de origen (los técnicos regresan a los mismos
  lugares) y dan formalidad al documento; además cubren los campos de fecha y numérico
  que pide la entrega.
- **Alternativas**: Guardar la próxima visita en la ubicación para recordatorios
  (rechazada: agenda y recordatorios están fuera de alcance en la spec 001).
