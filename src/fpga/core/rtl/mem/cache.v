///----------------------------------------------------------------------------
//
//  Copyright 2022 Darren Olafson
//
//  MiSTer Copyright (C) 2017 Sorgelig
//
//----------------------------------------------------------------------------
// Pocket pass-through: MiSTer 1024-entry tag arrays do not fit 5CEBA4.
// segment.vhd already provides a one-word hit cache. A small M10K cache was
// tried in v0.2 but broke tile/prog reads (sync BRAM latency); revisit later.

module cache
(
    input reset,
    input clk,

    input cache_req,
    input [22:0] cache_addr,

    output reg cache_valid,
    output [15:0] cache_data,

    input  [15:0] rom_data,
    input  rom_valid,

    output reg rom_req,
    output reg [22:0] rom_addr
);

assign cache_data = rom_data;

always @(posedge clk) begin
    if (reset) begin
        rom_req     <= 1'b0;
        rom_addr    <= 23'd0;
        cache_valid <= 1'b0;
    end else begin
        rom_req     <= cache_req;
        rom_addr    <= cache_addr;
        cache_valid <= cache_req & rom_valid;
    end
end

endmodule
