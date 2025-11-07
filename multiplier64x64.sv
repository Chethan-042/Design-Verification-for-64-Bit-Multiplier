`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.10.2025 12:24:14
// Design Name: 
// Module Name: multiplier64x64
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


module multiplier64x64 (
    input  wire clk,
    input  wire rst,
    input  wire [63:0] A,
    input  wire [63:0] B,
    output reg  [127:0] P
);
    wire [127:0] partial_products [63:0];
    genvar i;

    generate
        for (i = 0; i < 64; i++) begin : partial_product_generation
            assign partial_products[i] = (B[i]) ? (A << i) : 128'b0;
        end
    endgenerate

    reg [127:0] sum;
    integer j;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            sum <= 128'b0;
            P <= 128'b0;
        end else begin
            sum <= 128'b0;
            for (j = 0; j < 64; j++) begin
                sum = sum + partial_products[j];
            end
            P <= sum;
        end
    end
endmodule