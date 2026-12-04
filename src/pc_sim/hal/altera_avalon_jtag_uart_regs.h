/* emulador no PC: JTAG UART = stdin/stdout */
#include <stdint.h>
uint32_t sim_rd(int base, int reg);
void     sim_wr(int base, int reg, uint32_t v);
#define IORD_ALTERA_AVALON_JTAG_UART_DATA(b)       sim_rd((b), 0)
#define IOWR_ALTERA_AVALON_JTAG_UART_DATA(b, v)    sim_wr((b), 0, (v))
#define IORD_ALTERA_AVALON_JTAG_UART_CONTROL(b)    sim_rd((b), 1)
#define IOWR_ALTERA_AVALON_JTAG_UART_CONTROL(b, v) sim_wr((b), 1, (v))
#define ALTERA_AVALON_JTAG_UART_DATA_DATA_MSK      (0x000000FF)
#define ALTERA_AVALON_JTAG_UART_DATA_RVALID_MSK    (0x00008000)
#define ALTERA_AVALON_JTAG_UART_CONTROL_WSPACE_MSK (0xFFFF0000)
