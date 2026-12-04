#!/bin/sh
# Compila o EMULADOR NO PC: o mesmo C do Nios (eclipse/pseudo_fps_att/src) + modelo do hardware.
# Precisa so de gcc (Linux: sudo apt install build-essential; Windows: MSYS2/WSL).
set -e
cd "$(dirname "$0")"
S=../../eclipse/pseudo_fps_att/src
# main() do Nios vira nios_main() (o main() do emulador chama ele)
sed 's/^int main(void)/int nios_main(void)/' $S/main.c > main_nios.c
gcc -std=c99 -O2 -Wall -Ihal -I$S -o pc_sim main_nios.c $S/hw.c $S/input.c $S/enemies.c fake_hw.c
rm -f main_nios.c
echo "OK: ./pc_sim  (ou: python3 ../tools/mouse_shooter.py --sim)"
