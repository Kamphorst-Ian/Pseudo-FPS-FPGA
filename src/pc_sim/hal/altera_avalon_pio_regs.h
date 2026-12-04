/* emulador no PC: acesso aos PIOs vira chamada de funcao do modelo do hardware */
#include <stdint.h>
uint32_t sim_rd(int base, int reg);
void     sim_wr(int base, int reg, uint32_t v);
#define IORD_ALTERA_AVALON_PIO_DATA(b)    sim_rd((b), 0)
#define IOWR_ALTERA_AVALON_PIO_DATA(b, v) sim_wr((b), 0, (v))
