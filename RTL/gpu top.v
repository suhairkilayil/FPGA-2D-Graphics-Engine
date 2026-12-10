
`timescale 1ns / 1ps

module gpu_top #(
    parameter FB_W       = 320,
    parameter FB_H       = 240,
    parameter CMD_ADDR_W = 13
)(
    input wire clk,
    input wire reset,
    input wire start,

    // Command BRAM interface
    output wire                  cmd_bram_en,
    output wire [CMD_ADDR_W-1:0] cmd_bram_addr,
    input  wire [31:0]           cmd_bram_dout,

    input wire [CMD_ADDR_W:0] command_count,

    // Framebuffer interface
    output wire        fb_ena,
    output wire [16:0] fb_addra,
    output wire [15:0] fb_dina,
    output wire [1:0]  fb_wea,

    // Main status
    output wire busy,
    output wire done,

    // Existing ILA signals
    output wire [3:0] debug_state,
    output wire debug_start,
    output wire [CMD_ADDR_W:0] debug_command_count,

    // Additional ILA signals
    output wire graphics_busy_debug,
    output wire graphics_done_debug,

    output wire [8:0] debug_rect_x,
    output wire [7:0] debug_rect_y,
    output wire [8:0] debug_rect_w,
    output wire [7:0] debug_rect_h,
    output wire [15:0] debug_rect_color,

    output wire debug_cmd_bram_en,
    output wire [CMD_ADDR_W-1:0] debug_cmd_bram_addr,
    output wire [31:0] debug_cmd_bram_dout
);

    wire graphics_start;
    wire graphics_busy;
    wire graphics_done;

    wire command_busy;
    wire command_done;

    wire [8:0] rect_x;
    wire [7:0] rect_y;
    wire [8:0] rect_w;
    wire [7:0] rect_h;
    wire [15:0] rect_color;

    // Main status
    assign busy = command_busy;
    assign done = command_done;

    // Graphics engine status
    assign graphics_busy_debug = graphics_busy;
    assign graphics_done_debug = graphics_done;

    // Decoded rectangle signals
    assign debug_rect_x = rect_x;
    assign debug_rect_y = rect_y;
    assign debug_rect_w = rect_w;
    assign debug_rect_h = rect_h;
    assign debug_rect_color = rect_color;

    // Command BRAM debug signals
    assign debug_cmd_bram_en   = cmd_bram_en;
    assign debug_cmd_bram_addr = cmd_bram_addr;
    assign debug_cmd_bram_dout = cmd_bram_dout;

    // Command controller
    gpu_command_controller #(
        .CMD_ADDR_W(CMD_ADDR_W)
    ) COMMAND_CONTROLLER (
        .clk(clk),
        .reset(reset),
        .start(start),
        .command_count(command_count),

        .cmd_bram_en(cmd_bram_en),
        .cmd_bram_addr(cmd_bram_addr),
        .cmd_bram_dout(cmd_bram_dout),

        .rect_x(rect_x),
        .rect_y(rect_y),
        .rect_w(rect_w),
        .rect_h(rect_h),
        .rect_color(rect_color),

        .graphics_start(graphics_start),
        .graphics_busy(graphics_busy),
        .graphics_done(graphics_done),

        .busy(command_busy),
        .done(command_done),

        .debug_state(debug_state),
        .debug_start(debug_start),
        .debug_command_count(debug_command_count)
    );

    // Graphics engine
    graphics_engine #(
        .FB_W(FB_W),
        .FB_H(FB_H)
    ) GRAPHICS (
        .clk(clk),
        .reset(reset),
        .start(graphics_start),

        .rect_x(rect_x),
        .rect_y(rect_y),
        .rect_w(rect_w),
        .rect_h(rect_h),
        .rect_color(rect_color),

        .fb_ena(fb_ena),
        .fb_addra(fb_addra),
        .fb_dina(fb_dina),
        .fb_wea(fb_wea),

        .busy(graphics_busy),
        .done(graphics_done)
    );

endmodule
