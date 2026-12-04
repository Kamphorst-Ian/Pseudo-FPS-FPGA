#!/bin/bash
# LINUX: abre a janela do mouse (mira no monitor). Rode depois do gravar.sh.
cd "$(dirname "$0")/../../src/tools"
ALTERA=${ALTERA:-$HOME/altera/13.1}
export PATH=$ALTERA/quartus/bin:$ALTERA/nios2eds/bin:$PATH
python3 -c "import tkinter" 2>/dev/null || { echo "Falta o Tkinter: sudo apt install python3-tk"; exit 1; }
python3 mouse_shooter.py
