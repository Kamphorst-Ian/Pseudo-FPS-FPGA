@echo off
rem Compila o EMULADOR NO PC no Windows (precisa do gcc do MinGW no PATH).
rem   Instale com:  winget install MSYS2.MSYS2   e, no terminal "MSYS2 UCRT64":
rem                 pacman -S mingw-w64-ucrt-x86_64-gcc
rem   e acrescente C:\msys64\ucrt64\bin ao PATH do Windows.
cd /d "%~dp0"
powershell -NoProfile -Command "(Get-Content ..\..\eclipse\pseudo_fps_att\src\main.c) -replace '^int main\(void\)','int nios_main(void)' | Set-Content main_nios.c"
gcc -std=c99 -O2 -Wall -Ihal -I..\..\eclipse\pseudo_fps_att\src -o pc_sim.exe main_nios.c ..\..\eclipse\pseudo_fps_att\src\hw.c ..\..\eclipse\pseudo_fps_att\src\input.c ..\..\eclipse\pseudo_fps_att\src\enemies.c fake_hw.c
if errorlevel 1 (echo ERRO ao compilar & del main_nios.c & exit /b 1)
del main_nios.c
echo OK: pc_sim.exe   (ou: py ..\tools\mouse_shooter.py --sim)
