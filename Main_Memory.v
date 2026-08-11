`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/09/2026 12:11:13 AM
// Design Name: 
// Module Name: Main_Memory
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
module Main_Memory(
    input clk,
    input read,
    input write,
    input [31:0] address,
    input [31:0] write_data,
    output reg [31:0] data_out
);

reg [31:0] memory [255:0];
integer i;

// Initialize memory
initial begin
    for(i = 0; i < 256; i = i + 1)
        memory[i] = i * 10;

    data_out = 32'd0;
end

// Synchronous write (used for write-back of dirty lines)
always @(posedge clk) begin
    if(write)
        memory[address[7:0]] <= write_data;
end

// Combinational Read
always @(*) begin
    if(read)
        data_out = memory[address[7:0]];
    else
        data_out = 32'd0;
end

endmodule