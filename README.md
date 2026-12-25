# PlayM 3D Studio — Native Desktop Host

Contenedor nativo de Windows (x64) basado en **WebView2** (Chromium) que ejecuta **PlayM 3D Studio** (`https://playm.com.mx/App/`) en una ventana dedicada, sin barras de navegador, con la URL compilada directamente en el binario (sin depender de archivos `.ini` externos).

El repositorio mantiene **dos implementaciones alineadas**:
- **`src/` (C11 + Win32/COM):** runtime modular compilable directamente en Windows con MinGW-w64 (`build.bat`).
- **`*.blood` (Blood):** implementación equivalente compilable desde Linux con `./compilar.sh`.

## Arquitectura (`src/`)

```text
wWinMain (main.c)
   ├── playm_perf_build_chromium_args (perf.c)   ── GPU, zero-copy, raster threads, sin throttling
   ├── CoInitializeEx (STA)
   ├── playm_window_register / create (window.c) ── WNDCLASSEXW, DWM dark mode, WM_DPICHANGED, fullscreen
   ├── playm_perf_set_execution_keepalive        ── evita suspensión mientras el estudio está abierto
   └── playm_webview_start (webview_host.c)
           ├── LoadLibraryW(WebView2Loader.dll)
           ├── playm_com_create (com_bridge.c)   ── adaptadores COM con vtable explícita y ref-counting
           ├── harden_webview                    ── desactiva DevTools, barra de estado, menú contextual, zoom
           ├── Navigate(PLAYM_TARGET_URL)        ── URL fijada en src/config.h
           ├── playm_perf_boost_process_tree     ── HIGH_PRIORITY_CLASS + ProcessPowerThrottling desactivado
           └── on_process_failed                 ── recarga automática si cae el renderer
```

| Módulo | Responsabilidad |
|---|---|
| `src/config.h` | Constantes en tiempo de compilación, URL destino (`PLAYM_TARGET_URL`), flags y atajos |
| `src/runtime.h` | Estado global (`PlaymAppState`), configuración de Chromium y estado de pantalla completa |
| `src/com_bridge.h` / `.c` | Fábrica de objetos COM (`IUnknown` con `InterlockedIncrement`/`Decrement`), `QueryInterface` y asignación `CoTaskMem` UTF-16 |
| `src/perf.h` / `.c` | Construcción de argumentos de Chromium, enumeración `Toolhelp32`, prioridad alta y desactivación de `ProcessPowerThrottling` |
| `src/window.h` / `.c` | Ventana Win32, barra oscura DWM, DPI dinámico (`PerMonitorV2`), tamaño mínimo y pantalla completa sin bordes |
| `src/webview_host.h` / `.c` | Carga dinámica de `WebView2Loader.dll`, endurecimiento del entorno, despacho de teclas, pantalla completa web y apagado ordenado |
| `src/diagnostics.h` / `.c` | Registro estructurado con timestamp (`OutputDebugStringW`), formato `HRESULT` y diálogos de diagnóstico |
| `src/main.c` | Orquestación de arranque, bucle de mensajes y liberación ordenada de recursos |

## Estructura del repositorio

```text
visor-juego/
├── src/                  # Runtime nativo modular en C11 (Windows / MinGW-w64)
├── win/                  # Icono, manifiesto PerMonitorV2, visor.rc y arranque de Blood
├── VisorJuego/           # Salida lista para ejecutar (PlayM 3D Studio.exe + WebView2Loader.dll)
├── build.bat             # Script de compilación en Windows (MinGW-w64)
├── compilar.sh           # Script de compilación cruzada desde Linux (Blood)
├── main.blood            # Punto de entrada Blood (URL fijada a https://playm.com.mx/App/)
├── ajustes.blood         # Configuración y argumentos de Chromium (Blood)
├── ajustes_tests.blood   # Pruebas unitarias (blood test)
├── windows.blood         # Declaraciones Win32/COM (Blood)
├── package.blood         # Manifiesto de paquete Blood
├── .gitattributes
└── .gitignore
```

## Compilar en Windows (MinGW-w64)

Requisitos: `gcc` (MinGW-w64 x86_64) y `windres` en `PATH`.

```bat
build.bat
```

Salida: `VisorJuego\PlayM 3D Studio.exe` (~60 KB, enlazado únicamente contra DLLs del sistema: `dwmapi`, `GDI32`, `KERNEL32`, `msvcrt`, `ole32`, `SHELL32`, `USER32`).

## Compilar desde Linux (Blood)

```bash
blood test
./compilar.sh
```

## Uso y atajos

Coloca `PlayM 3D Studio.exe` junto a `WebView2Loader.dll` (Windows 10/11 de 64 bits con Microsoft Edge WebView2 Runtime). La sesión y caché se almacenan en `%LOCALAPPDATA%\VisorJuego`.

| Tecla | Acción |
|---|---|
| `F11` o `Alt+Intro` | Alternar pantalla completa sin bordes |
| `F5` | Recargar la aplicación |
