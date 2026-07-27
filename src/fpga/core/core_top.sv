//
// User core top-level
//
// Instantiated by the real top-level: apf_top
//

`default_nettype none

module core_top (

//
// physical connections
//

///////////////////////////////////////////////////
// clock inputs 74.25mhz. not phase aligned, so treat these domains as asynchronous

input   wire            clk_74a, // mainclk1
input   wire            clk_74b, // mainclk1 

///////////////////////////////////////////////////
// cartridge interface
// switches between 3.3v and 5v mechanically
// output enable for multibit translators controlled by pic32

// GBA AD[15:8]
inout   wire    [7:0]   cart_tran_bank2,
output  wire            cart_tran_bank2_dir,

// GBA AD[7:0]
inout   wire    [7:0]   cart_tran_bank3,
output  wire            cart_tran_bank3_dir,

// GBA A[23:16]
inout   wire    [7:0]   cart_tran_bank1,
output  wire            cart_tran_bank1_dir,

// GBA [7] PHI#
// GBA [6] WR#
// GBA [5] RD#
// GBA [4] CS1#/CS#
//     [3:0] unwired
inout   wire    [7:4]   cart_tran_bank0,
output  wire            cart_tran_bank0_dir,

// GBA CS2#/RES#
inout   wire            cart_tran_pin30,
output  wire            cart_tran_pin30_dir,
// when GBC cart is inserted, this signal when low or weak will pull GBC /RES low with a special circuit
// the goal is that when unconfigured, the FPGA weak pullups won't interfere.
// thus, if GBC cart is inserted, FPGA must drive this high in order to let the level translators
// and general IO drive this pin.
output  wire            cart_pin30_pwroff_reset,

// GBA IRQ/DRQ
inout   wire            cart_tran_pin31,
output  wire            cart_tran_pin31_dir,

// infrared
input   wire            port_ir_rx,
output  wire            port_ir_tx,
output  wire            port_ir_rx_disable, 

// GBA link port
inout   wire            port_tran_si,
output  wire            port_tran_si_dir,
inout   wire            port_tran_so,
output  wire            port_tran_so_dir,
inout   wire            port_tran_sck,
output  wire            port_tran_sck_dir,
inout   wire            port_tran_sd,
output  wire            port_tran_sd_dir,
 
///////////////////////////////////////////////////
// cellular psram 0 and 1, two chips (64mbit x2 dual die per chip)

output  wire    [21:16] cram0_a,
inout   wire    [15:0]  cram0_dq,
input   wire            cram0_wait,
output  wire            cram0_clk,
output  wire            cram0_adv_n,
output  wire            cram0_cre,
output  wire            cram0_ce0_n,
output  wire            cram0_ce1_n,
output  wire            cram0_oe_n,
output  wire            cram0_we_n,
output  wire            cram0_ub_n,
output  wire            cram0_lb_n,

output  wire    [21:16] cram1_a,
inout   wire    [15:0]  cram1_dq,
input   wire            cram1_wait,
output  wire            cram1_clk,
output  wire            cram1_adv_n,
output  wire            cram1_cre,
output  wire            cram1_ce0_n,
output  wire            cram1_ce1_n,
output  wire            cram1_oe_n,
output  wire            cram1_we_n,
output  wire            cram1_ub_n,
output  wire            cram1_lb_n,

///////////////////////////////////////////////////
// sdram, 512mbit 16bit

output  wire    [12:0]  dram_a,
output  wire    [1:0]   dram_ba,
inout   wire    [15:0]  dram_dq,
output  wire    [1:0]   dram_dqm,
output  wire            dram_clk,
output  wire            dram_cke,
output  wire            dram_ras_n,
output  wire            dram_cas_n,
output  wire            dram_we_n,

///////////////////////////////////////////////////
// sram, 1mbit 16bit

output  wire    [16:0]  sram_a,
inout   wire    [15:0]  sram_dq,
output  wire            sram_oe_n,
output  wire            sram_we_n,
output  wire            sram_ub_n,
output  wire            sram_lb_n,

///////////////////////////////////////////////////
// vblank driven by dock for sync in a certain mode

input   wire            vblank,

///////////////////////////////////////////////////
// i/o to 6515D breakout usb uart

output  wire            dbg_tx,
input   wire            dbg_rx,

///////////////////////////////////////////////////
// i/o pads near jtag connector user can solder to

output  wire            user1,
input   wire            user2,

///////////////////////////////////////////////////
// RFU internal i2c bus 

inout   wire            aux_sda,
output  wire            aux_scl,

///////////////////////////////////////////////////
// RFU, do not use
output  wire            vpll_feed,


//
// logical connections
//

///////////////////////////////////////////////////
// video, audio output to scaler
output  wire    [23:0]  video_rgb,
output  wire            video_rgb_clock,
output  wire            video_rgb_clock_90,
output  wire            video_de,
output  wire            video_skip,
output  wire            video_vs,
output  wire            video_hs,
    
output  wire            audio_mclk,
input   wire            audio_adc,
output  wire            audio_dac,
output  wire            audio_lrck,

///////////////////////////////////////////////////
// bridge bus connection
// synchronous to clk_74a
output  wire            bridge_endian_little,
input   wire    [31:0]  bridge_addr,
input   wire            bridge_rd,
output  reg     [31:0]  bridge_rd_data,
input   wire            bridge_wr,
input   wire    [31:0]  bridge_wr_data,

///////////////////////////////////////////////////
// controller data
// 
// key bitmap:
//   [0]    dpad_up
//   [1]    dpad_down
//   [2]    dpad_left
//   [3]    dpad_right
//   [4]    face_a
//   [5]    face_b
//   [6]    face_x
//   [7]    face_y
//   [8]    trig_l1
//   [9]    trig_r1
//   [10]   trig_l2
//   [11]   trig_r2
//   [12]   trig_l3
//   [13]   trig_r3
//   [14]   face_select
//   [15]   face_start
// joy values - unsigned
//   [ 7: 0] lstick_x
//   [15: 8] lstick_y
//   [23:16] rstick_x
//   [31:24] rstick_y
// trigger values - unsigned
//   [ 7: 0] ltrig
//   [15: 8] rtrig
//
input   wire    [15:0]  cont1_key,
input   wire    [15:0]  cont2_key,
input   wire    [15:0]  cont3_key,
input   wire    [15:0]  cont4_key,
input   wire    [31:0]  cont1_joy,
input   wire    [31:0]  cont2_joy,
input   wire    [31:0]  cont3_joy,
input   wire    [31:0]  cont4_joy,
input   wire    [15:0]  cont1_trig,
input   wire    [15:0]  cont2_trig,
input   wire    [15:0]  cont3_trig,
input   wire    [15:0]  cont4_trig
    
);

// not using the IR port, so turn off both the LED, and
// disable the receive circuit to save power
assign port_ir_tx = 0;
assign port_ir_rx_disable = 1;

// bridge endianness
assign bridge_endian_little = 0;

// cart is unused, so set all level translators accordingly
// directions are 0:IN, 1:OUT
assign cart_tran_bank3 = 8'hzz;
assign cart_tran_bank3_dir = 1'b0;
assign cart_tran_bank2 = 8'hzz;
assign cart_tran_bank2_dir = 1'b0;
assign cart_tran_bank1 = 8'hzz;
assign cart_tran_bank1_dir = 1'b0;
assign cart_tran_bank0 = 4'hf;
assign cart_tran_bank0_dir = 1'b1;
assign cart_tran_pin30 = 1'b0;      // reset or cs2, we let the hw control it by itself
assign cart_tran_pin30_dir = 1'bz;
assign cart_pin30_pwroff_reset = 1'b0;  // hardware can control this
assign cart_tran_pin31 = 1'bz;      // input
assign cart_tran_pin31_dir = 1'b0;  // input

// link port is input only
assign port_tran_so = 1'bz;
assign port_tran_so_dir = 1'b0;     // SO is output only
assign port_tran_si = 1'bz;
assign port_tran_si_dir = 1'b0;     // SI is input only
assign port_tran_sck = 1'bz;
assign port_tran_sck_dir = 1'b0;    // clock direction can change
assign port_tran_sd = 1'bz;
assign port_tran_sd_dir = 1'b0;     // SD is input and not used

// tie off the rest of the pins we are not using
assign cram0_a = 'h0;
assign cram0_dq = {16{1'bZ}};
assign cram0_clk = 0;
assign cram0_adv_n = 1;
assign cram0_cre = 0;
assign cram0_ce0_n = 1;
assign cram0_ce1_n = 1;
assign cram0_oe_n = 1;
assign cram0_we_n = 1;
assign cram0_ub_n = 1;
assign cram0_lb_n = 1;

assign cram1_a = 'h0;
assign cram1_dq = {16{1'bZ}};
assign cram1_clk = 0;
assign cram1_adv_n = 1;
assign cram1_cre = 0;
assign cram1_ce0_n = 1;
assign cram1_ce1_n = 1;
assign cram1_oe_n = 1;
assign cram1_we_n = 1;
assign cram1_ub_n = 1;
assign cram1_lb_n = 1;

// SDRAM driven by rallybike_game + PLL phase clock
wire [12:0] sdram_a;
wire  [1:0] sdram_ba;
wire        sdram_cke, sdram_ncs, sdram_ncas, sdram_nras, sdram_nwe;
wire        sdram_dqml, sdram_dqmh;
wire        clk_sdram;

assign dram_a = sdram_a;
assign dram_ba = sdram_ba;
assign dram_dqm = {sdram_dqmh, sdram_dqml};
assign dram_cke = sdram_cke;
assign dram_ras_n = sdram_nras;
assign dram_cas_n = sdram_ncas;
assign dram_we_n = sdram_nwe;
// Pocket has no discrete CS pin; nCS stays internal to the controller.
pin_ddio_clk dram_clk_ddio (
    .datain_h(1'b1),
    .datain_l(1'b0),
    .outclock(clk_sdram),
    .dataout(dram_clk)
);

assign sram_a = 'h0;
assign sram_dq = {16{1'bZ}};
assign sram_oe_n  = 1;
assign sram_we_n  = 1;
assign sram_ub_n  = 1;
assign sram_lb_n  = 1;

assign dbg_tx = 1'bZ;
assign user1 = 1'bZ;
assign aux_scl = 1'bZ;
assign vpll_feed = 1'bZ;


// for bridge write data, we just broadcast it to all bus devices
// for bridge read data, we have to mux it
// add your own devices here
always @(*) begin
    casex(bridge_addr)
    default: begin
        bridge_rd_data <= 0;
    end
    32'hF8xxxxxx: begin
        bridge_rd_data <= cmd_bridge_rd_data;
    end
    endcase
end


//
// host/target command handler
//
    wire            reset_n;                // driven by host commands, can be used as core-wide reset
    wire    [31:0]  cmd_bridge_rd_data;
    
// bridge host commands
// synchronous to clk_74a
    wire            status_boot_done = pll_core_locked; 
    wire            status_setup_done = pll_core_locked; // rising edge triggers a target command
    wire            status_running = reset_n; // we are running as soon as reset_n goes high

    wire            dataslot_requestread;
    wire    [15:0]  dataslot_requestread_id;
    wire            dataslot_requestread_ack = 1;
    wire            dataslot_requestread_ok = 1;

    wire            dataslot_requestwrite;
    wire    [15:0]  dataslot_requestwrite_id;
    wire            dataslot_requestwrite_ack = 1;
    wire            dataslot_requestwrite_ok = 1;

    wire            dataslot_allcomplete;

    wire            savestate_supported;
    wire    [31:0]  savestate_addr;
    wire    [31:0]  savestate_size;
    wire    [31:0]  savestate_maxloadsize;

    wire            savestate_start;
    wire            savestate_start_ack;
    wire            savestate_start_busy;
    wire            savestate_start_ok;
    wire            savestate_start_err;

    wire            savestate_load;
    wire            savestate_load_ack;
    wire            savestate_load_busy;
    wire            savestate_load_ok;
    wire            savestate_load_err;
    
    wire            osnotify_inmenu;

// bridge target commands
// synchronous to clk_74a


// bridge data slot access

    wire    [9:0]   datatable_addr;
    wire            datatable_wren;
    wire    [31:0]  datatable_data;
    wire    [31:0]  datatable_q;

core_bridge_cmd icb (

    .clk                ( clk_74a ),
    .reset_n            ( reset_n ),

    .bridge_endian_little   ( bridge_endian_little ),
    .bridge_addr            ( bridge_addr ),
    .bridge_rd              ( bridge_rd ),
    .bridge_rd_data         ( cmd_bridge_rd_data ),
    .bridge_wr              ( bridge_wr ),
    .bridge_wr_data         ( bridge_wr_data ),
    
    .status_boot_done       ( status_boot_done ),
    .status_setup_done      ( status_setup_done ),
    .status_running         ( status_running ),

    .dataslot_requestread       ( dataslot_requestread ),
    .dataslot_requestread_id    ( dataslot_requestread_id ),
    .dataslot_requestread_ack   ( dataslot_requestread_ack ),
    .dataslot_requestread_ok    ( dataslot_requestread_ok ),

    .dataslot_requestwrite      ( dataslot_requestwrite ),
    .dataslot_requestwrite_id   ( dataslot_requestwrite_id ),
    .dataslot_requestwrite_ack  ( dataslot_requestwrite_ack ),
    .dataslot_requestwrite_ok   ( dataslot_requestwrite_ok ),

    .dataslot_allcomplete   ( dataslot_allcomplete ),

    .savestate_supported    ( savestate_supported ),
    .savestate_addr         ( savestate_addr ),
    .savestate_size         ( savestate_size ),
    .savestate_maxloadsize  ( savestate_maxloadsize ),

    .savestate_start        ( savestate_start ),
    .savestate_start_ack    ( savestate_start_ack ),
    .savestate_start_busy   ( savestate_start_busy ),
    .savestate_start_ok     ( savestate_start_ok ),
    .savestate_start_err    ( savestate_start_err ),

    .savestate_load         ( savestate_load ),
    .savestate_load_ack     ( savestate_load_ack ),
    .savestate_load_busy    ( savestate_load_busy ),
    .savestate_load_ok      ( savestate_load_ok ),
    .savestate_load_err     ( savestate_load_err ),

    .osnotify_inmenu        ( osnotify_inmenu ),
    
    .datatable_addr         ( datatable_addr ),
    .datatable_wren         ( datatable_wren ),
    .datatable_data         ( datatable_data ),
    .datatable_q            ( datatable_q ),

);

///////////////////////////////////////////////
// System
///////////////////////////////////////////////

wire osnotify_inmenu_s;

synch_3 OSD_S (osnotify_inmenu, osnotify_inmenu_s, clk_sys);

///////////////////////////////////////////////
// ROM
///////////////////////////////////////////////

reg         ioctl_download = 0;
wire        ioctl_wr;
wire [24:0] ioctl_addr;
wire  [7:0] ioctl_dout;

always @(posedge clk_74a) begin
    if (dataslot_requestwrite)     ioctl_download <= 1;
    else if (dataslot_allcomplete) ioctl_download <= 0;
end

data_loader #(
    .ADDRESS_MASK_UPPER_4(4'h0),
    .ADDRESS_SIZE(25),
    // Pocket has no MiSTer-style ioctl_wait stall; pace writes so SDRAM
    // can finish each 32-bit burst (download_buffer flushes every 4 bytes).
    // APF delivers ~every 75 cycles @74 MHz — stay well under that.
    .WRITE_MEM_CLOCK_DELAY(16)
) rom_loader (
    .clk_74a(clk_74a),
    .clk_memory(clk_sys),

    .bridge_wr(bridge_wr),
    .bridge_endian_little(bridge_endian_little),
    .bridge_addr(bridge_addr),
    .bridge_wr_data(bridge_wr_data),

    .write_en(ioctl_wr),
    .write_addr(ioctl_addr),
    .write_data(ioctl_dout)
);


// Interact / bridge settings
// 0x10000000 orientation / scaler nibble
// 0x20000000 DSW A
// 0x30000000 DSW B
// 0x40000000 options: [0]=scroll debug, [2:1]=OPL2 vol, [3]=68k turbo, [4]=NTSC refresh
// 0x80000000 reset pulse
reg        cs_reset;
reg  [7:0] cs_orient  = 8'h02; // bit1=vertical → scaler slot 1 @ 270° (MiSTer rotate_ccw=1)
reg  [7:0] cs_dsw_a   = 8'h01; // upright
reg  [7:0] cs_dsw_b   = 8'h00;
reg  [7:0] cs_opts    = 8'h00;

wire [7:0] bridge_wr_byte = bridge_wr_data[7:0] | bridge_wr_data[31:24];

always @(posedge clk_74a) begin
  if (bridge_wr) begin
    casex (bridge_addr)
      32'h10xxxxxx: cs_orient <= bridge_wr_byte;
      32'h20xxxxxx: cs_dsw_a  <= bridge_wr_byte;
      32'h30xxxxxx: cs_dsw_b  <= bridge_wr_byte;
      32'h40xxxxxx: cs_opts   <= bridge_wr_byte;
      32'h80xxxxxx: cs_reset  <= ~cs_reset;
    endcase
  end
end

wire [7:0] ORIENT, DSW_A, DSW_B, OPTS;
synch_3 #(.WIDTH(8)) orient_s (cs_orient, ORIENT, clk_sys);
synch_3 #(.WIDTH(8)) dswa_s   (cs_dsw_a,  DSW_A,  clk_sys);
synch_3 #(.WIDTH(8)) dswb_s   (cs_dsw_b,  DSW_B,  clk_sys);
synch_3 #(.WIDTH(8)) opts_s   (cs_opts,   OPTS,   clk_sys);

reg last_do_reset;
reg manual_reset = 1'b0;
reg [24:0] reset_count = 25'b0;

always @(posedge clk_sys) begin
        last_do_reset <= cs_reset;
        if (~manual_reset && (cs_reset != last_do_reset)) begin
                reset_count <= 25'd1;
                manual_reset <= 1'b1;
        end else if (reset_count == 25'b0001111111111111111111111) begin
                reset_count <= 25'b0;
                manual_reset <= 1'b0;
        end else if (manual_reset) begin
                reset_count <= reset_count + 25'd1;
        end
end

///////////////////////////////////////////////
// Control — map Pocket pad to MiSTer joy bits
///////////////////////////////////////////////

wire [15:0] pad1, pad2;
synch_3 #(.WIDTH(16)) cont1_key_s (cont1_key, pad1, clk_sys);
synch_3 #(.WIDTH(16)) cont2_key_s (cont2_key, pad2, clk_sys);

// Pocket: 0up 1down 2left 3right 4a 5b 6x 7y 8l 9r 14sel 15start
// MiSTer: 0right 1left 2down 3up 4btn1 5btn2 6btn3 7btn4 8start 9start2 10coin 11coin2 12pause
wire [15:0] joy0, joy1;
assign joy0 = {
    3'b0,
    pad1[8] | pad2[8],
    pad1[14] | pad2[14],
    pad1[14] | pad2[14],
    pad2[15],
    pad1[15],
    pad1[7],
    pad1[6],
    pad1[5],
    pad1[4],
    pad1[0],
    pad1[1],
    pad1[2],
    pad1[3]
};
assign joy1 = {
    3'b0,
    pad2[8],
    pad2[14],
    pad2[14],
    pad2[15],
    pad2[15],
    pad2[7],
    pad2[6],
    pad2[5],
    pad2[4],
    pad2[0],
    pad2[1],
    pad2[2],
    pad2[3]
};

wire reset_game = ~reset_n | ioctl_download | manual_reset;

wire [63:0] status;
assign status[0] = 1'b0;
assign status[3] = ~ORIENT[1];
assign status[15] = OPTS[3];
assign status[19] = OPTS[4];
assign status[21:20] = 2'b00;
assign status[32] = OPTS[0];
assign status[44:43] = OPTS[2:1];
assign status[63:45] = '0;
assign status[42:33] = '0;
assign status[31:22] = '0;
assign status[18:16] = '0;
assign status[14:4] = '0;
assign status[2:1] = '0;

wire        ce_pix;
wire [23:0] rgb_out;
wire        game_hsync, game_vsync, game_hblank, game_vblank;
wire [15:0] audio_l, audio_r;
wire        ioctl_wait;

rallybike_game u_game (
    .clk_sys(clk_sys),
    .pll_locked(pll_core_locked),
    .reset_in(reset_game),

    .ioctl_download(ioctl_download),
    .ioctl_wr(ioctl_wr),
    .ioctl_addr(ioctl_addr),
    .ioctl_dout(ioctl_dout),
    .ioctl_index(16'd0),
    .ioctl_wait(ioctl_wait),

    .joy0(joy0),
    .joy1(joy1),
    .status(status),
    .dsw_a(DSW_A),
    .dsw_b(DSW_B),
    .dsw_c(8'h00),

    .ce_pix(ce_pix),
    .rgb_out(rgb_out),
    .hsync(game_hsync),
    .vsync(game_vsync),
    .hblank(game_hblank),
    .vblank(game_vblank),

    .AUDIO_L(audio_l),
    .AUDIO_R(audio_r),

    .SDRAM_A(sdram_a),
    .SDRAM_BA(sdram_ba),
    .SDRAM_DQ(dram_dq),
    .SDRAM_CKE(sdram_cke),
    .SDRAM_nCS(sdram_ncs),
    .SDRAM_nCAS(sdram_ncas),
    .SDRAM_nRAS(sdram_nras),
    .SDRAM_nWE(sdram_nwe),
    .SDRAM_DQML(sdram_dqml),
    .SDRAM_DQMH(sdram_dqmh)
);

///////////////////////////////////////////////
// Video output
///////////////////////////////////////////////

// Capture game pixels on ce_pix (~7 MHz enable in 70 MHz domain).
reg [23:0] pix_rgb;
reg        pix_hb, pix_vb;
reg        pix_hs, pix_vs;

always @(posedge clk_sys) begin
        if (ce_pix) begin
                pix_rgb <= rgb_out;
                pix_hb  <= game_hblank;
                pix_vb  <= game_vblank;
                // video_timing drives sync active-low; invert to active-high levels
                pix_hs  <= ~game_hsync;
                pix_vs  <= ~game_vsync;
        end
end

// Bring orientation into the pixel-clock domain.
wire [7:0] ORIENT_pix;
synch_3 #(.WIDTH(8)) orient_pix_s (ORIENT, ORIENT_pix, clk_pix);

// video.json (jotego-style):
//  0 = H320 rot0, 1 = V320@270, 2 = V320@90, 3 = H304, 4 = V304@270, 5 = V304@90
// ORIENT[1]=vertical, [2]=H304 crop, [4]=CW(90) vs CCW(270)
wire [2:0] scaler_slot = ORIENT_pix[1]
        ? (ORIENT_pix[4]
                ? (ORIENT_pix[2] ? 3'd5 : 3'd2)   // CW
                : (ORIENT_pix[2] ? 3'd4 : 3'd1))  // CCW (MiSTer rotate_ccw=1)
        : (ORIENT_pix[2] ? 3'd3 : 3'd0);

// Bagman/SEGASYS1 encoding: [23:16]=0, [15:13]=slot, [12:0]=0
wire [23:0] scaler_slot_cmd = {8'h0, scaler_slot, 13'h0};

reg video_de_reg;
reg video_hs_reg;
reg video_vs_reg;
reg [23:0] video_rgb_reg;
reg hs_prev;
reg vs_prev;

// Synchronize blanking/sync into clk_pix (separate PLL from ce_pix).
reg [1:0] hb_s, vb_s, hs_s, vs_s;
reg [23:0] rgb_s;
always @(posedge clk_pix) begin
        hb_s  <= {hb_s[0], pix_hb};
        vb_s  <= {vb_s[0], pix_vb};
        hs_s  <= {hs_s[0], pix_hs};
        vs_s  <= {vs_s[0], pix_vs};
        rgb_s <= pix_rgb;
end

wire video_active = ~(vb_s[1] | hb_s[1]);

assign video_rgb_clock = clk_pix;
assign video_rgb_clock_90 = clk_pix_90;
assign video_de = video_de_reg;
assign video_hs = video_hs_reg;
assign video_vs = video_vs_reg;
assign video_rgb = video_rgb_reg;
assign video_skip = 1'b0;

always @(posedge clk_pix) begin
        video_de_reg  <= 1'b0;
        video_rgb_reg <= scaler_slot_cmd;

        if (video_active) begin
                video_de_reg  <= 1'b1;
                video_rgb_reg <= rgb_s;
        end

        // Single-cycle HS/VS pulses for APF
        video_hs_reg <= ~hs_prev & hs_s[1];
        video_vs_reg <= ~vs_prev & vs_s[1];
        hs_prev <= hs_s[1];
        vs_prev <= vs_s[1];
end

///////////////////////////////////////////////
// Audio
///////////////////////////////////////////////

sound_i2s #(
        .CHANNEL_WIDTH(16),
        .SIGNED_INPUT(1)
) sound_i2s (
        .clk_74a(clk_74a),
        .clk_audio(clk_sys),
        .audio_l(audio_l),
        .audio_r(audio_r),
        .audio_mclk(audio_mclk),
        .audio_lrck(audio_lrck),
        .audio_dac(audio_dac)
);

///////////////////////////////////////////////
// Clocks
///////////////////////////////////////////////

wire clk_sys;
wire clk_pix;
wire clk_pix_90;
wire pll_core_locked;

mf_pllbase mp1 (
        .refclk   ( clk_74a ),
        .rst      ( 1'b0 ),
        .outclk_0 ( clk_sys ),
        .outclk_1 ( clk_pix ),
        .outclk_2 ( clk_pix_90 ),
        .outclk_3 ( clk_sdram ),
        .locked   ( pll_core_locked )
);

endmodule
