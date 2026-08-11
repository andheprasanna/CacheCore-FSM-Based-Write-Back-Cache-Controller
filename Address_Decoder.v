`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/09/2026 12:12:12 AM
// Design Name: 
// Module Name: Address_Decoder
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
module Address_Decoder(
    input  [31:0] address,
    output [23:0] tag,
    output [3:0] index,
    output [3:0] offset
);

assign tag    = address[31:8];
assign index  = address[7:4];
assign offset = address[3:0];

endmodule