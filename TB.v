`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/09/2026 12:25:45 AM
// Design Name: 
// Module Name: TB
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


module TB;

reg clk;
reg reset;

reg read;
reg write;

reg [31:0] address;
reg [31:0] write_data;

wire [31:0] data_out;
wire hit;
wire ready;


// DUT

Cache_Controller uut
(
    .clk(clk),
    .reset(reset),

    .read(read),
    .write(write),

    .address(address),
    .write_data(write_data),

    .data_out(data_out),
    .hit(hit),
    .ready(ready)
);


// Clock generation

always #5 clk = ~clk;


// -------------------------------------------------------------
// Helper tasks: the FSM takes several clock cycles per request
// (more if a dirty write-back is needed), so we pulse the
// request for one cycle then WAIT for `ready` before moving on,
// instead of guessing a fixed delay.
// -------------------------------------------------------------

task cache_read(input [31:0] addr);
begin
    @(posedge clk);
    read    = 1;
    address = addr;
    @(posedge clk);
    read = 0;

    wait(ready == 1'b1);
    $display("[%0t] READ  addr=%h -> data_out=%h hit=%b", $time, addr, data_out, hit);
    @(posedge clk);
end
endtask

task cache_write(input [31:0] addr, input [31:0] wdata);
begin
    @(posedge clk);
    write      = 1;
    address    = addr;
    write_data = wdata;
    @(posedge clk);
    write = 0;

    wait(ready == 1'b1);
    $display("[%0t] WRITE addr=%h data=%h -> hit=%b (line now dirty)", $time, addr, wdata, hit);
    @(posedge clk);
end
endtask


// Test sequence
//
// Address fields for this design: tag = addr[31:8], index = addr[7:4],
// offset = addr[3:0]. Main_Memory only decodes addr[7:0] (= index+offset),
// and the controller always reconstructs offset=0 on a write-back. So two
// addresses that share both index AND offset=0 will land on the same
// physical memory word even with different tags. The addresses below are
// deliberately chosen to dodge that: eviction addresses use the same
// index (so they collide in the cache, forcing an eviction) but a
// NON-ZERO offset (so their fetch address in Main_Memory is distinct
// from the write-back address of the line being evicted).

initial
begin

    clk = 0;
    reset = 1;

    read = 0;
    write = 0;

    address = 0;
    write_data = 0;

    // Reset
    #20;
    reset = 0;
    @(posedge clk);

    // --------------------------------
    // 1) First Read (Cache Miss)
    //    tag=0, index=1, offset=0
    // --------------------------------
    cache_read(32'h00000010);

    // --------------------------------
    // 2) Second Read (Cache Hit)
    // --------------------------------
    cache_read(32'h00000010);

    // --------------------------------
    // 3) Write Hit -> data updated, dirty bit set
    // --------------------------------
    cache_write(32'h00000010, 32'hAAAA1111);

    // --------------------------------
    // 4) Read Updated Data (hit, expect AAAA1111)
    // --------------------------------
    cache_read(32'h00000010);

    // --------------------------------
    // 5) Force eviction of the DIRTY line:
    //    tag=1, index=1 (same set), offset=5 (avoids aliasing
    //    with the write-back address of the evicted line).
    //    Expect: hit=0 (miss), and this MUST trigger WRITE_BACK
    //    before ALLOCATE, writing AAAA1111 to memory word 0x10.
    //    The newly allocated line comes from fresh memory[0x15]
    //    (=0xD2, untouched init value), so data_out here will be D2 -
    //    it's a different word, this step is just to force the evict.
    // --------------------------------
    cache_read(32'h00000115);

    // --------------------------------
    // 6) Evict again with a THIRD tag, same index, offset=0.
    //    The line being evicted now (tag=1) is clean, so this
    //    should skip WRITE_BACK and go straight to ALLOCATE.
    //    Because offset=0 here, this fetches memory word 0x10 -
    //    exactly where step 5 wrote AAAA1111 back to.
    //    Expect: hit=0 (miss), data_out = AAAA1111.
    //    This is the proof that the write-back in step 5 actually
    //    landed in main memory correctly.
    // --------------------------------
    cache_read(32'h00000210);

    #20;
    $display("If step 6 printed data_out=aaaa1111, the dirty write-back path is verified correctly.");

    #20;
    $finish;

end

endmodule