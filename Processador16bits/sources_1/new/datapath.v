`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/30/2026 07:17:28 PM
// Design Name: 
// Module Name: datapath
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


module datapath #(parameter N=16)(
    input clk, rst,
    
    input [3:0] ula_op,
    input [2:0] rd_sel, rm_sel, rn_sel,
    input [1:0] rf_sel,
    input rd_wr,
    input [N-1:0] immed,
    input RAM_sel, 
    input [N-1:0] SP_out,
    input [N-1:0] ram_dout,
    output [N-1:0] ram_din,
    output [N-1:0] ram_addr,
    
    input  [N-1:0] in_port,
    output [N-1:0] out_port,
    
    output zero_flag, carry_flag
);    

    wire [N-1:0] Rm_dout;
    wire [N-1:0] Rn_dout;
    wire [N-1:0] s_ula_Q_to_RF_source;
    wire [N-1:0] s_mux_to_rf_data;
    wire ula_z, ula_c; 
  
    register_file reg_file (
        .clk(clk), .rst(rst), .rd_wr(rd_wr),
        .rd_sel(rd_sel), .rm_sel(rm_sel), .rn_sel(rn_sel),
        .rd_data(s_mux_to_rf_data), .rm(Rm_dout), .rn(Rn_dout)
    );

    ula ula (
        .A(Rm_dout), .B(Rn_dout), .op(ula_op), .immed(immed),
        .zero_flag(ula_z), .carry_flag(ula_c), .Q(s_ula_Q_to_RF_source)
    );

    mux_4_1 mux4_1 (
        .I0(Rm_dout), .I1(ram_dout), .I2(immed), .I3(s_ula_Q_to_RF_source),
        .sel(rf_sel), .O0(s_mux_to_rf_data)
    );

    assign ram_addr = (RAM_sel) ? SP_out : Rn_dout; 
    
    assign ram_din  = Rm_dout;
    
    assign out_port = Rm_dout;

    reg z_reg, c_reg;
    always @(posedge clk or posedge rst) begin
        if (rst) begin z_reg <= 0; c_reg <= 0; end
        else if (rf_sel == 2'b11) begin z_reg <= ula_z; c_reg <= ula_c; end
    end
    assign zero_flag = z_reg;
    assign carry_flag = c_reg;

endmodule