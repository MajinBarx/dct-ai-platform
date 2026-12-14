# Qué debe hacer AI Platform Control

[English](../design.md) · [Deutsch](../de/design.md) · [Français](../fr/design.md) · **Español**

AI Platform debe ser un cuarto modo de trabajo independiente junto a Mining, Projects y Cloud. El juego debe poner un rack asignado a trabajar para AI Platform, no limitarse a cambiar la etiqueta de un rack de Projects inactivo. La plataforma solo debe usar la producción que le asignes. La elección de modelo debe cambiar cómo atiende las solicitudes.

## Asignación de modos de trabajo

- Ofrece un selector único con cuatro modos en el rack y otro para grupos en Agent Ops > Compute. Un rack no debe aparecer asignado a otro modo a la vez. Resuelve los conflictos con los trabajos nativos activos y muestra las transiciones pendientes en lugar de dar por hecho que el rack ya ha cambiado.
- Deja elegir un modelo entrenado y fijar el porcentaje de producción asignada que va a la plataforma. Muestra los racks asignados, el reparto, la reserva, el gasto y el rendimiento real del servicio.
- Conserva las asignaciones al cambiar de modelo y al recargar la partida, sin modificar otros racks en silencio. En la versión experimental, AI Platform es una opción que gestiona el mod y que usa racks de Projects inactivos y fijados, con marcas visibles en sus nombres. Esa solución provisional no es el cuarto modo terminado.

## Reglas de los tokens

El reparto solo se aplica a la producción de racks asignados. Con el 0 %, todo va a la empresa. Con el 100 %, toda la producción elegible va a la plataforma. La parte restante se abona a la empresa exactamente una vez. La producción no asignada, los bonos y los reembolsos deben quedar intactos. La plataforma solo gasta su reserva. Desconectar el último rack asignado debe cortar el suministro nuevo, pero la plataforma puede seguir gastando su reserva acumulada.

## Modelos, partidas y página Systems

Cambiar de modelo debe causar una diferencia medible en el servicio de solicitudes, no solo en el nombre o las estadísticas que muestra la interfaz. Usa la simulación nativa si ya produce esa diferencia. Compara modelos con los mismos racks asignados, el mismo reparto y una demanda similar. Registra por separado el gasto de la reserva y el servicio de solicitudes en el juego.

Las asignaciones, el modelo y el reparto deben conservarse al recargar. La reserva necesita reglas claras para el guardado y los cambios de mapa, de forma que no se pierdan ni dupliquen tokens en silencio. En 0.2.2, la reserva y los contadores de gasto se reinician al cambiar de mapa o recargar la partida.

Dale a AI Platform su propia página en Company > Systems. En una partida inicial sin modelo entrenado, sin plataforma o sin racks aptos, indica qué falta y qué puede hacer el jugador. Si no se puede desviar la producción, explica por qué en vez de quedarse en Loading o repetir avisos. Abrir la página, cambiar de vista y desplazarse debe seguir siendo fluido en partidas grandes, sin análisis de fondo mientras esté oculta.
