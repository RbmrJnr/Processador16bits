`timescale 1ns / 1ps

module ROM (
    input  [15:0] addr,
    input         en,
    input         clk,
    output reg [15:0] dout
);
    reg [7:0] ROM_DATA [0:127];
    integer i;
    initial begin
        // IN R0: Lê as chaves (sw) e guarda no Registrador R0
        ROM_DATA[0] = 8'hF0; ROM_DATA[1] = 8'h01; 
        
        // OUT R0: Pega o valor do Registrador R0 e joga pros LEDs
        ROM_DATA[2] = 8'hF0; ROM_DATA[3] = 8'h02; 
        
        // JMP -6: Volta o PC para o endereço 0 (Loop infinito!)
        ROM_DATA[4] = 8'h0F; ROM_DATA[5] = 8'hE8;
        for (i = 26; i < 128; i = i + 1) begin
            ROM_DATA[i] = 8'h00;
        end
    end

    always @(posedge clk) begin
        if (en) begin
            //: dout[7:0] recebe addr+1 e dout[15:8] recebe addr
            dout[7:0]  <= ROM_DATA[addr + 1];
            dout[15:8] <= ROM_DATA[addr];
        end
    end

endmodule