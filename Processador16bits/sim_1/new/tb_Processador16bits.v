`timescale 1ns / 1ps

module tb_Processor16Bit;
    reg clk;
    reg rst;
    reg [15:0] in_port;
    wire [15:0] out_port;
    wire io_write_en;

    Processador16bits #(.N(16)) cpu (
        .clk(clk),
        .rst(rst),
        .in_port(in_port),
        .out_port(out_port),
        .io_write_en(io_write_en)
    );

    wire [15:0] PC       = cpu.ROM_addr;
    wire [15:0] IR       = cpu.dbg_ir;
    wire [15:0] SP       = cpu.SP_out;
    wire [3:0]  STATE    = cpu.dbg_state;
    wire [15:0] RAM_ADDR = cpu.final_ram_addr;
    wire [15:0] RAM_DIN  = cpu.RAM_din;
    wire        RAM_WE   = cpu.RAM_we;

    wire [15:0] DATA_RM  = cpu.datapath.Rm_dout;
    wire [15:0] DATA_RN  = cpu.datapath.Rn_dout;
    wire [15:0] ULA_OUT  = cpu.datapath.s_ula_Q_to_RF_source;
    wire [15:0] MUX_OUT  = cpu.datapath.s_mux_to_rf_data;
    wire FLAG_ZERO       = cpu.datapath.zero_flag;
    wire FLAG_CARRY      = cpu.datapath.carry_flag;

    wire [15:0] R1 = cpu.datapath.reg_file.registers[1];
    wire [15:0] R2 = cpu.datapath.reg_file.registers[2];
    wire [15:0] R3 = cpu.datapath.reg_file.registers[3];
    wire [15:0] R4 = cpu.datapath.reg_file.registers[4];
    wire [15:0] R5 = cpu.datapath.reg_file.registers[5];
    wire [15:0] R6 = cpu.datapath.reg_file.registers[6];

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        rst = 1;              
        in_port = 16'hDEAD;   
        
        #20 rst = 0;          
        
        #3000;               
        $finish;
    end
    
endmodule