/*
Copyright (c) 2026 Julia Desmazes 

This code was written by a human, authorization is explicitly not 
granted to use it in training data. 
*/

`default_nettype none

/* 
Tiny Tapeout specific output data dephasing to comphesate for the 
propagation delay between the clk source, the ASIC internal FF and the 
external MAC's TX IO.
This module is going to need an accompanying sdc tcl script and double
checking the implementation results. 

credit for pointing the timing issue out: tnt
*/ 
module tx_tt_buffer(
	input wire ref_clk, 
	
	input wire clk_phase_sel_i, // use dephased clk by 180 to drive tx output

	input wire tx_v_i, 
	input wire [1:0] tx_i, 

	output wire tx_v_o, 
	output wire [1:0] tx_o
);
wire      ref_clk_inv; 
wire      ref_clk_buf; 
 
wire      inner_clk; 
reg       tx_v_q; 
reg [1:0] tx_q;
wire      clk_phase_sel_next;
reg       clk_phase_sel_q;

`ifdef SCL_gf180mcu_fd_sc_mcu7t5v0
(* dont_touch *)gf180mcu_fd_sc_mcu7t5v0__buf_1 m_buf_clk_phase_sel(
	.I(clk_phase_sel_i),
	.Z(clk_phase_sel_next)
);
`elseif SCL_gf180mcu_fd_sc_mcu9t5v0
(* dont_touch *)gf180mcu_fd_sc_mcu9t5v0__buf_1 m_buf_clk_phase_sel(
	.I(clk_phase_sel_i),
	.Z(clk_phase_sel_next)
);
`else
assign clk_phase_sel_next = clk_phase_sel_i;
`endif

always @(posedge ref_clk) 
	clk_phase_sel_q <= clk_phase_sel_next;

assign ref_clk_inv = ~ref_clk;
assign ref_clk_buf = ref_clk;

`ifdef SCL_gf180mcu_fd_sc_mcu7t5v0
gf180mcu_fd_sc_mcu7t5v0__mux2_2 m_ref_clk_mux(
	.I0(ref_clk_inv),
	.I1(ref_clk),
	.S(clk_phase_sel_q),
	.Z(inner_clk)
);
`elseif SCL_gf180mcu_fd_sc_mcu9t5v0
gf180mcu_fd_sc_mcu9t5v0__mux2_2 m_ref_clk_mux(
	.I0(ref_clk_inv),
	.I1(ref_clk),
	.S(clk_phase_sel_q),
	.Z(inner_clk)
);
`else
assign inner_clk = clk_phase_sel_q ? ref_clk_inv: ref_clk_buf; 
`endif

always @(posedge inner_clk) begin
	tx_v_q <= tx_v_i; 
	tx_q   <= tx_i; 
end

assign tx_v_o = tx_v_q; 
assign tx_o   = tx_q;
endmodule
