///----------------------------------------------------------------------------
//
//  Copyright 2022 Darren Olafson
//
//  MiSTer Copyright (C) 2017 Sorgelig
//
//----------------------------------------------------------------------------
// Pocket pass-through tile cache (see cache.v).

module tile_cache
(
    input reset,
    input clk,

    input cache_req,
    input [17:0] cache_addr,

    output reg cache_valid,
    output [31:0] cache_data,

    input  [31:0] rom_data,
    input  rom_valid,

    output reg rom_req,
    output reg [17:0] rom_addr
);

assign cache_data = rom_data;

always @(posedge clk) begin
    if (reset) begin
        rom_req     <= 1'b0;
        rom_addr    <= 18'd0;
        cache_valid <= 1'b0;
    end else begin
        rom_req     <= cache_req;
        rom_addr    <= cache_addr;
        cache_valid <= cache_req & rom_valid;
    end
end

endmodule
