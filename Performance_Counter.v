`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/09/2026 12:13:06 AM
// Design Name: 
// Module Name: Performance_Counter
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

module Performance_Counter(
    input clk,
    input reset,
    input access,
    input hit,

    output reg [31:0] hit_count,
    output reg [31:0] miss_count,
    output reg [31:0] access_count
);

always @(posedge clk or posedge reset)
begin
    if(reset)
    begin
        hit_count <= 0;
        miss_count <= 0;
        access_count <= 0;
    end
    else if(access)
    begin
        access_count <= access_count + 1;

        if(hit)
            hit_count <= hit_count + 1;
        else
            miss_count <= miss_count + 1;
    end
end

endmodule