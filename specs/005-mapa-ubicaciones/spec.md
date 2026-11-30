# Feature Specification: Mapa de mis ubicaciones

**Feature Branch**: `005-mapa-ubicaciones`

**Created**: 2026-11-17

**Status**: Draft

**Input**: User description: "podemos mejorar la parte o vista de mis ubicaciones y mejor poner un mapa interactivo más sencillo para la visualización de puntos de las sesiones [y] la dirección"

## Contexto

Hoy "Mis ubicaciones" es una lista de nombres con coordenadas en grados. Para un
técnico que visita domicilios, obras o propiedades, las coordenadas no dicen nada:
lo que reconoce es *dónde está* el lugar y *cuál es su dirección*. El único mapa vive
escondido dentro de cada lugar y muestra un solo punto. Esta función pone todos los
lugares en un mapa sencillo, cada uno con su dirección legible, para encontrar un
lugar por su posición y abrir su bitácora en un toque.

Cada punto del mapa es una **ubicación** (no una visita suelta), conforme al principio
"la ubicación es la llave de memoria"; el número de visitas se muestra en el punto.

**Fuera de alcance**: rutas o indicaciones para llegar (se delega a la app de mapas),
mapas descargados para usar sin internet, buscar direcciones para crear lugares nuevos,
mover o editar la posición de un lugar desde el mapa, agrupar puntos por fecha o
cliente, mostrar la posición del usuario en tiempo real con seguimiento continuo.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ver todos mis lugares en un mapa (Priority: P1)

El técnico abre "Mis ubicaciones" y ve un mapa con un punto por cada lugar registrado,
encuadrado para que todos quepan en pantalla. Puede acercar, alejar y desplazar el
mapa con los dedos. Al tocar un punto aparece una tarjeta con la foto de portada, el
nombre, la dirección, cuántas visitas tiene y cuándo fue la última; al tocar la tarjeta
se abre la bitácora de ese lugar.

**Why this priority**: Es el cambio pedido: reconocer los lugares por su posición en
vez de por una lista de coordenadas. Por sí solo ya aporta valor.

**Independent Test**: Con 3 lugares registrados en zonas distintas (por ejemplo con el
script de ubicaciones simuladas), abrir "Mis ubicaciones", comprobar que aparecen 3
puntos visibles a la vez, tocar uno y llegar a su bitácora.

**Acceptance Scenarios**:

1. **Given** 3 lugares registrados, **When** el técnico abre "Mis ubicaciones", **Then** ve el mapa con 3 puntos y todos caben en pantalla sin moverlo.
2. **Given** el mapa abierto, **When** el técnico toca un punto, **Then** aparece una tarjeta con foto, nombre, dirección, número de visitas y fecha de la última visita.
3. **Given** la tarjeta de un lugar, **When** el técnico la toca, **Then** se abre la bitácora de ese lugar; al volver, el mapa conserva el encuadre que tenía.
4. **Given** un solo lugar registrado, **When** se abre el mapa, **Then** queda centrado en ese lugar con un acercamiento de nivel calle.
5. **Given** dos lugares a pocos metros entre sí, **When** el técnico mira el mapa alejado, **Then** se distinguen como un grupo con el número de lugares y al acercarse se separan en puntos individuales.

---

### User Story 2 - Ver la dirección de cada lugar (Priority: P1)

En lugar de solo coordenadas, cada lugar muestra su dirección legible (calle, número,
colonia, ciudad) en la tarjeta del mapa, en la lista y en el encabezado de su
bitácora. La dirección se obtiene una sola vez y queda guardada en el teléfono.

**Why this priority**: Es la otra mitad de lo pedido ("la dirección"); sin ella el mapa
solo cambia la forma de mostrar el mismo dato poco útil.

**Independent Test**: Crear una entrada en una ubicación simulada conocida (Zócalo),
abrir el mapa y verificar que la tarjeta muestra una dirección de la Ciudad de México;
después apagar internet, reabrir la app y verificar que la dirección sigue visible.

**Acceptance Scenarios**:

1. **Given** un lugar nuevo y el teléfono con internet, **When** se registra la primera entrada, **Then** en pocos segundos el lugar muestra su dirección legible.
2. **Given** un lugar con dirección ya obtenida, **When** el teléfono no tiene internet, **Then** la dirección se sigue mostrando.
3. **Given** un lugar creado sin internet, **When** la app vuelve a tener conexión, **Then** la dirección se obtiene sola la siguiente vez que se abre "Mis ubicaciones".
4. **Given** que no se pudo obtener la dirección, **When** el técnico ve el lugar, **Then** se muestran las coordenadas como hoy, sin mensaje de error.
5. **Given** lugares creados antes de esta función, **When** se abre "Mis ubicaciones" con internet, **Then** también obtienen su dirección.

