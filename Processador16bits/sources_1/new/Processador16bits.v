`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/24/2026 07:26:41 PM
// Design Name: 
// Module Name: 16BitProcessor
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module Processador16bits #(parameter N=16)(
    input clk, rst,
    input  [N-1:0] in_port,
    output [N-1:0] out_port,
    output io_write_en
);
wire ROM_en;
wire RAM_we;
wire RAM_sel;
wire Rd_wr;
wire [1:0] RF_sel;
wire [2:0] RD_sel;
wire [2:0] RM_sel;
wire [2:0] RN_sel;
wire [3:0] Ula_op;
wire [3:0] dbg_state;
wire [N-1:0] ROM_addr;
wire [N-1:0] immed;
wire [N-1:0] dbg_ir;
wire [N-1:0] SP_out;
wire [N-1:0] ROM_dout;
wire [N-1:0] RAM_dout;
wire [N-1:0] RAM_din;
wire zero_flag;
wire carry_flag;
wire [N-1:0] dp_ram_addr;    // Endereço gerado pelo datapath
wire [N-1:0] final_ram_addr;
wire SP_inc;
wire SP_dec;

    datapath #(.N(N)) datapath (
        .clk(clk),
        .rst(rst),
        .ula_op(Ula_op),
        .rd_sel(RD_sel),
        .rm_sel(RM_sel),
        .rn_sel(RN_sel),
        .rf_sel(RF_sel),
        .rd_wr(Rd_wr),
        .immed(immed),
        .RAM_sel(RAM_sel),
        .ram_dout(RAM_dout),
        .ram_din(RAM_din),
        .ram_addr(dp_ram_addr),
        .in_port(in_port),
        .out_port(out_port),
        .zero_flag(zero_flag),
        .carry_flag(carry_flag)
    );
    
    control_unit #(.N(N)) control_unit(
        .clk(clk),
        .reset(rst),
        .ROM_en(ROM_en),
        .ROM_addr(ROM_addr),
        .IR_data(ROM_dout),
        .Immed(immed),
        .RAM_sel(RAM_sel),
        .RAM_we(RAM_we),
        .RF_sel(RF_sel),
        .Rd_sel(RD_sel),
        .Rd_wr(Rd_wr),
        .Rm_sel(RM_sel),
        .Rn_sel(RN_sel),
        .Ula_Op(Ula_op),
        .dbg_ir(dbg_ir),
        .dbg_state(dbg_state),
        .SP_out(SP_out),
        .zero_flag(zero_flag),
        .carry_flag(carry_flag),
        .in_port(in_port),
        .IO_write_en(io_write_en),
        .SP_inc(SP_inc),
        .SP_dec(SP_dec)
        
     );
     
     RAM ram (
        .clk(clk),
        .we(RAM_we),
        .addr(final_ram_addr), 
        .din(RAM_din),
        .dout(RAM_dout)
     );
     
     ROM rom (
        .addr(ROM_addr),
        .en(ROM_en),
        .clk(~clk),
        .dout(ROM_dout)
     );
     
     assign final_ram_addr = RAM_sel ? (SP_inc ? SP_out + 16'd2 : SP_out) : dp_ram_addr;
    
endmodule
