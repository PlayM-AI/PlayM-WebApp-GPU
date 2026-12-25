#!/bin/bash
# Compila "PlayM 3D Studio.exe" para Windows de 64 bits desde Linux. Tarda unos dos minutos en este equipo.
set -euo pipefail
cd "$(dirname "$0")"
PATH="$PATH:$HOME/.blood/emu/bin"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT

echo "1/3 Blood genera el código para Windows"
blood build visor.main --emit-ir --target windows-x64 -o "$T/ir"

echo "2/3 Clang lo convierte en objetos"
mkdir "$T/obj" "$T/lib"
CC=(clang --target=x86_64-pc-windows-msvc -O2 -Wno-override-module -c)
export T
printf '%s\0' "$T"/ir/*.ll | xargs -0 -P"$(nproc)" -I{} sh -c '"$@" "$0" -o "$T/obj/$(basename "$0" .ll).obj"' {} "${CC[@]}"
"${CC[@]}" -ffreestanding win/arranque.c -o "$T/obj/arranque.obj"

echo "3/3 Enlazado"
while read -r dll funciones; do
    [ -n "$dll" ] || continue
    { echo "LIBRARY $dll"; echo EXPORTS; printf '  %s\n' $funciones; } > "$T/lib/$dll.def"
    lld-link /lib /machine:x64 "/def:$T/lib/$dll.def" "/out:$T/lib/$dll.lib"
done < win/importaciones.txt
# Subsistema 6.2 y no 10.0: desde 6.3 Windows exige una "security cookie" que este arranque no trae,
# y sin ella el .exe no se abre (error 0xc000007b).
lld-link /nologo /machine:x64 /subsystem:windows,6.2 /entry:visor_inicio /include:_tls_used \
    /nodefaultlib /Brepro /stack:8388608 /opt:ref /opt:icf /manifest:no \
    /dynamicbase /highentropyva /nxcompat \
    "/out:$T/VisorJuego.exe" "$T"/obj/*.obj win/visor.res "$T"/lib/*.lib
mkdir -p VisorJuego
mv "$T/VisorJuego.exe" "VisorJuego/PlayM 3D Studio.exe"
ls -l "VisorJuego/PlayM 3D Studio.exe"
