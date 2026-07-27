///----------------------------------------------------------------------------
// Pocket-sized 64-entry direct-mapped cache for 68k program ROM.
// Tags + data in M10K. Hit check accounts for 1-cycle sync BRAM read latency.
//----------------------------------------------------------------------------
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

localparam IDX_W   = 6;
localparam ENTRIES = 1 << IDX_W;
localparam TAG_W   = 23 - IDX_W;

localparam S_READY = 2'd0;
localparam S_MISS  = 2'd1;
localparam S_FILL  = 2'd2;

wire [IDX_W-1:0] idx = cache_addr[IDX_W-1:0];

reg [1:0]        state;
reg [IDX_W-1:0]  idx_r;
reg [IDX_W-1:0]  clr_addr;
reg              clearing;
reg              req_d;
reg [22:0]       addr_d;

wire [TAG_W:0] tag_q; // {valid, tag}
wire hit = req_d && tag_q[TAG_W] && (tag_q[TAG_W-1:0] == addr_d[22:IDX_W])
           && (state == S_READY) && !clearing;

reg  [15:0] cache_din;
wire [15:0] cache_dout;

assign cache_data = hit ? cache_dout : rom_data;

always @(posedge clk) begin
    req_d  <= cache_req;
    addr_d <= cache_addr;
    cache_valid <= hit || (cache_req && rom_valid && state == S_MISS);

    if (reset) begin
        state     <= S_READY;
        rom_req   <= 1'b0;
        clearing  <= 1'b1;
        clr_addr  <= {IDX_W{1'b0}};
    end else if (clearing) begin
        rom_req  <= 1'b0;
        clr_addr <= clr_addr + 1'b1;
        if (&clr_addr)
            clearing <= 1'b0;
    end else begin
        case (state)
        S_READY: begin
            rom_req <= 1'b0;
            // req_d/addr_d/tag_q aligned for previous cycle's request
            if (req_d && !hit) begin
                idx_r    <= addr_d[IDX_W-1:0];
                rom_addr <= addr_d;
                rom_req  <= 1'b1;
                state    <= S_MISS;
            end
        end
        S_MISS: begin
            if (rom_valid) begin
                cache_din <= rom_data;
                rom_req   <= 1'b0;
                state     <= S_FILL;
            end
        end
        S_FILL: begin
            state <= S_READY;
        end
        default: state <= S_READY;
        endcase
    end
end

dual_port_ram #(.LEN(ENTRIES), .DATA_WIDTH(TAG_W+1)) tag_ram (
    .clock_a ( clk ),
    .address_a ( clearing ? clr_addr : idx_r ),
    .wren_a ( clearing || (state == S_FILL) ),
    .data_a ( clearing ? {(TAG_W+1){1'b0}} : {1'b1, rom_addr[22:IDX_W]} ),
    .q_a ( ),

    .clock_b ( clk ),
    .address_b ( idx ),
    .wren_b ( 1'b0 ),
    .data_b ( {(TAG_W+1){1'b0}} ),
    .q_b ( tag_q )
);

dual_port_ram #(.LEN(ENTRIES), .DATA_WIDTH(16)) cache_ram (
    .clock_a ( clk ),
    .address_a ( idx_r ),
    .wren_a ( state == S_FILL ),
    .data_a ( cache_din ),
    .q_a ( ),

    .clock_b ( clk ),
    .address_b ( idx ),
    .wren_b ( 1'b0 ),
    .data_b ( 16'd0 ),
    .q_b ( cache_dout )
);

endmodule
