#!/bin/bash
# LINUX: grava a DE0 com os binarios de release/ (hardware + programa do Nios II).
# Uso: bash scripts/linux/gravar.sh
cd "$(dirname "$0")/../../release"
ALTERA=${ALTERA:-$HOME/altera/13.1}
export PATH=$ALTERA/quartus/bin:$ALTERA/nios2eds/bin:$PATH
for d in "$ALTERA"/nios2eds/bin/gnu/*/bin; do [ -d "$d" ] && PATH=$d:$PATH; done
killall jtagd 2>/dev/null
jtagconfig | grep -q USB-Blaster || { echo "ERRO: USB-Blaster nao encontrado (cabo, fonte, chave RUN, regra udev)"; exit 1; }
quartus_pgm -m jtag -o "p;pseudo_fps.sof" || exit 1
nios2-download -g pseudo_fps_att.elf || exit 1
echo; echo "PRONTO: abaixe e suba a SW9 para jogar (SW0..SW3 atiram)."
