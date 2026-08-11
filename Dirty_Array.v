`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/09/2026 12:22:03 AM
// Design Name: 
// Module Name: Dirty_Array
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


module Dirty_Array(
    input clk,
    input write_enable,
    input [3:0] index,
    input dirty_in,
    output reg dirty_out
);

reg dirty_mem [15:0];
integer i;

initial begin
    for(i=0;i<16;i=i+1)
        dirty_mem[i] = 1'b0;
end

always @(posedge clk) begin
    if(write_enable)
        dirty_mem[index] <= dirty_in;
end

always @(*) begin
    dirty_out = dirty_mem[index];
end

endmodule