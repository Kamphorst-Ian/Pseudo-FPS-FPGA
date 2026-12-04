
//PSEUDO FPS - porte do CSGO-fpga-Edition para a DE0 (Cyclone III EP3C16F484C6);
//hardware desenha e detecta tiro, Nios II decide os inimigos (enemies.c);
//*****************************************************************************
module pseudo_fps
	(
		CLOCK_50,						//	On Board 50 MHz
		// entradas da placa
		BUTTON,							//	On Board Buttons (ativos em 0)
		SW,							//	On Board Switches

		HEX0_D,							//	cronometro (unidades)
		HEX1_D,							//	cronometro (dezenas)
		HEX2_D,							//	placar (unidades)
		HEX3_D,							//	placar (dezenas)
		HEX0_DP, HEX1_DP, HEX2_DP, HEX3_DP,			//	pontos decimais (apagados)
		LEDG,							//	LEDs verdes

		// saida VGA da DE0 (DAC de resistores, sem BLANK/SYNC/CLK)
		VGA_HS,							//	VGA H_SYNC
		VGA_VS,							//	VGA V_SYNC
		VGA_R,   						//	VGA Red[3:0]
		VGA_G,	 						//	VGA Green[3:0]
		VGA_B   						//	VGA Blue[3:0]
	);

	input	CLOCK_50;				//	50 MHz
	input	[2:0]	BUTTON;		//BUTTON[0]->RESET;
	input	[9:0]	SW;			//SW[3:0]->TIROS, SW[9]->START;

	//HEX DISPLAY FOR TIME AND SCORE
	output [6:0] HEX0_D, HEX1_D, HEX2_D, HEX3_D;
	output HEX0_DP, HEX1_DP, HEX2_DP, HEX3_DP;
	output [9:0] LEDG;

	output			VGA_HS;					//	VGA H_SYNC
	output			VGA_VS;					//	VGA V_SYNC
	output	[3:0]	VGA_R;   				//	VGA Red[3:0] Changed from 8 to 4-bit DAC
	output	[3:0]	VGA_G;	 				//	VGA Green[3:0]
	output	[3:0]	VGA_B;   				//	VGA Blue[3:0]


	// INPUT SIGNAL;
	// assign signal to wires;
	wire resetn;
	assign resetn = BUTTON[0];

	//sincronizador de 2 flip-flops para as chaves;
	reg [9:0] sw_s1, sw_s2;
	always @(posedge CLOCK_50)
		begin
			sw_s1 <= SW;
			sw_s2 <= sw_s1;
		end


	//connect Nios II to FSM and display
	//---------------------------------------
	//pio_cmd:    [1:0]id [2]SPAWN [3]KILL [4]WIN [5]CLEAR [6]HIT(mouse) [7]RUNNING;
	//pio_status: [3:0]SW [4]SW9 [5]busy [6]last_hit [7]visible;
	//pio_score:  placar BCD, [7:4] dezenas [3:0] unidades;
	//pio_led:    LEDG[9:3];
	//pio_cursor: mira do mouse do PC, [7:0]x [14:8]y [15]visivel;
	wire [7:0] cmd;
	wire [15:0] cursor;
	wire [7:0] score;
	wire [7:0] status;
	wire [6:0] led;

	//enemy------------------------------------
	//signals from enemy fsm to Nios;
	wire busy, last_hit, visible;
	assign status = {visible, last_hit, busy, sw_s2[9], sw_s2[3:0]};

	//Nios II (gerado pelo Qsys, prj/enemy_ai.qsys);
	enemy_ai nios(.clk_clk(CLOCK_50),
				  .reset_reset_n(resetn),
				  .pio_cmd_export(cmd),
				  .pio_status_export(status),
				  .pio_score_export(score),
				  .pio_led_export(led),
				  .pio_cursor_export(cursor)
				  );


	//wires to connect enemy fsm with datapath;
	wire draw_go;			//fsm manda desenhar;
	wire draw_done;			//datapath terminou o sprite;
	wire [3:0] draw_sel;	//qual sprite (0..9);

	enemyfsm_nios enemysignals(.clock(CLOCK_50),
							   .resetn(resetn),
							   .cmd(cmd),
							   .shoot(sw_s2[3:0]),
							   .draw_go(draw_go),
							   .draw_sel(draw_sel),
							   .draw_done(draw_done),
							   .busy(busy),
							   .last_hit(last_hit),
							   .visible(visible)
							   );


	// Create the colour, x, y and writeEn wires that are inputs to the controller.
	wire [5:0] colour;
	wire [7:0] x;
	wire [6:0] y;

	//====================
	//PLOT SIGNAL FROM DATAPATH
	wire writeEn; //signal for drawing the pixel

	sprite_drawer control(.clock(CLOCK_50),
						  .resetn(resetn),
						  .go(draw_go),
						  .sel(draw_sel),
						  .done(draw_done),
						  .x(x),
						  .y(y),
						  .colour(colour),
						  .plot(writeEn)
						  );


	// Create an Instance of a VGA controller - there can be only one!
	// Define the number of colours as well as the initial background
	// image file (.MIF) for the controller.
	vga_adapter VGA(
			.resetn(resetn),
			.clock(CLOCK_50),
			.colour(colour),
			.x(x),
			.y(y),
			.plot(writeEn),
			.cursor_x(cursor[7:0]),
			.cursor_y(cursor[14:8]),
			.cursor_on(cursor[15]),
			/* Signals for the DAC to drive the monitor. */
			.VGA_R(VGA_R),
			.VGA_G(VGA_G),
			.VGA_B(VGA_B),
			.VGA_HS(VGA_HS),
			.VGA_VS(VGA_VS));
		defparam VGA.RESOLUTION = "160x120";
		defparam VGA.MONOCHROME = "FALSE";
		defparam VGA.BITS_PER_COLOUR_CHANNEL = 2;
		defparam VGA.BACKGROUND_IMAGE = "background_160x120.mif";


	//TIME AND SCORE
	//---------------------------------------
	wire [3:0] count_1;
	wire [3:0] count_2;

	counters timecounter(.clock(CLOCK_50),
						 .reset(resetn),
						 .start(cmd[7]),	//RUNNING;
						 .clr(cmd[5]),		//CLEAR;
						 .count1(count_1),
						 .count2(count_2)
						 );

	hex7seg second1(.bcd(count_1),.seg(HEX0_D));
	hex7seg second2(.bcd(count_2),.seg(HEX1_D));
	hex7seg points1(.bcd(score[3:0]),.seg(HEX2_D));
	hex7seg points2(.bcd(score[7:4]),.seg(HEX3_D));
	assign {HEX3_DP, HEX2_DP, HEX1_DP, HEX0_DP} = 4'b1111; //pontos apagados;

	//LEDG[9:3]->Nios (vidas), LEDG[2]->visible, LEDG[1]->last_hit, LEDG[0]->busy;
	assign LEDG = {led, visible, last_hit, busy};

endmodule
