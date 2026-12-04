
module counters(clock, reset, start, clr, count1, count2); //Behavioural code for seconds counter 00..99
	input clock; //50MHz clock;
	input reset; //Active low asynch reset;
	input start; //conta enquanto 1 (pio_cmd[7] RUNNING);
	input clr; //zera (pio_cmd[5] CLEAR);
	output reg [3:0] count1; //unidades -> HEX0;
	output reg [3:0] count2; //dezenas -> HEX1;

	reg [25:0] div; //Stores the clock divider value

	always @(posedge clock or negedge reset)
		begin
			if (!reset) begin
				div <= 26'd0;
				count1 <= 4'd0;
				count2 <= 4'd0;
			end
			else if (clr) begin
				div <= 26'd0;
				count1 <= 4'd0;
				count2 <= 4'd0;
			end
			else if (start) begin
				if (div == 26'd49999999) begin //counter rate: 1Hz --> 1s
					div <= 26'd0;
					if (count1 == 4'd9) begin
						count1 <= 4'd0;
						count2 <= (count2 == 4'd9) ? 4'd0 : count2 + 4'd1;
					end
					else
						count1 <= count1 + 4'd1;
				end
				else
					div <= div + 26'd1;
			end
		end
endmodule
