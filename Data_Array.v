`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/09/2026 12:10:19 AM
// Design Name: 
// Module Name: Data_Array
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
module Data_Array(
    input clk,
    input write_enable,
    input [3:0] index,
    input [31:0] data_in,
    output reg [31:0] data_out
);

reg [31:0] cache_data [15:0];
integer i;

initial begin
    for(i=0;i<16;i=i+1)
        cache_data[i] = 32'b0;
end

always @(posedge clk) begin
    if(write_enable)
        cache_data[index] <= data_in;
end

always @(*) begin
    data_out = cache_data[index];
end

endmodule
