# Restricoes de tempo - Pseudo FPS (DE0)
create_clock -name CLOCK_50 -period 20.000 [get_ports CLOCK_50]
derive_pll_clocks
derive_clock_uncertainty
# entradas/saidas lentas (chaves, botoes, LEDs, 7 segmentos) nao tem requisito de tempo
set_false_path -from [get_ports {SW[*] BUTTON[*]}]
set_false_path -to   [get_ports {LEDG[*] HEX*}]
