`timescale 1ns / 1ps

module FSM #(parameter N=16)(
    input clk, rst,
    input [N-1:0] IR_data,
    input zero_flag, carry_flag, 
    output reg ROM_en, PC_clr, PC_inc, PC_branch_en, IR_load,
    output reg [N-1:0] Immed,
    output reg RAM_sel, RAM_we,
    output reg [1:0] RF_sel,     
    output reg [2:0] Rd_sel, Rm_sel, Rn_sel,
    output reg Rd_wr,
    output reg [3:0] ula_op,
    output reg SP_inc, SP_dec,
    output reg IO_read_en, IO_write_en
);

    localparam init           = 4'd0,
               fetch          = 4'd1,
               decode         = 4'd2,
               exec_nop       = 4'd3,
               exec_halt      = 4'd4,
               exec_mov       = 4'd5,
               exec_load      = 4'd6,
               exec_store     = 4'd7,
               exec_ula       = 4'd8,
               exec_push      = 4'd9,
               exec_pop       = 4'd10,
               exec_branch    = 4'd11,
               exec_io        = 4'd12,
               exec_load_wait = 4'd13,
               exec_pop_wait  = 4'd14;

    reg [3:0] ps, ns;
    
    always @(posedge clk or posedge rst) begin
        if(rst) ps <= init;
        else    ps <= ns;
    end
    
    always @(*) begin
        case(ps)
            init:   ns = fetch;
            fetch:  ns = decode;
            decode: begin
                if(IR_data == 16'h0000) ns = exec_nop;
                else if(IR_data == 16'hffff) ns = exec_halt;
                else begin
                    case(IR_data[15:12])
                        4'b0000: begin
                            if(IR_data[11] == 1'b0) begin
                                case(IR_data[1:0])
                                    2'b01: ns = exec_push;
                                    2'b10: ns = exec_pop;
                                    2'b11: ns = exec_ula;
                                    default: ns = exec_nop;
                                endcase
                            end else ns = exec_branch;
                        end 
                        4'b0001: ns = exec_mov;
                        4'b0010: ns = exec_store;
                        4'b0011: ns = exec_load;
                        4'b0100, 4'b0101, 4'b0110, 4'b0111,
                        4'b1000, 4'b1001, 4'b1010, 4'b1011,
                        4'b1100, 4'b1101, 4'b1110: ns = exec_ula;
                        4'b1111: ns = exec_io;
                        default: ns = exec_nop;
                    endcase
                end
            end 
            
            exec_nop, exec_mov, exec_store, exec_ula, 
            exec_push, exec_branch, exec_io : ns = fetch;
            
            exec_load:      ns = exec_load_wait;
            exec_load_wait: ns = fetch;
            
            exec_pop:       ns = exec_pop_wait;
            exec_pop_wait:  ns = fetch;

            exec_halt : ns = exec_halt;
            default   : ns = init;
        endcase
    end
         
    always @(*) begin
        PC_clr = 0; PC_inc = 0; PC_branch_en = 0; ROM_en = 0; IR_load = 0; 
        Immed  = 16'h0000; RAM_sel= 0; RAM_we = 0; RF_sel = 2'b00; 
        Rd_sel = 3'b000; Rd_wr = 0; Rm_sel = 3'b000; Rn_sel = 3'b000;
        ula_op = 4'b000; SP_inc = 0; SP_dec = 0; IO_read_en = 0; IO_write_en = 0;

        case(ps)
            init: begin PC_clr = 1; end
            fetch: begin PC_inc = 1; ROM_en = 1; IR_load = 1; end
            
            exec_mov: begin
                Rd_wr  = 1'b1; RF_sel = {IR_data[11], 1'b0};
                Immed  = {8'h00,IR_data[7:0]};
                Rm_sel = IR_data[7:5]; Rd_sel = IR_data[10:8];
            end
            
            exec_store: begin
                RAM_we = 1; RAM_sel = 0; // Força usar o Rn
                Rm_sel = IR_data[7:5]; // Dado no Rm
                Rn_sel = IR_data[4:2]; // Endereço no Rn
                Immed  = {8'h00,IR_data[10:8],IR_data[4:0]};
            end
            
            exec_ula: begin
                RF_sel = 2'b11; Rd_sel = IR_data[10:8]; Rm_sel = IR_data[7:5]; Rn_sel = IR_data[4:2];
                Immed  = {8'h00,IR_data[4:0]}; ula_op = IR_data[15:12];
                if (IR_data[15:12] != 4'b0000) Rd_wr = 1;
            end
            
            exec_push: begin 
                RAM_sel = 1; RAM_we = 1; SP_dec = 1; 
                Rm_sel = IR_data[4:2]; // Agora a instrução empurra o Rm certo pra RAM!
            end
            
            exec_branch: begin
                Immed = {{7{IR_data[10]}}, IR_data[10:2]};
                case(IR_data[1:0])
                    2'b00: PC_branch_en = 1;
                    2'b01: PC_branch_en = (zero_flag & ~carry_flag);
                    2'b10: PC_branch_en = (~zero_flag & carry_flag);
                    2'b11: PC_branch_en = (~zero_flag & ~carry_flag);
                endcase
                PC_inc = PC_branch_en;
            end
            
            exec_io: begin
                if (IR_data[11] == 1'b0) begin
                    if (IR_data[0] == 1'b1) begin 
                        IO_read_en = 1; Rd_wr = 1; RF_sel = 2'b10; Rd_sel = IR_data[10:8];
                    end else begin 
                        IO_write_en = 1; Rm_sel = IR_data[7:5];
                    end
                end else begin IO_write_en = 1; Immed = {8'h00, IR_data[7:0]}; end
            end

            exec_load: begin Rn_sel = IR_data[7:5]; end
            exec_load_wait: begin
                Rn_sel = IR_data[7:5]; RF_sel = 2'b01; Rd_wr = 1'b1; Rd_sel = IR_data[10:8];
            end

            exec_pop: begin
                RAM_sel = 1; 
                SP_inc  = 1; // Sobe o SP aqui para o Top Level calcular o endereço alvo
            end
            exec_pop_wait: begin
                RAM_sel = 1; 
                Rd_wr   = 1; RF_sel  = 2'b01; Rd_sel  = IR_data[10:8];
            end
         endcase
     end 
endmodule