
//SPRITE ROM;
//ROM unica com todos os sprites: 12288 x 6 bits (RGB222), sprites.mif;
//mesmo que o MegaWizard "ROM: 1-PORT" gera (endereco registrado, q sem registro);
//*****************************************************************************
module sprite_rom(address, clock, q);

	input [13:0] address;
	input clock;
	output [5:0] q;

`ifdef SIMULATION
	//modelo para simulacao (ModelSim/iverilog com +define+SIMULATION);
	reg [5:0] mem [0:12287];
	reg [5:0] q_r;
	initial $readmemh("sprites.hex", mem);
	always @(posedge clock)
		q_r <= mem[address];
	assign q = q_r;
`else
	altsyncram rom(.clock0(clock),
				   .address_a(address),
				   .q_a(q)
				   );
		defparam
			rom.operation_mode = "ROM",
			rom.width_a = 6,
			rom.widthad_a = 14,
			rom.numwords_a = 12288,
			rom.outdata_reg_a = "UNREGISTERED",
			rom.address_aclr_a = "NONE",
			rom.outdata_aclr_a = "NONE",
			rom.clock_enable_input_a = "BYPASS",
			rom.clock_enable_output_a = "BYPASS",
			rom.init_file = "sprites.mif",
			rom.intended_device_family = "Cyclone III",
			rom.lpm_type = "altsyncram",
			rom.lpm_hint = "ENABLE_RUNTIME_MOD=NO";
`endif
endmodule
