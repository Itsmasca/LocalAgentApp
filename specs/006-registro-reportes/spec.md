# Feature Specification: Registro de reportes emitidos

**Feature Branch**: `006-registro-reportes`

**Created**: 2026-11-28

**Status**: Implemented (pendiente de verificación en dispositivo)

**Input**: Proyecto final de Programación de dispositivos móviles: "Utilice servicios web
para registrar información en una base de datos [...] Implementar la funcionalidad para
consultar y mostrar la información contenida en la base de datos a través del consumo de
servicios web". Además, formularios con entrada numérica y selector de fecha.

## Contexto

La spec 003 resolvió *entregar* la evidencia: el técnico manda un reporte formal en PDF
con folio. Pero ese folio es solo un consecutivo del teléfono (D-020): quien recibe el
reporte (el cliente, un supervisor o una aseguradora) no tiene forma de comprobar que el
documento existe ni cuándo se emitió, y el técnico no tiene un registro de lo que ha
entregado fuera de su teléfono.

Esta función agrega un **registro de constancias** en un servidor. Cuando el técnico
envía un reporte formal, la app registra en el servidor los *datos del reporte* (folio,
código de verificación, fecha, nombre del lugar, cuántas entradas y fotos), nunca su
contenido. El técnico puede consultar sus reportes emitidos, y cualquiera con el código
impreso en el PDF puede verificar que el reporte fue registrado.

**Por qué esto y no sincronizar la bitácora**: la constitución (principio II) exige que
los registros se guarden solo en el dispositivo, y la spec 001 deja fuera la
sincronización y la coordinación de equipos. El reporte formal ya es el único punto
donde la información sale del teléfono por decisión del técnico (spec 003, US3); esta
función se cuelga de ese mismo punto y solo agrega metadatos, documentados en D-033.

El reporte también gana dos datos que el técnico de campo necesita: la **próxima visita
sugerida** (los técnicos regresan una y otra vez a los mismos domicilios, spec 001) y los
**días de garantía** del trabajo.

**Fuera de alcance**: subir fotos, notas u observaciones al servidor; cuentas de
usuario y contraseñas; panel web para supervisores; editar o anular un reporte ya
registrado; registrar los mensajes rápidos (solo reportes formales); datos del cliente
en el servidor (FR-017 de la spec 003 sigue vigente: no se guardan).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Registrar la constancia al enviar un reporte (Priority: P1)

El técnico genera un reporte formal y lo envía. La app registra la constancia en el
servidor y se lo confirma. El PDF lleva impreso un código de verificación.

**Why this priority**: Es la escritura en base de datos vía servicio web, y lo que da
valor a las demás historias.

**Independent Test**: Con el servidor encendido, enviar un reporte formal y consultar la
tabla `reportes` de Postgres: debe haber una fila con su folio y código.

**Acceptance Scenarios**:

1. **Given** el servidor disponible, **When** el técnico envía un reporte formal, **Then** ve "Evidencia compartida · constancia registrada" y la constancia queda en el servidor.
2. **Given** el teléfono sin internet, **When** envía un reporte formal, **Then** el reporte se genera y se comparte igual, y ve "La constancia se registrará cuando haya conexión".
3. **Given** que el técnico cancela el menú de compartir, **When** vuelve a la pantalla, **Then** no se registra ninguna constancia.
4. **Given** un reporte generado, **When** se abre el PDF, **Then** el pie muestra el código de verificación (`XXXX-XXXX`).

---

### User Story 2 - Consultar mis reportes emitidos (Priority: P1)

Desde el menú lateral, el técnico abre "Reportes emitidos" y ve la lista que devuelve el
servidor, del más reciente al más antiguo, con folio, lugar, fecha, contenido, próxima
visita y garantía. Al tocar uno ve el detalle con su código de verificación.

**Why this priority**: Es la consulta y visualización de la base de datos vía servicio
web, el otro requisito obligatorio.

**Independent Test**: Insertar dos reportes en la base con el script de datos de
prueba y abrir la pantalla: deben aparecer ambos, ordenados.

**Acceptance Scenarios**:

1. **Given** constancias registradas, **When** abre "Reportes emitidos", **Then** ve la lista del servidor ordenada por fecha de emisión descendente.
2. **Given** constancias pendientes en el teléfono, **When** abre la pantalla con conexión, **Then** primero se registran las pendientes y luego se muestra la lista completa.
3. **Given** el servidor no disponible, **When** abre la pantalla, **Then** ve las constancias guardadas en el teléfono con el aviso "Sin conexión con el servidor" y un botón Reintentar.
4. **Given** la lista, **When** toca un reporte, **Then** se abre el detalle de ese reporte.

---

### User Story 3 - Próxima visita y garantía en el reporte (Priority: P2)

