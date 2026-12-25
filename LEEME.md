# PlayM 3D Studio

Programa de Windows escrito en Blood que muestra un juego web en su propia ventana, sin barra de
direcciones ni menús. Por dentro usa WebView2, el motor Chromium de Microsoft Edge.

## Usarlo

1. Copia la carpeta `VisorJuego` entera a un PC con Windows 10 u 11 de 64 bits.
2. Abre `visor.ini` con el Bloc de notas y escribe la dirección en `url =`.
3. Abre `PlayM 3D Studio.exe`.

| Tecla | Hace |
|---|---|
| F11 o Alt+Intro | Pantalla completa |
| F5 | Recargar |

`PlayM 3D Studio.exe` y `WebView2Loader.dll` deben estar juntos. La sesión del juego se guarda en
`%LOCALAPPDATA%\VisorJuego`.

## Compilarlo

`./compilar.sh` lo compila desde Linux y `blood test` pasa las pruebas de los ajustes.

| Archivo | Contiene |
|---|---|
| `main.blood` | Ventana, WebView2, prioridad y atajos |
| `ajustes.blood` | Lectura de `visor.ini` y opciones de Chromium |
| `windows.blood` | Funciones de Windows y llamadas COM |
| `win/arranque.c` | Arranque mínimo que sustituye a la biblioteca de Visual C++ |
| `win/visor.res` | Icono, versión y manifiesto, ya compilados desde `visor.rc` |
