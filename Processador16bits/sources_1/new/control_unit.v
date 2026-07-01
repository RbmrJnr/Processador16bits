`timescale 1ns / 1ps

module control_unit #(parameter N = 16) (
    input clk, reset,
    input  [N-1:0] IR_data,
    input zero_flag, carry_flag,
    input  [N-1:0] in_port,
    output ROM_en,
    output [N-1:0] ROM_addr,
    output [N-1:0] Immed,
    output RAM_sel, RAM_we,
    output [1:0] RF_sel,   
    output [2:0] Rd_sel, Rm_sel, Rn_sel,
    output Rd_wr,
    output [3:0] Ula_Op,
    output [N-1:0] dbg_ir,
    output [3:0] dbg_state,
    output [N-1:0] SP_out,
    output IO_write_en, SP_inc, SP_dec
);
    wire s_pc_clr, s_pc_inc, s_pc_branch_en, s_ir_ld, s_io_read_en;
    wire [N-1:0] s_pc_din, s_pc_dout, s_ir_dout, s_immed_fsm;
    reg  [N-1:0] SP;
    
    always @(posedge clk or posedge reset) begin
        if (reset)
            SP <= 16'h00FE;
        else if (SP_dec)
            SP <= SP - 16'd2; // PUSH: Desce 2 bytes.
        else if (SP_inc)
            SP <= SP + 16'd2; // POP: Sobe 2 bytes.
    end

    FSM #(.N(N)) fsm (
        .clk(clk), .rst(reset), .IR_data(s_ir_dout),
        .zero_flag(zero_flag), .carry_flag(carry_flag),
        .PC_clr(s_pc_clr), .PC_inc(s_pc_inc), .PC_branch_en(s_pc_branch_en), 
        .ROM_en(ROM_en), .IR_load(s_ir_ld), .Immed(s_immed_fsm),
        .RAM_sel(RAM_sel), .RAM_we(RAM_we), .RF_sel(RF_sel),
        .Rd_sel(Rd_sel), .Rd_wr(Rd_wr), .Rm_sel(Rm_sel), .Rn_sel(Rn_sel),
        .ula_op(Ula_Op), .SP_inc(SP_inc), .SP_dec(SP_dec),
        .IO_read_en(s_io_read_en), .IO_write_en(IO_write_en)
    );
    
    IR #(.N(N)) ir (.i_Clk(clk), .i_Rst(reset), .i_ld(s_ir_ld), .i_d(IR_data), .q(s_ir_dout));
    Pc #(.N(N)) pc (.i_Clk(clk), .i_Rst(s_pc_clr), .i_ld(s_pc_inc | s_pc_branch_en), .i_d(s_pc_din), .q(s_pc_dout));

    assign s_pc_din = (s_pc_branch_en) ? (s_pc_dout + s_immed_fsm) : (s_pc_dout + 16'd2);
    assign Immed = (s_io_read_en) ? in_port : s_immed_fsm;
    assign ROM_addr = s_pc_dout;
    assign dbg_ir = s_ir_dout;
    assign dbg_state = fsm.ps;
    assign SP_out = SP;

endmodule