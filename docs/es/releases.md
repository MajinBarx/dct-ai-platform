# Mantener y empaquetar AI Platform Control

[English](../releases.md) · [Deutsch](../de/releases.md) · [Français](../fr/releases.md) · **Español**

Usa un entorno de compilación Windows con Visual Studio 2022 C++ Build Tools. Desde la raíz del repositorio, ejecuta `py -B tools/pack.py --gameplay --test-release-mode` para generar un ZIP de jugabilidad. Si Steam usa una biblioteca en otra ubicación, configura `DCT_ROOT` con la carpeta del juego. El empaquetador comprueba el ejecutable fijado y ejecuta las pruebas nativas de contabilidad. La DLL rechaza los ejecutables no compatibles. Sin `--gameplay`, el empaquetador local produce la antigua variante de diagnóstico.

Los pushes a `main` que no omitan CI y las ejecuciones manuales del flujo pueden publicar el ZIP de Windows como versión preliminar experimental. Mantén el formato `PlatformProbe-v<version>` para la etiqueta y el ZIP, y usa la misma versión en el manifiesto empaquetado. Usa `[skip ci]` si el commit solo cambia documentación y no debe generar otra versión. No publiques una versión estable hasta completar las [comprobaciones](roadmap.md) y la revisión de moderación.
