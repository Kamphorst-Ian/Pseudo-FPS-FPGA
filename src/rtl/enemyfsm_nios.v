
//ENEMY FSM (comandada pelo Nios II);
//substitui a enemyfsm original (sequencia fixa 1->3->2->4 a cada 2s);
//IDLE->DRAW->SHOWN->ERASE->IDLE  |  IDLE->WIN_DRAW->WIN_SHOWN->CLR->IDLE;
//draw_sel: 0..3 inimigo, 4..7 fundo atras do inimigo, 8 vitoria, 9 fundo da vitoria;
//***********************************************************************************************
module enemyfsm_nios(clock, resetn, cmd, shoot,
					 draw_go, draw_sel, draw_done,
					 busy, last_hit, visible);

	input clock, resetn;
	input [7:0] cmd;		//pio_cmd do Nios;
	input [3:0] shoot;		//SW[3:0] sincronizadas;
	input draw_done;		//signal from datapath;
	output reg draw_go;		//pulso: comeca a desenhar;
	output reg [3:0] draw_sel;
	output busy;			//fsm fora do IDLE;
	output reg last_hit;	//ultimo inimigo foi acertado;
	output visible;			//inimigo na tela;

	reg [2:0] currentstate;
	reg [1:0] id;			//posicao do inimigo atual;
	reg [7:0] cmd_q;		//cmd do ciclo anterior (borda);
	reg [3:0] shoot_q;		//chaves do ciclo anterior (borda);

	localparam [2:0] IDLE = 3'd0,
					 DRAW = 3'd1,
					 SHOWN = 3'd2,
					 ERASE = 3'd3,
					 WIN_DRAW = 3'd4,
					 WIN_SHOWN = 3'd5,
					 CLR = 3'd6;

	//comandos do Nios: borda de subida;
	wire spawn, kill, win, clear, hit_cmd;
	assign spawn = cmd[2] & ~cmd_q[2];
	assign kill = cmd[3] & ~cmd_q[3];
	assign win = cmd[4] & ~cmd_q[4];
	assign clear = cmd[5] & ~cmd_q[5];
	assign hit_cmd = cmd[6] & ~cmd_q[6];	//tiro do mouse (JTAG UART);

	//tiro pela placa: qualquer mudanca na chave;
	wire [3:0] shot;
	wire hit_now;
	assign shot = shoot ^ shoot_q;
	assign hit_now = shot[id] | hit_cmd;

	assign busy = (currentstate != IDLE);
	assign visible = (currentstate == SHOWN);


	always @(posedge clock or negedge resetn)
		begin
			if (!resetn) begin
				currentstate <= IDLE;
				id <= 2'd0;
				cmd_q <= 8'd0;
				shoot_q <= 4'd0;
				draw_go <= 1'b0;
				draw_sel <= 4'd0;
				last_hit <= 1'b0;
			end
			else begin
				cmd_q <= cmd;
				shoot_q <= shoot;
				draw_go <= 1'b0;

				case(currentstate)

					//espera comando do Nios;
					IDLE: begin
						if (spawn) begin
							id <= cmd[1:0];
							draw_sel <= {2'b00, cmd[1:0]};	//desenha inimigo;
							draw_go <= 1'b1;
							currentstate <= DRAW;
						end
						else if (win) begin
							draw_sel <= 4'd8;				//tela de vitoria;
							draw_go <= 1'b1;
							currentstate <= WIN_DRAW;
						end
						else if (clear) begin
							draw_sel <= 4'd4;				//comeca a limpar;
							draw_go <= 1'b1;
							currentstate <= CLR;
						end
					end

					DRAW: currentstate <= draw_done ? SHOWN : DRAW;

					//inimigo na tela: espera tiro ou tempo esgotado;
					SHOWN: begin
						if (hit_now | kill) begin
							last_hit <= hit_now;
							draw_sel <= {2'b01, id};		//fundo atras do inimigo;
							draw_go <= 1'b1;
							currentstate <= ERASE;
						end
					end

					ERASE: currentstate <= draw_done ? IDLE : ERASE;

					WIN_DRAW: currentstate <= draw_done ? WIN_SHOWN : WIN_DRAW;

					WIN_SHOWN: begin
						if (clear) begin
							draw_sel <= 4'd4;
							draw_go <= 1'b1;
							currentstate <= CLR;
						end
					end

					//apaga tudo: fundos 4,5,6,7 e depois 9;
					CLR: begin
						if (draw_done) begin
							if (draw_sel == 4'd9)
								currentstate <= IDLE;
							else begin
								draw_sel <= (draw_sel == 4'd7) ? 4'd9 : draw_sel + 4'd1;
								draw_go <= 1'b1;
							end
						end
					end

					default: currentstate <= IDLE;
				endcase
			end
		end
endmodule
