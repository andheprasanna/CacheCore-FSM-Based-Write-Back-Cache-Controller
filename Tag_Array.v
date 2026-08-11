`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/09/2026 12:11:45 AM
// Design Name: 
// Module Name: Tag_Array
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
module Tag_Array(
    input clk,
    input write_enable,
    input [3:0] index,
    input [23:0] tag_in,
    output reg [23:0] tag_out
);

reg [23:0] tag_mem [15:0];
integer i;

initial begin
    for(i=0;i<16;i=i+1)
        tag_mem[i] = 24'b0;
end

always @(posedge clk) begin
    if(write_enable)
        tag_mem[index] <= tag_in;
end

always @(*) begin
    tag_out = tag_mem[index];
end

endmodule