`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/09/2026 12:12:33 AM
// Design Name: 
// Module Name: Tag_Comparator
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

module Tag_Comparator(
    input [23:0] cache_tag,
    input [23:0] input_tag,
    input valid_bit,
    output hit
);

assign hit = valid_bit && (cache_tag == input_tag);

endmodule