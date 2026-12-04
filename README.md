# PSEUDO FPS - FPGA

**Pseudo FPS** é um jogo de mira em primeira pessoa feito em FPGA. Uma cena aparece no monitor, e os inimigos surgem um de cada vez em quatro posições. O jogador precisa acertar cada um antes que ele desapareça. A dificuldade se ajusta sozinha: quem acerta rápido recebe inimigos que ficam menos tempo na tela, e as posições onde o jogador mais erra passam a aparecer com mais frequência.

O jogo foi implementado na placa **Terasic DE0 (FPGA Cyclone III EP3C16F484C6)**, como trabalho de graduação na **UFSC**, a partir do projeto [**CSGO-fpga-Edition**](https://github.com/bruce311/CSGO-fpga-Edition), feito originalmente para a DE1-SoC. O trabalho é dividido entre hardware e software:
- **Hardware:** escrito em **Verilog HDL** no **Quartus II 13.1**. Faz a máquina de estados que desenha e apaga os inimigos, a saída **VGA** com as imagens guardadas em ROM (160×120, 64 cores), o cronômetro e o placar.
- **Software:** um processador **Nios II/e**, criado no **Qsys** dentro da própria FPGA e programado em **C** no **Eclipse (Nios II EDS)**, controla as regras e a inteligência dos inimigos.
- **Mouse:** pode-se jogar pelas chaves da placa ou pelo **mouse do PC**, que conversa com o Nios II pelo cabo USB-Blaster (JTAG UART) e aparece no monitor como uma mira. Essa parte usa um programa em **Python** que tambem piora a qualidade das imagens e transforma em .mif.

**Autores:** Rodrigo C. (https://github.com/RodrigoCarbonelJunior) e Ian K.

<img width="1122" height="572" alt="image" src="https://github.com/user-attachments/assets/0a052deb-9cdc-4ff8-bc7f-b49028821d9a" />


---

## Passo a passo (Windows)

**Precisa de:**
- placa DE0 com cabo USB e monitor VGA;
- **Quartus II 13.1 Web Edition** com o **Nios II EDS** e o suporte a Cyclone III;
- **Python 3**.

1. Baixe o repositório (**Code → Download ZIP**) e extraia em `C:\fpga\Pseudo_FPS-FPGA`.
2. Ligue a placa (fonte + USB) com a chave **RUN/PROG** em **RUN**.
3. No *Gerenciador de Dispositivos*, clique com o botão direito no **USB-Blaster** e escolha **Atualizar driver → Procurar no computador**. Escolha `C:\altera\13.1\quartus\drivers` e marque **Incluir subpastas**.
   - No Windows 11, se não instalar: vá em *Segurança do Windows → Segurança do dispositivo → Isolamento de núcleo*, desligue a **Integridade de memória**, reinicie e repita.
4. Abra o **Quartus II 13.1** (ou faça no 13.1 e compile em uma versão mais recente), vá em **File → Open Project** e escolha `prj\pseudo_fps.qpf`.
   - Ou vá em **Project → Restore Archived Project**, escolha `prj\pseudo_fps.qar` e indique uma pasta vazia.
5. Vá em **Processing → Start Compilation** e espere *"Full Compilation was successful"*.
6. Vá em **Tools → Programmer → Hardware Setup**, escolha **USB-Blaster** e feche. Confira se `output_files\pseudo_fps.sof` está na lista, marque **Program/Configure** e clique em **Start**.
7. Vá em **Tools → Nios II Software Build Tools for Eclipse** e escolha a pasta `C:\fpga\Pseudo_FPS-FPGA\eclipse` como workspace.
8. Clique com o botão direito em **pseudo_fps_att_bsp** e escolha **Nios II → Generate BSP**.
9. Clique com o botão direito em **pseudo_fps_att** e escolha **Build Project**. Espere aparecer `[pseudo_fps_att build complete]`.
10. Clique com o botão direito em **pseudo_fps_att** e escolha **Run As → Nios II Hardware**. Se abrir uma janela, clique em **Refresh Connections** e depois em **Run**.
11. Jogue (veja **Como jogar**).

**Atalho sem compilar: (caso o sua maquina não suporte a compilação do quartus em 64bits e tenha que testar em outro pc que tenha compilado, mas não tenha como passar o codigo para a placa)**
1. No **Quartus Programmer**, grave `release\pseudo_fps.sof`.
2. Abra o *Nios II 13.1 Command Shell* e rode:
   ```bash
   cd /cygdrive/c/fpga/Pseudo_FPS-FPGA/release
   nios2-download -g pseudo_fps_att.elf
   ```

**Se mudar algo no Qsys** (`prj\enemy_ai.qsys`):
1. Vá em **Tools → Qsys**, abra o arquivo e escolha **Generation → Verilog → Generate**.
2. Refaça os passos 5, 6, 8, 9 e 10, nessa ordem.

**Para trocar as imagens:**
1. Substitua os PNGs em `src\images\`.
2. Rode `py -m pip install pillow` e depois `py src\tools\build_images.py`.
3. Refaça os passos 5 e 6.

---

## Problemas de pastas

Se algo não abrir ou não compilar, o problema provavelmente é o **caminho das pastas**. Refaça o caminho:

| Problema | O que fazer |
|---|---|
| Erros de `make` ou de caminho no Eclipse | Mova o projeto para um caminho sem espaços e sem acentos, como `C:\fpga\Pseudo_FPS-FPGA`. |
| O Quartus não acha os arquivos `.v`, `.mif` ou `sprite_table.vh` | Abra o `prj\pseudo_fps.qpf` desta pasta, ou restaure o `prj\pseudo_fps.qar` numa pasta vazia. |
| `undefined entity "enemy_ai"` | Gere o Qsys: **Tools → Qsys →** `prj\enemy_ai.qsys` **→ Generate**. |
| O Eclipse abre vazio | Vá em **File → Switch Workspace → Other** e escolha a pasta `eclipse`. |
| `The project description file (.project) is missing` | Clique em **Delete** nos projetos (deixe **desmarcado** *Delete project contents on disk*). Depois vá em **File → Import → Existing Projects into Workspace**, escolha a pasta `eclipse`, marque os dois projetos e clique em **Finish**. |
| `SEVERE: File not found: ...enemy_ai.sopcinfo` no Generate BSP | Abra `eclipse\pseudo_fps_att_bsp\settings.bsp` no Bloco de Notas. Na linha `<SopcDesignFile>`, coloque o caminho completo, ex.: `C:\fpga\Pseudo_FPS-FPGA\prj\enemy_ai.sopcinfo`. Salve e repita o passo 8. |
| `system ID mismatch` ao rodar | Refaça os passos 5, 6, 8, 9 e 10, nessa ordem. |

---

## Como jogar

### Pelas chaves (switches)
1. Deixe a **SW9** para baixo e depois suba. O jogo começa.
2. Quando um inimigo aparecer, **mude a posição da chave** dele (para cima ou para baixo) antes que ele suma. Da esquerda para a direita da tela:

| Inimigo na tela | Chave |
|---|---|
| 1º, o mais à **esquerda** | **SW0** |
| 2º | **SW1** |
| 3º | **SW3** |
| 4º, o mais à **direita** | **SW2** |

3. Acompanhe o jogo pela placa:
   - **HEX3–HEX2**: placar;
   - **HEX1–HEX0**: tempo;
   - **LEDG9–LEDG7**: vidas.
4. Inimigo que escapa tira 1 vida. Chave errada tira 1 ponto.
5. Passe das 25 rodadas com vida para ver **VICTORY**. Se as 3 vidas acabarem, os LEDs piscam e o jogo termina.
6. Abaixe a **SW9** para desistir. Aperte **BUTTON0** para reiniciar tudo.

### Pelo mouse do PC
1. Com o jogo carregado na placa (passos 6 e 10), clique no quadrado vermelho **Terminate** da aba *Nios II Console* do Eclipse.
2. Abra o *Nios II 13.1 Command Shell* e rode:
   ```bash
   cd /cygdrive/c/fpga/Pseudo_FPS-FPGA/src/tools
   py mouse_shooter.py
   ```
3. Clique na janela que abrir e aperte **`s`** para começar.
4. Mexa o mouse sobre a janela: a **mira vermelha** anda no monitor da placa.
5. Coloque a mira em cima do inimigo e **clique** para atirar.
6. Aperte **`q`** para desistir. As chaves continuam funcionando junto com o mouse.
