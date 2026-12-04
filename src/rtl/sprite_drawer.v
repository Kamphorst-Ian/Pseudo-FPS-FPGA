
//DATAPATH (generico);
//desenha o sprite "sel" lendo a ROM unica (sprites.mif);
//posicao/tamanho vem do sprite_table.vh (gerado pelo build_images.py, copia em src/rtl e src/mif);
//trocar imagem NAO precisa mexer aqui;
//*****************************************************************************
module sprite_drawer(clock, resetn, go, sel, done, x, y, colour, plot);

	input clock, resetn;
	input go;				//signal from fsm;
	input [3:0] sel;		//0..3 inimigo, 4..7 fundo, 8 vitoria, 9 fundo vitoria;
	output reg done;		//feed back to fsm;
	output reg [7:0] x;
	output reg [6:0] y;
	output [5:0] colour;
	output reg plot;

	`include "sprite_table.vh"

	reg active;				//desenhando;
	reg [13:0] addr;		//endereco da ROM;
	reg [7:0] cx, x0, w;	//contador x, inicio x, largura;
	reg [6:0] cy, y0, h;	//contador y, inicio y, altura;

	//Sprite ROM (latencia 1 ciclo);
	sprite_rom rom(.address(addr),
				   .clock(clock),
				   .q(colour)
				   );


	//counters for drawing
	//-----------------------------------------------------
	always @(posedge clock or negedge resetn)
		begin
			if (!resetn) begin
				active <= 1'b0;
				done <= 1'b0;
				plot <= 1'b0;
				addr <= 14'd0;
				cx <= 8'd0;
				cy <= 7'd0;
				x0 <= 8'd0;
				y0 <= 7'd0;
				w <= 8'd1;
				h <= 7'd1;
				x <= 8'd0;
				y <= 7'd0;
			end
			else begin
				done <= 1'b0;

				//x, y e plot atrasados 1 ciclo para alinhar com a cor da ROM;
				plot <= active;
				x <= x0 + cx;
				y <= y0 + cy;

				if (go && !active) begin
					active <= 1'b1;
					cx <= 8'd0;
					cy <= 7'd0;

					//le a tabela do sprite escolhido;
					case(sel)
						4'd0: begin addr <= SPR0_BASE; x0 <= SPR0_X; y0 <= SPR0_Y; w <= SPR0_W; h <= SPR0_H; end
						4'd1: begin addr <= SPR1_BASE; x0 <= SPR1_X; y0 <= SPR1_Y; w <= SPR1_W; h <= SPR1_H; end
						4'd2: begin addr <= SPR2_BASE; x0 <= SPR2_X; y0 <= SPR2_Y; w <= SPR2_W; h <= SPR2_H; end
						4'd3: begin addr <= SPR3_BASE; x0 <= SPR3_X; y0 <= SPR3_Y; w <= SPR3_W; h <= SPR3_H; end
						4'd4: begin addr <= SPR4_BASE; x0 <= SPR4_X; y0 <= SPR4_Y; w <= SPR4_W; h <= SPR4_H; end
						4'd5: begin addr <= SPR5_BASE; x0 <= SPR5_X; y0 <= SPR5_Y; w <= SPR5_W; h <= SPR5_H; end
						4'd6: begin addr <= SPR6_BASE; x0 <= SPR6_X; y0 <= SPR6_Y; w <= SPR6_W; h <= SPR6_H; end
						4'd7: begin addr <= SPR7_BASE; x0 <= SPR7_X; y0 <= SPR7_Y; w <= SPR7_W; h <= SPR7_H; end
						4'd8: begin addr <= SPR8_BASE; x0 <= SPR8_X; y0 <= SPR8_Y; w <= SPR8_W; h <= SPR8_H; end
						default: begin addr <= SPR9_BASE; x0 <= SPR9_X; y0 <= SPR9_Y; w <= SPR9_W; h <= SPR9_H; end
					endcase
				end

				else if (active) begin
					addr <= addr + 14'd1;	//sprite guardado linha por linha;

					if (cx == w - 8'd1) begin
						cx <= 8'd0;
						if (cy == h - 7'd1) begin
							active <= 1'b0;
							done <= 1'b1;	//ultimo pixel;
						end
						else
							cy <= cy + 7'd1;
					end
					else
						cx <= cx + 8'd1;
				end
			end
		end
endmodule
