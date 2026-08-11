`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/09/2026 12:09:58 AM
// Design Name: 
// Module Name: Cache_Controller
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



module Cache_Controller(
    input clk,
    input reset,
    input read,
    input write,
    input [31:0] address,
    input [31:0] write_data,

    output reg hit,
    output reg ready,          // pulses high for 1 cycle when the request completes
    output reg [31:0] data_out
);

//=============================
// FSM State Encoding
//=============================

localparam IDLE       = 3'd0,
           COMPARE     = 3'd1,
           WRITE_BACK  = 3'd2,
           ALLOCATE    = 3'd3,
           UPDATE      = 3'd4,
           DONE        = 3'd5;

reg [2:0] state, next_state;

//=============================
// Latched Request Info
//=============================

reg [31:0] addr_reg;    // address latched at start of transaction
reg [31:0] wdata_reg;   // write data latched at start of transaction
reg        write_pending;
reg        orig_hit;    // whether the ORIGINAL access was a hit (drives the `hit` output)

//=============================
// Address Decoder (decodes the latched address)
//=============================

wire [23:0] tag_l;
wire [3:0]  index_l;
wire [3:0]  offset_l;

Address_Decoder decoder(
    .address(addr_reg),
    .tag(tag_l),
    .index(index_l),
    .offset(offset_l)
);

//=============================
// Cache Array Signals
//=============================

wire [31:0] cache_data;
wire [23:0] cache_tag;
wire        valid_bit;
wire        dirty_bit;

reg         data_we;
reg [31:0]  data_in_mux;

reg         tag_we;
reg         valid_we, valid_in_reg;
reg         dirty_we, dirty_in_reg;

Data_Array data_mem(
    .clk(clk),
    .write_enable(data_we),
    .index(index_l),
    .data_in(data_in_mux),
    .data_out(cache_data)
);

Tag_Array tag_mem(
    .clk(clk),
    .write_enable(tag_we),
    .index(index_l),
    .tag_in(tag_l),
    .tag_out(cache_tag)
);

Valid_Array valid_mem(
    .clk(clk),
    .write_enable(valid_we),
    .index(index_l),
    .valid_in(valid_in_reg),
    .valid_out(valid_bit)
);

Dirty_Array dirty_mem(
    .clk(clk),
    .write_enable(dirty_we),
    .index(index_l),
    .dirty_in(dirty_in_reg),
    .dirty_out(dirty_bit)
);

//=============================
// Tag Comparator
//=============================

wire hit_signal;

Tag_Comparator comparator(
    .cache_tag(cache_tag),
    .input_tag(tag_l),
    .valid_bit(valid_bit),
    .hit(hit_signal)
);

//=============================
// Main Memory
//=============================

reg         mem_read_en, mem_write_en;
reg [31:0]  mem_addr_mux;
reg [31:0]  mem_wdata_mux;
wire [31:0] mem_data;

Main_Memory mem(
    .clk(clk),
    .read(mem_read_en),
    .write(mem_write_en),
    .address(mem_addr_mux),
    .write_data(mem_wdata_mux),
    .data_out(mem_data)
);

//=============================
// Performance Counter
// access/hit are tied to the LIVE combinational hit_signal during COMPARE,
// so the counters sample the correct value on the same edge they pulse on.
//=============================

reg perf_access;

wire [31:0] hit_count, miss_count, access_count;

Performance_Counter perf(
    .clk(clk),
    .reset(reset),
    .access(perf_access),
    .hit(hit_signal),
    .hit_count(hit_count),
    .miss_count(miss_count),
    .access_count(access_count)
);

//=============================
// Next-state logic (combinational)
//=============================

always @(*) begin
    next_state = state;
    case(state)
        IDLE:       next_state = (read || write) ? COMPARE : IDLE;
        COMPARE:    next_state = hit_signal ? UPDATE :
                                  (valid_bit && dirty_bit) ? WRITE_BACK : ALLOCATE;
        WRITE_BACK: next_state = ALLOCATE;
        ALLOCATE:   next_state = UPDATE;
        UPDATE:     next_state = DONE;
        DONE:       next_state = IDLE;
        default:    next_state = IDLE;
    endcase
end

//=============================
// Datapath control signals (combinational, Mealy-style).
// Driving these purely from `state` means each array/memory write is
// sampled correctly on the edge LEAVING the state that computes it -
// no extra cycle of lag, no stale data captured.
//=============================

always @(*) begin
    data_we      = 1'b0;
    data_in_mux  = 32'b0;
    tag_we       = 1'b0;
    valid_we     = 1'b0;
    valid_in_reg = 1'b0;
    dirty_we     = 1'b0;
    dirty_in_reg = 1'b0;
    mem_read_en  = 1'b0;
    mem_write_en = 1'b0;
    mem_addr_mux = 32'b0;
    mem_wdata_mux= 32'b0;
    perf_access  = 1'b0;

    case(state)

        COMPARE: begin
            perf_access = 1'b1;
            if(hit_signal && write_pending) begin
                // write hit: update data in place, mark line dirty
                data_we      = 1'b1;
                data_in_mux  = wdata_reg;
                dirty_we     = 1'b1;
                dirty_in_reg = 1'b1;
            end
        end

        WRITE_BACK: begin
            // evict the current (old) dirty line back to main memory
            mem_write_en  = 1'b1;
            mem_addr_mux  = {cache_tag, index_l, 4'b0000};
            mem_wdata_mux = cache_data;
        end

        ALLOCATE: begin
            // fetch the new line from main memory into the cache
            mem_read_en  = 1'b1;
            mem_addr_mux = addr_reg;

            data_we      = 1'b1;
            data_in_mux  = mem_data;

            tag_we       = 1'b1;

            valid_we     = 1'b1;
            valid_in_reg = 1'b1;

            dirty_we     = 1'b1;
            dirty_in_reg = 1'b0;
        end

        UPDATE: begin
            // arrays now hold the freshly-allocated line (if this was a miss)
            if(write_pending) begin
                // write-allocate: apply the pending write on top of the line
                data_we      = 1'b1;
                data_in_mux  = wdata_reg;
                dirty_we     = 1'b1;
                dirty_in_reg = 1'b1;
            end
        end

    endcase
end

//=============================
// Sequential: state register + request latch + outputs
//=============================

always @(posedge clk or posedge reset) begin
    if(reset) begin
        state         <= IDLE;
        hit           <= 1'b0;
        ready         <= 1'b0;
        data_out      <= 32'b0;
        addr_reg      <= 32'b0;
        wdata_reg     <= 32'b0;
        write_pending <= 1'b0;
        orig_hit      <= 1'b0;
    end
    else begin
        state <= next_state;
        ready <= 1'b0;

        case(state)

            IDLE: begin
                hit <= 1'b0;
                if(read || write) begin
                    addr_reg      <= address;
                    wdata_reg     <= write_data;
                    write_pending <= write;
                end
            end

            COMPARE: begin
                orig_hit <= hit_signal;
            end

            UPDATE: begin
                if(!write_pending)
                    data_out <= cache_data;   // correct: reflects post-allocate array on a miss
            end

            DONE: begin
                hit   <= orig_hit;
                ready <= 1'b1;
            end

            default: ; // WRITE_BACK, ALLOCATE: no output register updates needed

        endcase
    end
end

endmodule