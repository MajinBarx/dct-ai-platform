# AI Platform Control

[English](../../README.md) · [Deutsch](../de/README.md) · [Français](../fr/README.md) · **Español**

AI Platform Control es un mod experimental de jugabilidad para DataCenter Tycoon, creado por JCoNet LTD. Su objetivo es convertir AI Platform en un cuarto modo de trabajo independiente junto a Projects, Mining y Cloud, seleccionable tanto en los racks como en los grupos. Asigna racks o grupos, elige un modelo entrenado y envía parte de su producción a una reserva separada. La plataforma debe atender solicitudes con esa reserva, sin gastar los tokens de la empresa ni contar dos veces la misma producción.

Previsto: solo los racks asignados y operativos fijan la capacidad de AI Platform. La demanda normal de los clientes puede superar ese límite. La plataforma debe mostrar la demanda sin atender y pedir que se asignen más racks. Los racks cuya capacidad no haga falta deben quedarse inactivos y no generar tokens.

[Versiones experimentales](https://github.com/jcodog/dct-ai-platform/releases) | [Qué queremos construir](design.md) | [Instalación y pruebas seguras](player-guide.md) | [Hoja de ruta y comprobaciones](roadmap.md) | [Guía de mantenimiento](releases.md)

## Estado

| Área | Estado |
| --- | --- |
| Selectores de cuatro opciones | En 0.2.2 aparece AI Platform en el selector del rack y en el de grupos de Agent Ops > Compute. Es una solución provisional gestionada por el mod: el juego sigue guardando un rack inactivo y fijado en Projects |
| Cuarto modo de trabajo independiente | Pendiente. Tener cuatro opciones en la interfaz no convierte AI Platform en un modo independiente dentro del juego |
| Company > Systems > AI Platform y reparto del 0 al 100 % | Implementados. Quedan por probar en juego los estados vacíos al inicio, la fluidez con partidas grandes y la navegación |
| Selección de modelo y servicio de solicitudes | El selector cambia el modelo entrenado activo en el juego. No se ha verificado un cambio observable en el servicio en condiciones comparables |
| Reparto por rack y gasto independiente de la plataforma | Implementados en una DLL específica para una compilación del juego. Pruebas automatizadas superadas. Falta verificar el flujo real de tokens, el servicio nativo y los ingresos |
| Guardado y recarga | Las asignaciones se identifican con marcas en el nombre de los racks. La persistencia aún no es fiable: la reserva y los contadores de gasto se reinician al recargar o cambiar de mapa |
| Multijugador y catálogo | El manifiesto solo admite al anfitrión. No se ha confirmado el comportamiento en multijugador ni la aprobación de esta versión de jugabilidad |

El ZIP actual de jugabilidad para Windows incluye una DLL y requiere aprobar los cambios de código. Sustituye a la antigua versión de solo lectura AI Token Diagnostics, con el mismo identificador `PlatformProbe`. [En qué se diferencian las dos versiones](player-guide.md#versiones-anteriores-de-diagnóstico)

Ambos proyectos son experimentales. Un ZIP publicado y unas pruebas automatizadas aprobadas no demuestran el funcionamiento en juego, el rendimiento ni el multijugador. Publicar en GitHub no equivale a obtener la aprobación del catálogo de DCT Launcher.
