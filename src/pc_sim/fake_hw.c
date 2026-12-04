/*
 * fake_hw.c - modelo do hardware do Pseudo FPS para rodar o software do Nios NO PC.
 *
 * Substitui: PIOs (pio_cmd, pio_status, pio_score, pio_led), a FSM dos inimigos
 * (enemyfsm_nios.v), o timer de 1 ms e a JTAG UART.
 *   JTAG UART -> stdin/stdout (igual ao nios2-terminal), por isso o
 *               mouse_shooter.py conversa com este programa sem mudar nada.
 *   Chaves    -> no terminal, digite:  1..4 = tiro   s = start   q = desistir
 *               (pelo emulador os tiros entram como "mouse", pela JTAG UART)
 *
 * Mensagens de depuracao do modelo vao para stderr com o prefixo "[hw]".
 *
 * Compila no Linux/macOS (build_pc_sim.sh) e no Windows (build_pc_sim.bat, MinGW).
 */
#define _DEFAULT_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#ifdef _WIN32
#include <windows.h>
#include <conio.h>
#include <fcntl.h>
#include <io.h>
#else
#include <fcntl.h>
#include <time.h>
#include <unistd.h>
#endif

/* ---------------------------------------------------------------- relogio */
static uint64_t t0_ms;

#ifdef _WIN32
static uint64_t wall_ms(void) { return (uint64_t)GetTickCount64(); }
#else
static uint64_t wall_ms(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint64_t)ts.tv_sec * 1000u + (uint64_t)ts.tv_nsec / 1000000u;
}
#endif

/* nao deixa a CPU do PC em 100% enquanto o "Nios" fica lendo registradores */
static void cpu_rest(void)
{
    static unsigned n;
#ifdef _WIN32
    if (++n % 64 == 0) Sleep(1);     /* Sleep(1) no Windows dura ~1-15 ms */
#else
    if (++n % 8 == 0) usleep(200);
#endif
}

uint32_t alt_nticks(void)           { return (uint32_t)(wall_ms() - t0_ms); }
uint32_t alt_ticks_per_second(void) { return 1000; }

/* ---------------------------------------------------------------- modelo da FSM */
enum { IDLE, SHOWN, WIN_SHOWN };
static int     state = IDLE;
static uint8_t cmd_q, id, last_hit, sw;
static int     verbose;

static void hw_log(const char *msg, int n)
{
    if (verbose) fprintf(stderr, "[hw] %s %d\n", msg, n);
}

/* desenhar/apagar no hardware leva < 0,1 ms: aqui e instantaneo */
static void fsm_cmd(uint8_t v)
{
    uint8_t rise = v & (uint8_t)~cmd_q;
    cmd_q = v;
    if (state == IDLE && (rise & 0x04)) { id = v & 3; state = SHOWN; hw_log("desenha inimigo", id + 1); }
    else if (state == IDLE && (rise & 0x10)) { state = WIN_SHOWN; hw_log("tela de vitoria", 0); }
    else if (state == SHOWN && (rise & (0x08 | 0x40))) {
        last_hit = (rise & 0x40) ? 1 : 0;
        state = IDLE;
        hw_log(last_hit ? "acerto, apaga inimigo" : "tempo esgotou, apaga inimigo", id + 1);
    }
    if (rise & 0x20) { state = IDLE; hw_log("CLEAR", 0); }
}

/* ---------------------------------------------------------------- JTAG UART = stdin */
/* Le 1 caractere SEM esperar.  Se a janela (mouse_shooter) fechar, encerra. */
#ifdef _WIN32
static int rx_char(void)
{
    HANDLE h = GetStdHandle(STD_INPUT_HANDLE);
    if (GetFileType(h) == FILE_TYPE_PIPE) {          /* chamado pelo mouse_shooter */
        DWORD avail = 0, got = 0;
        unsigned char c;
        if (!PeekNamedPipe(h, NULL, 0, NULL, &avail, NULL)) exit(0);
        if (avail == 0) return -1;
        if (ReadFile(h, &c, 1, &got, NULL) && got == 1) return c;
        return -1;
    }
    if (_kbhit()) return _getch();                    /* terminal: tecla na hora */
    return -1;
}
#else
static int rx_char(void)
{
    unsigned char c;
    ssize_t n = read(0, &c, 1);
    if (n == 1) return c;
    if (n == 0) exit(0);                             /* a janela fechou: encerra */
    return -1;
}
#endif

/* ---------------------------------------------------------------- registradores */
uint32_t sim_rd(int base, int reg)
{
    cpu_rest();
    switch (base) {
    case 2:   /* pio_status: [3:0] SW  [4] SW9  [5] busy  [6] last_hit  [7] visible */
        return (sw & 0x1F) | ((state != IDLE) << 5) | (last_hit << 6) | ((state == SHOWN) << 7);
    case 5:
        if (reg == 1) return 0xFFFF0000u;   /* sempre ha espaco para escrever */
        {
            int c = rx_char();
            return c >= 0 ? (0x8000u | (uint32_t)c) : 0;
        }
    }
    return 0;
}

void sim_wr(int base, int reg, uint32_t v)
{
    switch (base) {
    case 1: fsm_cmd((uint8_t)v); break;
    case 3: if (verbose) fprintf(stderr, "[hw] placar HEX3:HEX2 = %X%X\n", (v >> 4) & 15, v & 15); break;
    case 6: if (verbose) fprintf(stderr, "[hw] cursor x=%u y=%u on=%u\n", v & 0xFF, (v >> 8) & 0x7F, (v >> 15) & 1); break;
    case 5:
        if (reg == 0) { putchar((int)(v & 0xFF)); if ((v & 0xFF) == '\n') fflush(stdout); }
        break;
    }
}

/* ---------------------------------------------------------------- main */
int nios_main(void);                         /* main() do software do Nios, renomeado */

int main(int argc, char **argv)
{
    int i;
    for (i = 1; i < argc; i++)
        if (argv[i][0] == '-' && argv[i][1] == 'v') verbose = 1;
    t0_ms = wall_ms();
#ifdef _WIN32
    _setmode(_fileno(stdout), _O_BINARY);           /* "\n" sem virar "\r\n" */
#else
    fcntl(0, F_SETFL, fcntl(0, F_GETFL) | O_NONBLOCK);
#endif
    setvbuf(stdout, NULL, _IOLBF, 0);
    fprintf(stderr, "Pseudo FPS - emulador no PC (software do Nios + modelo do hardware)\n"
                    "Comandos: s = start, 1..4 = tiro, 0 = tiro no vazio, q = desistir\n"
#ifndef _WIN32
                    "(no terminal do Linux, aperte Enter depois de cada tecla)\n"
#endif
                    );
    return nios_main();
}
