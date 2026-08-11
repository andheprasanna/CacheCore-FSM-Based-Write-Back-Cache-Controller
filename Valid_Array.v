`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/09/2026 12:10:52 AM
// Design Name: 
// Module Name: Valid_Array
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

module Valid_Array(
    input clk,
    input write_enable,
    input [3:0] index,
    input valid_in,
    output reg valid_out
);

reg valid_mem [15:0];
integer i;

initial begin
    for(i=0;i<16;i=i+1)
        valid_mem[i] = 1'b0;
end

always @(posedge clk) begin
    if(write_enable)
        valid_mem[index] <= valid_in;
end

always @(*) begin
    valid_out = valid_mem[index];
end

endmodule