En la pantalla del reporte formal, el técnico puede elegir con un calendario la fecha
sugerida de la próxima visita y escribir los días de garantía. Ambos aparecen en el PDF
y en la constancia.

**Why this priority**: Da formalidad al reporte y cubre los campos de fecha y numérico
de la entrega, pero el registro funciona sin ellos.

**Independent Test**: Generar un reporte con próxima visita y 30 días de garantía, y
verificar que el PDF y la constancia los muestran.

**Acceptance Scenarios**:

1. **Given** la pantalla del reporte, **When** pulsa "Próxima visita" y elige una fecha, **Then** la fecha aparece en el campo y en el PDF.
2. **Given** el campo de garantía, **When** escribe letras, **Then** el campo no las acepta (solo dígitos).
3. **Given** garantía mayor a 3650 días, **When** pulsa Enviar, **Then** ve "La garantía puede ser de máximo 3650 días." y no se genera nada.
4. **Given** ambos campos vacíos, **When** envía, **Then** el reporte se genera sin esas filas.

---

### User Story 4 - Verificar un reporte por su código (Priority: P3)

Quien recibió el reporte consulta `GET /api/verificar/{codigo}` (o una página sencilla
del servidor) y ve folio, fecha de emisión, lugar y quién lo emitió.

**Why this priority**: Es el valor de negocio para el cliente, pero se puede demostrar
con una llamada desde el navegador.

**Acceptance Scenarios**:

1. **Given** un código registrado, **When** se consulta, **Then** responde folio, fecha, lugar, contenido y responsable, **sin coordenadas**.
2. **Given** un código inexistente, **When** se consulta, **Then** responde 404 "No hay ningún reporte registrado con ese código".

### Edge Cases

- El mismo reporte se intenta registrar dos veces (reintento tras un corte): el servidor lo acepta una sola vez (idempotente por código).
- Sin datos del responsable: la constancia se registra igual, sin nombre.
- El servidor responde con error 4xx (datos inválidos): la constancia queda pendiente y se avisa; no se pierde.
- Próxima visita en el pasado: el calendario solo permite fechas a partir de mañana.
- Garantía 0: válida (trabajo sin garantía).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST generar en el teléfono un código de verificación único por reporte formal y mostrarlo en el pie del PDF.
- **FR-002**: System MUST registrar la constancia en el servidor solo cuando el reporte se envía (resultado "enviado").
- **FR-003**: System MUST guardar cada constancia en el teléfono antes de enviarla al servidor, marcada como pendiente hasta que el servidor la confirme.
- **FR-004**: System MUST NOT enviar al servidor fotos, textos de entradas, observaciones ni datos del cliente.
- **FR-005**: System MUST enviar coordenadas del lugar solo si "Incluir coordenadas" está activo.
- **FR-006**: El registro MUST ser idempotente por código de verificación.
- **FR-007**: Users MUST be able to consultar sus reportes emitidos desde el servidor, ordenados por fecha descendente.
- **FR-008**: System MUST reintentar las constancias pendientes al abrir "Reportes emitidos".
- **FR-009**: Sin conexión, la consulta MUST mostrar las constancias del teléfono y un aviso, nunca un error bloqueante (principio IV).
- **FR-010**: Users MUST be able to elegir la próxima visita con un selector de fecha (a partir de mañana, hasta 2 años) y escribir la garantía en días (0–3650, solo dígitos).
- **FR-011**: El servidor MUST exponer una verificación pública por código que no devuelva coordenadas.
- **FR-012**: El resumen previo al envío MUST avisar que se registrará una constancia (sin fotos ni notas).

### Key Entities

- **ConstanciaReporte**: código, folio, fecha de emisión, lugar, entradas, fotos, coordenadas opcionales, próxima visita opcional, garantía opcional, estado (pendiente / registrada).
- **Técnico (servidor)**: identificador anónimo del dispositivo y datos del responsable, si los capturó.

## Success Criteria *(mandatory)*

- **SC-001**: Registrar una constancia no agrega más de 2 segundos al envío con conexión normal.
- **SC-002**: Con modo avión, el reporte se genera y comparte igual que en la spec 003.
- **SC-003**: El 100 % de las constancias pendientes se registran al volver la conexión y abrir "Reportes emitidos".
- **SC-004**: Una inspección de la base de datos no encuentra fotos, notas ni datos del cliente.

## Assumptions

- El servidor corre en la computadora de desarrollo (Docker) y el emulador lo alcanza en `http://10.0.2.2:3000`; en un teléfono físico se usa la IP de la computadora con `--dart-define=API_URL=...`.
- Para la entrega no hay autenticación: el identificador del dispositivo es anónimo y aleatorio (D-035). Un despliegue real necesitaría cuentas o tokens.