---

### User Story 3 - Cambiar entre mapa y lista (Priority: P2)

Un control en la parte superior permite pasar del mapa a la lista y de vuelta. La
lista conserva su orden por actividad más reciente y ahora muestra la dirección y el
número de visitas en lugar de las coordenadas. La app recuerda la última vista
elegida.

**Why this priority**: La lista sigue siendo la forma más rápida de llegar al lugar
más reciente y la única útil sin internet cuando el mapa no tiene fondo; el mapa la
complementa, no la elimina.

**Independent Test**: Cambiar a la lista, cerrar la app, reabrirla y verificar que abre
en la lista; cambiar al mapa y verificar lo mismo.

**Acceptance Scenarios**:

1. **Given** la vista de mapa, **When** el técnico elige "Lista", **Then** ve los lugares ordenados por actividad reciente con foto, nombre, dirección y número de visitas.
2. **Given** que la última vista usada fue la lista, **When** se reabre la app, **Then** "Mis ubicaciones" abre en la lista.
3. **Given** cualquiera de las dos vistas, **When** el técnico guarda una entrada nueva, **Then** al volver la vista refleja el cambio (punto nuevo o lugar movido al inicio).

---

### User Story 4 - Ubicarme en el mapa (Priority: P3)

Un botón "Mi ubicación" centra el mapa en la posición actual del técnico y la marca
con un punto distinto al de los lugares, para ver qué lugares registrados tiene cerca.

**Why this priority**: Útil en campo, pero no indispensable para encontrar un lugar
registrado.

**Independent Test**: Simular la ubicación en Bellas Artes con lugares en el Zócalo y
Coyoacán, pulsar "Mi ubicación" y verificar que el mapa se centra en Bellas Artes con
un marcador propio.

**Acceptance Scenarios**:

1. **Given** el permiso de ubicación concedido, **When** el técnico pulsa "Mi ubicación", **Then** el mapa se centra en su posición con un marcador distinguible de los lugares.
2. **Given** el permiso negado o el GPS apagado, **When** pulsa "Mi ubicación", **Then** ve un mensaje con la acción para resolverlo y el mapa sigue usable.

---

### Edge Cases

