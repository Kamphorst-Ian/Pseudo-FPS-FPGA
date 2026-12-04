
//ENEMY_AI STUB (substituto TEMPORARIO do Nios II, so para testar a placa);
//mesmas portas do sistema Qsys enemy_ai: compila SEM gerar o Qsys;
//faz o que o jogo original fazia: inimigos 1->3->2->4 a cada 2s, sem IA;
//NAO usar na entrega (a disciplina pede processador): quando o Qsys for gerado,
//remova este arquivo do projeto;
//*****************************************************************************
module enemy_ai(clk_clk, reset_reset_n,
				pio_cmd_export, pio_status_export, pio_score_export, pio_led_export,
				pio_cursor_export);

	parameter TICK = 27'd99999999;		//2s a 50MHz;

	input clk_clk, reset_reset_n;
	input [7:0] pio_status_export;		//[3:0]SW [4]SW9 [5]busy [6]last_hit [7]visible;
	output reg [7:0] pio_cmd_export;	//[1:0]id [2]SPAWN [3]KILL [5]CLEAR [7]RUNNING;
	output reg [7:0] pio_score_export;	//placar BCD;
	output [6:0] pio_led_export;
	output [15:0] pio_cursor_export;	//sem mouse no stub: mira escondida;
	assign pio_cursor_export = 16'd0;

	wire running, busy, hit, visible;
	assign running = pio_status_export[4];
	assign busy = pio_status_export[5];
	assign hit = pio_status_export[6];
	assign visible = pio_status_export[7];

	reg [26:0] count;		//divisor de 2s;
	reg [1:0] seq;			//ordem do original: 1,3,2,4;
	reg [3:0] boot;			//manda CLEAR logo apos o reset;
	reg busy_q;
	reg shown;			//houve inimigo na tela nesta rodada;

	wire [1:0] pos;
	assign pos = (seq == 2'd0) ? 2'd0 :
				 (seq == 2'd1) ? 2'd2 :
				 (seq == 2'd2) ? 2'd1 : 2'd3;

	assign pio_led_export = 7'b1110000;	//3 vidas acesas;

	always @(posedge clk_clk or negedge reset_reset_n)
		begin
			if (!reset_reset_n) begin
				count <= 27'd0;
				seq <= 2'd0;
				boot <= 4'd0;
				busy_q <= 1'b0;
				shown <= 1'b0;
				pio_cmd_export <= 8'd0;
				pio_score_export <= 8'd0;
			end
			else begin
				busy_q <= busy;
				if (visible)
					shown <= 1'b1;
				pio_cmd_export <= {running, 5'b00000, pos};	//pulsos em 0 por padrao;

				if (boot != 4'hF) begin
					boot <= boot + 4'd1;
					if (boot == 4'd2)
						pio_cmd_export[5] <= 1'b1;		//CLEAR (1 ciclo);
				end
				else if (running) begin
					if (count == TICK) begin
						count <= 27'd0;
						if (!busy)
							pio_cmd_export[2] <= 1'b1;	//SPAWN (1 ciclo);
						else if (visible)
							pio_cmd_export[3] <= 1'b1;	//KILL: tempo esgotou;
					end
					else
						count <= count + 27'd1;
				end
				else
					count <= 27'd0;

				//inimigo apagado: conta ponto se acertou e passa para o proximo;
				if (busy_q && !busy && shown) begin
					shown <= 1'b0;
					seq <= seq + 2'd1;
					if (hit) begin
						if (pio_score_export[3:0] == 4'd9) begin
							pio_score_export[3:0] <= 4'd0;
							pio_score_export[7:4] <= pio_score_export[7:4] + 4'd1;
						end
						else
							pio_score_export[3:0] <= pio_score_export[3:0] + 4'd1;
					end
				end
			end
		end
endmodule
