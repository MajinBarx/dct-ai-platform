# Usar AI Platform Control

[English](../player-guide.md) · [Deutsch](../de/player-guide.md) · [Français](../fr/player-guide.md) · **Español**

Usa una partida individual de prueba que puedas descartar. La versión experimental de jugabilidad para Windows está pensada para la compilación **27358307** de DataCenter Tycoon y DCT ModKit **0.3.0 o posterior** con UE4SS.

1. Cierra el juego. Importa `PlatformProbe-v0.2.2.zip` desde [GitHub Releases](https://github.com/jcodog/dct-ai-platform/releases/tag/PlatformProbe-v0.2.2) en DCT Launcher. Sustituye a AI Token Diagnostics. La DLL ya está incluida.
2. Activa el mod, aprueba sus cambios de código en el lanzador y reinicia el juego. Entra en Company > Systems > AI Platform, elige un modelo entrenado y ajusta **Assigned production**.
3. Asigna ahí un rack inactivo o un grupo. También puedes elegir **AI Platform** en **Mode** del rack o en **Agent Ops > Compute**. El control **Group** sigue gestionando la pertenencia al grupo. Termina primero los proyectos activos. Cambiar desde Mining o Cloud puede requerir esperar a que el juego complete la transición. Elige un modo nativo para cancelar o quitar la asignación.
4. Pon a funcionar la plataforma cuando haya demanda de clientes. Compara los abonos a la reserva, el gasto y las solicitudes atendidas por el juego. El mensaje `Verified live rack split and platform payment instructions` indica que el mod está listo, no que las cuentas cuadren en tu partida.

Conserva las marcas AI visibles en los nombres de los racks asignados. Quita las asignaciones antes de desinstalar para que el mod pueda restaurar los nombres y fijaciones originales. La reserva y los totales de gasto se reinician al recargar o cambiar de mapa. Si no está disponible el desvío, los controles nativos o un saldo que sube no demuestran que el mod funcione.

## Versiones anteriores de diagnóstico

La antigua versión AI Token Diagnostics es de solo lectura. Ctrl+F2 inicia o detiene el seguimiento; su página opcional de Company está desactivada por defecto. Ctrl+F3 guarda una captura de los datos en `UE4SS.log`. El seguimiento indica el origen de los abonos observados, no el rack. Un cambio en el saldo sin un evento observado no demuestra que se haya abonado producción de un rack. Instala solo una versión a la vez: ambas usan el identificador `PlatformProbe`.