- **Sin lugares**: el mapa no se muestra vacío; aparece el mensaje actual de "Aún no tienes lugares" con el botón para crear la primera entrada.
- **Sin internet**: el fondo del mapa puede no cargar; los puntos y sus tarjetas siguen funcionando y se ofrece cambiar a la lista.
- **Muchos lugares (más de 100)**: los puntos cercanos se agrupan y el mapa sigue respondiendo con fluidez.
- **Lugares muy distantes** (por ejemplo Ciudad de México y Mountain View): el encuadre inicial los incluye a todos aunque quede muy alejado.
- **Dirección incompleta** (zona rural sin calle): se muestra lo que haya (colonia, municipio, estado); si no hay nada útil, las coordenadas.
- **Varios lugares en la misma dirección** (departamentos de un edificio): cada uno conserva su nombre; la dirección puede repetirse.
- **Un lugar se elimina** desde su bitácora: al volver desaparece del mapa y de la lista.
- **El servicio de direcciones no responde o limita las consultas**: se reintenta más tarde sin bloquear la vista ni mostrar errores repetidos.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: "Mis ubicaciones" MUST ofrecer una vista de mapa interactivo con un punto por cada ubicación registrada.
- **FR-002**: El mapa MUST permitir acercar, alejar y desplazar con gestos; la rotación queda deshabilitada para mantenerlo sencillo.
- **FR-003**: Al abrirse, el mapa MUST encuadrar todos los lugares; con un solo lugar, MUST centrarse en él a nivel calle.
- **FR-004**: Los puntos cercanos entre sí MUST agruparse mostrando cuántos lugares contienen cuando no se distinguirían a ese acercamiento; tocar un grupo MUST acercar el mapa hasta separarlos.
- **FR-005**: Tocar un punto MUST mostrar una tarjeta con foto de portada, nombre, dirección (o coordenadas si no hay), número de visitas y fecha de la última actividad.
- **FR-006**: Tocar la tarjeta MUST abrir la bitácora del lugar; al volver, el mapa MUST conservar su encuadre y reflejar los cambios hechos.
- **FR-007**: El sistema MUST obtener automáticamente la dirección legible de cada ubicación que no la tenga, cuando haya internet, y guardarla en el teléfono para no volver a pedirla.
- **FR-008**: La dirección MUST mostrarse en la tarjeta del mapa, en la lista y en el encabezado de la bitácora del lugar; sin dirección, se muestran las coordenadas.
- **FR-009**: No poder obtener una dirección MUST NOT mostrar errores ni bloquear la vista; se reintenta en la siguiente apertura de "Mis ubicaciones".
- **FR-010**: Las consultas de dirección MUST enviar únicamente las coordenadas del lugar (nunca nombre, notas ni fotos) y respetar los límites de uso del servicio (no más de una consulta por segundo).
- **FR-011**: "Mis ubicaciones" MUST permitir cambiar entre mapa y lista con un solo toque, y MUST recordar la última vista elegida entre sesiones.
- **FR-012**: La lista MUST mantener el orden por actividad más reciente y mostrar foto, nombre, dirección y número de visitas.
- **FR-013**: Sin lugares registrados, ambas vistas MUST mostrar el estado vacío con la acción "Nueva entrada".
- **FR-014**: Sin internet, los puntos y tarjetas MUST seguir funcionando aunque no cargue el fondo del mapa, y la vista MUST indicar que el fondo no está disponible y ofrecer pasar a la lista.
- **FR-015**: Un botón "Mi ubicación" MUST centrar el mapa en la posición actual con un marcador distinto al de los lugares; si no hay permiso o GPS, MUST mostrar un mensaje con salida y dejar el mapa usable.
- **FR-016**: El botón "Nueva entrada" MUST seguir disponible en ambas vistas con el comportamiento actual (abre la bitácora del lugar al guardar).
- **FR-017**: El mapa MUST mostrar la atribución del proveedor del fondo del mapa y del servicio de direcciones.

### Key Entities

- **Ubicación** (existente): se agrega su **dirección legible** (texto, opcional) y el momento en que se obtuvo. Las coordenadas siguen siendo la referencia; la dirección es solo para mostrar.
- **Resumen de lugar en el mapa**: lo que se muestra en un punto o tarjeta: ubicación, número de visitas, fecha de última actividad. Se calcula a partir de las entradas y observaciones existentes; no se guarda.
- **Preferencia de vista**: la última vista elegida (mapa o lista), guardada en los ajustes del teléfono.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Con 10 lugares registrados, el técnico encuentra y abre la bitácora de un lugar indicado por su zona en menos de 10 segundos y con no más de 3 toques.
- **SC-002**: Con internet, el 90 % de los lugares en zona urbana muestra una dirección con calle y colonia en menos de 5 segundos después de abrir "Mis ubicaciones".
- **SC-003**: El mapa con 200 lugares abre en menos de 2 segundos y se desplaza sin saltos perceptibles en un teléfono de gama media.
- **SC-004**: Sin internet, el 100 % de los lugares con dirección ya obtenida la siguen mostrando, y la app no muestra ningún error.
- **SC-005**: Ninguna consulta de dirección contiene datos distintos de las coordenadas (verificable inspeccionando el tráfico de red).
- **SC-006**: En una prueba con 3 usuarios, al menos 2 prefieren la nueva vista sobre la lista anterior para ubicar un lugar.

## Assumptions

- La dirección se obtiene de un servicio público y gratuito a partir de las coordenadas (geocodificación inversa); salen a la red solo las coordenadas del lugar. Esto se documenta conforme al principio II de la constitución, igual que el fondo del mapa (D-007), que ya se descarga de internet.
- Se reutiliza el mapa ya aprobado en el proyecto y su proveedor de fondo; no se descargan mapas para uso sin conexión.
- La dirección no se edita a mano en esta spec; si el servicio devuelve una dirección imprecisa, el nombre del lugar sigue siendo el identificador principal.
- La dirección no se agrega al reporte ni al mensaje de compartir (spec 003) en esta spec; queda como seguimiento.
- La vista predeterminada en la primera apertura es el mapa, porque es la mejora pedida; la lista queda a un toque.
- Agregar la dirección requiere una migración de la base local que conserve todos los datos existentes.
- La prueba en el emulador usa el script `tool/simular_ubicacion.ps1` para crear lugares en zonas conocidas.
