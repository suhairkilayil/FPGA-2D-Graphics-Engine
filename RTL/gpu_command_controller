
`timescale 1ns / 1ps

module gpu_command_controller #(
    parameter CMD_ADDR_W = 13
)(
    input wire clk,
    input wire reset,
    input wire start,

    input wire [CMD_ADDR_W:0] command_count,

    output reg cmd_bram_en,
    output reg [CMD_ADDR_W-1:0] cmd_bram_addr,
    input wire [31:0] cmd_bram_dout,

    output reg [8:0] rect_x,
    output reg [7:0] rect_y,
    output reg [8:0] rect_w,
    output reg [7:0] rect_h,
    output reg [15:0] rect_color,

    output reg graphics_start,
    input wire graphics_busy,
    input wire graphics_done,

    output reg busy,
    output reg done,

    output wire [3:0] debug_state,
    output wire debug_start,
    output wire [CMD_ADDR_W:0] debug_command_count,

    output wire [31:0] debug_command_low,
    output wire [63:0] debug_command_reg
);

    localparam IDLE         = 4'd0;
    localparam LOW_WAIT     = 4'd1;
    localparam LOW_CAPTURE  = 4'd2;
    localparam HIGH_WAIT    = 4'd3;
    localparam HIGH_CAPTURE = 4'd4;
    localparam DECODE       = 4'd5;
    localparam START_DRAW   = 4'd6;
    localparam WAIT_DRAW    = 4'd7;
    localparam FINISH       = 4'd8;

    reg [3:0] state;
    reg [CMD_ADDR_W:0] command_index;
    reg [63:0] command_reg;
    reg [31:0] command_low;

    assign debug_state = state;
    assign debug_start = start;
    assign debug_command_count = command_count;
    assign debug_command_low = command_low;
    assign debug_command_reg = command_reg;

    always @(posedge clk) begin
        if (reset) begin
            state          <= IDLE;
            cmd_bram_en    <= 1'b0;
            cmd_bram_addr  <= 0;
            command_index  <= 0;
            command_reg    <= 0;
            command_low    <= 0;

            rect_x         <= 0;
            rect_y         <= 0;
            rect_w         <= 0;
            rect_h         <= 0;
            rect_color     <= 0;

            graphics_start <= 1'b0;
            busy           <= 1'b0;
            done           <= 1'b0;
        end
        else begin
            cmd_bram_en    <= 1'b0;
            graphics_start <= 1'b0;

            case (state)

                IDLE: begin
                    busy <= 1'b0;

                    if (start) begin
                        command_index <= 0;
                        busy <= 1'b1;
                        done <= 1'b0;

                        if (command_count == 0)
                            state <= FINISH;
                        else begin
                            cmd_bram_addr <= 0;
                            cmd_bram_en <= 1'b1;
                            state <= LOW_WAIT;
                        end
                    end
                end

                LOW_WAIT: begin
                    state <= LOW_CAPTURE;
                end

                LOW_CAPTURE: begin
                    command_low <= cmd_bram_dout;

                    // High word: byte address 4
                    cmd_bram_addr <=
                        (command_index[CMD_ADDR_W-1:0] << 3) + 4;

                    cmd_bram_en <= 1'b1;
                    state <= HIGH_WAIT;
                end

                HIGH_WAIT: begin
                    state <= HIGH_CAPTURE;
                end

                HIGH_CAPTURE: begin
                    command_reg <= {cmd_bram_dout, command_low};
                    state <= DECODE;
                end

                DECODE: begin
                    rect_x     <= command_reg[8:0];
                    rect_y     <= command_reg[16:9];
                    rect_w     <= command_reg[25:17];
                    rect_h     <= command_reg[33:26];
                    rect_color <= command_reg[49:34];

                    state <= START_DRAW;
                end

                START_DRAW: begin
                    graphics_start <= 1'b1;
                    state <= WAIT_DRAW;
                end

                WAIT_DRAW: begin
                    if (graphics_done) begin
                        if (command_index + 1'b1 >= command_count)
                            state <= FINISH;
                        else begin
                            command_index <= command_index + 1'b1;

                            // Next command's low word: 8 bytes later
                            cmd_bram_addr <=
                                (command_index[CMD_ADDR_W-1:0] + 1'b1) << 3;

                            cmd_bram_en <= 1'b1;
                            state <= LOW_WAIT;
                        end
                    end
                end

                FINISH: begin
                    busy <= 1'b0;
                    done <= 1'b1;
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                    busy <= 1'b0;
                end

            endcase
        end
    end

endmodule
