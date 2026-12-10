
`timescale 1ns / 1ps

module tb_gpu;

    // ------------------------------------------------
    // PARAMETERS
    // ------------------------------------------------
    localparam FB_W = 320;
    localparam FB_H = 240;
    localparam CMD_ADDR_W = 13;

    localparam TOTAL_PIXELS = FB_W * FB_H;

    // ------------------------------------------------
    // CLOCK AND CONTROL
    // ------------------------------------------------
    reg clk = 0;
    reg reset = 1;
    reg start = 0;

    reg [CMD_ADDR_W:0] command_count = 1;

    always #5 clk = ~clk;

    // ------------------------------------------------
    // COMMAND BRAM INTERFACE
    // ------------------------------------------------
    wire cmd_bram_en;
    wire [CMD_ADDR_W-1:0] cmd_bram_addr;

    reg [31:0] cmd_bram_dout = 0;

    reg [31:0] cmd_mem [0:2047];

    // ------------------------------------------------
    // FRAMEBUFFER INTERFACE
    // ------------------------------------------------
    wire fb_ena;
    wire [16:0] fb_addra;
    wire [15:0] fb_dina;
    wire [1:0] fb_wea;

    reg [15:0] fb_mem [0:TOTAL_PIXELS-1];

    integer write_count = 0;
    integer invalid_write_count = 0;

    // ------------------------------------------------
    // GPU STATUS
    // ------------------------------------------------
    wire busy;
    wire done;

    wire [3:0] debug_state;
    wire debug_start;

    wire [CMD_ADDR_W:0] debug_command_count;

    wire graphics_busy_debug;
    wire graphics_done_debug;

    wire [8:0] debug_rect_x;
    wire [7:0] debug_rect_y;
    wire [8:0] debug_rect_w;
    wire [7:0] debug_rect_h;
    wire [15:0] debug_rect_color;

    wire debug_fb_ena;
    wire [1:0] debug_fb_wea;
    wire [16:0] debug_fb_addra;
    wire [15:0] debug_fb_dina;

    wire debug_cmd_bram_en;
    wire [CMD_ADDR_W-1:0] debug_cmd_bram_addr;
    wire [31:0] debug_cmd_bram_dout;

    integer i;
    integer x;
    integer y;
    integer timeout;
    integer mismatch_count;

    // ------------------------------------------------
    // DUT
    // ------------------------------------------------
    gpu_top #(
        .FB_W(FB_W),
        .FB_H(FB_H),
        .CMD_ADDR_W(CMD_ADDR_W)
    ) DUT (

        .clk(clk),
        .reset(reset),
        .start(start),

        .cmd_bram_en(cmd_bram_en),
        .cmd_bram_addr(cmd_bram_addr),
        .cmd_bram_dout(cmd_bram_dout),

        .command_count(command_count),

        .fb_ena(fb_ena),
        .fb_addra(fb_addra),
        .fb_dina(fb_dina),
        .fb_wea(fb_wea),

        .busy(busy),
        .done(done),

        .debug_state(debug_state),
        .debug_start(debug_start),
        .debug_command_count(debug_command_count),

        .graphics_busy_debug(graphics_busy_debug),
        .graphics_done_debug(graphics_done_debug),

        .debug_rect_x(debug_rect_x),
        .debug_rect_y(debug_rect_y),
        .debug_rect_w(debug_rect_w),
        .debug_rect_h(debug_rect_h),
        .debug_rect_color(debug_rect_color),

        .debug_fb_ena(debug_fb_ena),
        .debug_fb_wea(debug_fb_wea),
        .debug_fb_addra(debug_fb_addra),
        .debug_fb_dina(debug_fb_dina),

        .debug_cmd_bram_en(debug_cmd_bram_en),
        .debug_cmd_bram_addr(debug_cmd_bram_addr),
        .debug_cmd_bram_dout(debug_cmd_bram_dout)
    );

    // ------------------------------------------------
    // SYNCHRONOUS COMMAND BRAM MODEL
    // One-cycle read latency
    // ------------------------------------------------
    always @(posedge clk) begin
        if (cmd_bram_en) begin
            cmd_bram_dout <= cmd_mem[cmd_bram_addr[10:0]];
        end
    end

    // ------------------------------------------------
    // FRAMEBUFFER BRAM MODEL
    // 16-bit data, two 8-bit write lanes
    // ------------------------------------------------
    always @(posedge clk) begin

        if (fb_ena && (|fb_wea)) begin

            if (fb_addra < TOTAL_PIXELS) begin

                if (fb_wea[0])
                    fb_mem[fb_addra][7:0] <= fb_dina[7:0];

                if (fb_wea[1])
                    fb_mem[fb_addra][15:8] <= fb_dina[15:8];

                write_count <= write_count + 1;

            end
            else begin
                invalid_write_count <= invalid_write_count + 1;
            end

        end
    end

    // ------------------------------------------------
    // MAIN TEST
    // ------------------------------------------------
    initial begin

        $display("");
        $display("======================================");
        $display("GPU RECTANGLE DRAWING TEST");
        $display("======================================");

        // Initialize command BRAM
        for (i = 0; i < 2048; i = i + 1)
            cmd_mem[i] = 32'h00000000;

        // Initialize framebuffer
        for (i = 0; i < TOTAL_PIXELS; i = i + 1)
            fb_mem[i] = 16'h0000;

        // Load rectangle command
        cmd_mem[0] = 32'h3C28140A;
        cmd_mem[1] = 32'h0003E000;

        $display("Command word 0 = %08h", cmd_mem[0]);
        $display("Command word 1 = %08h", cmd_mem[1]);

        // Reset GPU
        repeat (5) @(posedge clk);

        @(negedge clk);
        reset = 0;

        repeat (2) @(posedge clk);

        // Start GPU
        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        $display("GPU STARTED");

        // Wait for completion
        timeout = 0;

        while ((done !== 1'b1) && (timeout < 1000)) begin
            @(posedge clk);
            timeout = timeout + 1;
        end

        @(negedge clk);

        // ------------------------------------------------
        // DISPLAY RESULTS
        // ------------------------------------------------
        $display("");
        $display("======================================");
        $display("GPU EXECUTION RESULTS");
        $display("======================================");

        $display("Controller state = %0d", debug_state);
        $display("Command count    = %0d", debug_command_count);

        $display("Rectangle X      = %0d", debug_rect_x);
        $display("Rectangle Y      = %0d", debug_rect_y);
        $display("Rectangle Width  = %0d", debug_rect_w);
        $display("Rectangle Height = %0d", debug_rect_h);
        $display("Rectangle Color  = %04h", debug_rect_color);

        $display("Busy             = %b", busy);
        $display("Done             = %b", done);

        $display("Graphics Busy    = %b", graphics_busy_debug);
        $display("Graphics Done    = %b", graphics_done_debug);

        $display("Framebuffer writes = %0d", write_count);
        $display("Invalid writes     = %0d", invalid_write_count);

        // ------------------------------------------------
        // VERIFY RECTANGLE PIXELS
        // ------------------------------------------------
        mismatch_count = 0;

        for (y = 10; y < 25; y = y + 1) begin
            for (x = 10; x < 30; x = x + 1) begin

                if (fb_mem[y * FB_W + x] !== 16'hF800) begin

                    mismatch_count = mismatch_count + 1;

                    if (mismatch_count <= 10)
                        $display(
                            "PIXEL ERROR: x=%0d y=%0d data=%04h",
                            x, y, fb_mem[y * FB_W + x]
                        );

                end
            end
        end

        $display("");
        $display("Framebuffer pixel (10,10) = %04h",
                 fb_mem[10 * FB_W + 10]);

        $display("Framebuffer pixel (29,24) = %04h",
                 fb_mem[24 * FB_W + 29]);

        $display("Pixel mismatches = %0d", mismatch_count);

        // ------------------------------------------------
        // FINAL RESULT
        // ------------------------------------------------
        $display("");

        if (timeout >= 1000) begin
            $display("TEST FAILED: GPU TIMEOUT");
        end
        else if (
            debug_rect_x == 10 &&
            debug_rect_y == 10 &&
            debug_rect_w == 20 &&
            debug_rect_h == 15 &&
            debug_rect_color == 16'hF800 &&
            write_count == 300 &&
            invalid_write_count == 0 &&
            mismatch_count == 0
        ) begin
            $display("TEST PASSED: ALL 300 PIXELS DRAWN CORRECTLY");
        end
        else begin
            $display("TEST FAILED: GPU OUTPUT DOES NOT MATCH EXPECTED RESULT");
        end

        $display("======================================");

        #20;
        $finish;
    end

endmodule
