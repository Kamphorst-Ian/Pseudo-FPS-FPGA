
module hex7seg(bcd, seg); //BCD -> 7 segmentos (DE0: ativo em 0), seg[0]=a ... seg[6]=g
	input [3:0] bcd;
	output [6:0] seg;

	assign seg = (bcd == 4'h0) ? 7'b1000000 :
				 (bcd == 4'h1) ? 7'b1111001 :
				 (bcd == 4'h2) ? 7'b0100100 :
				 (bcd == 4'h3) ? 7'b0110000 :
				 (bcd == 4'h4) ? 7'b0011001 :
				 (bcd == 4'h5) ? 7'b0010010 :
				 (bcd == 4'h6) ? 7'b0000010 :
				 (bcd == 4'h7) ? 7'b1111000 :
				 (bcd == 4'h8) ? 7'b0000000 :
				 (bcd == 4'h9) ? 7'b0010000 :
								 7'b0111111; //"-" invalido;
endmodule
