`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.06.2026 12:51:47
// Design Name: 
// Module Name: TOP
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

module top (
    input wire clk,       // Clock 
    input wire [0:0] btn, // Btn 0(rst)
    input wire [3:0] sw,  // 4 Chaves 
    output wire [3:0] led // 4 LEDs
);

    wire rst = btn[0]; // Usando o primeiro botão como rst

    reg [26:0] clk_div;
    wire clk_cpu;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            clk_div <= 27'd0;
        end else begin
            clk_div <= clk_div + 1'b1;
        end
    end

    // Pega o bit 1, mas o não sera visivel a olho nu
    assign clk_cpu = clk_div[26]; 

    wire [15:0] s_out_port;
    wire s_io_write_en;

    Processador16bits cpu (
        .clk(clk_cpu),          //CPU ligada no clock lento que foi dividido
        .rst(rst),
        .in_port({12'b0000_0000_0000, sw}), 
        .out_port(s_out_port),
        .io_write_en(s_io_write_en)
    );

  // os reg dos leds, são 4, então de 0 ate 3
    reg [3:0] led_reg;

    always @(posedge clk_cpu or posedge rst) begin
        if (rst) begin
            led_reg <= 4'b0000;
        end else if (s_io_write_en) begin
            // Só pega os 4 bits menos significativos do processador para mostrar nos LEDs
            led_reg <= s_out_port[3:0]; 
        end
    end

    assign led = led_reg;

endmodule