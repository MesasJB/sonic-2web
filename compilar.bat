@echo off
setlocal
rem ===== Compilador de Sonic 2 para navegador (con soporte de mods) =====
rem Busca Emscripten en varios lugares (cambia o agrega rutas si lo instalaste en otro lado)
set "EMENV="
for %%P in ("%~dp0emsdk" "D:\emsdk" "%USERPROFILE%\emsdk" "C:\emsdk" "C:\Users\shit3\emsdk") do (
  if not defined EMENV if exist "%%~P\emsdk_env.bat" set "EMENV=%%~P\emsdk_env.bat"
)
if not defined EMENV (
  echo.
  echo ERROR: no encuentro Emscripten ^(emsdk^) en esta PC.
  echo Instalalo en D:\emsdk siguiendo los pasos que te pase y volve a ejecutar este archivo.
  pause
  exit /b 1
)
echo Usando Emscripten de: %EMENV%
call "%EMENV%"
cd /d "%~dp0"

if not exist Data.rsdk (
  echo.
  echo ERROR: no encuentro Data.rsdk en esta carpeta: %~dp0
  echo Copialo aca y volve a ejecutar este archivo.
  pause
  exit /b 1
)

if not exist wasm mkdir wasm

rem --- Mods: cada carpeta dentro de "mods" tiene que tener su mod.ini ---
set "MODFLAG="
if exist mods (
  echo.
  echo Mods encontrados en la carpeta mods:
  for /d %%D in (mods\*) do (
    if exist "%%D\mod.ini" (
      echo    OK     %%D
    ) else (
      echo    FALTA mod.ini en %%D
      if exist "%%D\%%~nxD\mod.ini" echo           Parece que hay una carpeta dentro de otra: movela un nivel arriba.
    )
  )
  set "MODFLAG=--preload-file mods"
) else (
  echo.
  echo No hay carpeta "mods": se compila SIN mods.
)
echo.

echo.
echo Compilando... la primera vez tarda unos minutos.
echo.

call em++ -std=c++17 -O2 -ftrivial-auto-var-init=zero -fno-strict-aliasing -fwrapv RSDKv4/Animation.cpp RSDKv4/Audio.cpp RSDKv4/Collision.cpp RSDKv4/Debug.cpp RSDKv4/Drawing.cpp RSDKv4/Ini.cpp RSDKv4/Input.cpp RSDKv4/main.cpp RSDKv4/Math.cpp RSDKv4/Object.cpp RSDKv4/Palette.cpp RSDKv4/PauseMenu.cpp RSDKv4/Reader.cpp RSDKv4/RetroEngine.cpp RSDKv4/RetroGameLoop.cpp RSDKv4/Scene.cpp RSDKv4/Scene3D.cpp RSDKv4/Script.cpp RSDKv4/Sprite.cpp RSDKv4/String.cpp RSDKv4/Text.cpp RSDKv4/Userdata.cpp -o wasm/index.js -lm --bind -s USE_SDL=2 -s USE_SDL_IMAGE=2 -s SDL2_IMAGE_FORMATS=["png"] -s USE_OGG=1 -s USE_VORBIS=1 -s TOTAL_MEMORY=60MB -s ALLOW_MEMORY_GROWTH=1 -s STACK_SIZE=5MB -s STACK_OVERFLOW_CHECK=1 -s FORCE_FILESYSTEM=1 -s EXPORTED_RUNTIME_METHODS=FS --preload-file Data.rsdk %MODFLAG%

if errorlevel 1 (
  echo.
  echo === HUBO UN ERROR DE COMPILACION. Copia las ultimas lineas rojas y mandalas. ===
  pause
  exit /b 1
)

copy /Y "web\index.html" "wasm\index.html" >nul

echo.
echo === LISTO ===
echo Para probar: abri una ventana de cmd, escribi:
echo    cd /d "%~dp0wasm"
echo    python -m http.server 8000
echo y entra a http://localhost:8000 (con Ctrl+F5)
echo.
pause
