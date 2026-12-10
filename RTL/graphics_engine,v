
`timescale 1ns / 1ps

module graphics_engine #(
    parameter FB_W = 320,
    parameter FB_H = 240
)(
    input wire clk,
    input wire reset,
    input wire start,

    input wire [8:0] rect_x,
    input wire [7:0] rect_y,
    input wire [8:0] rect_w,
    input wire [7:0] rect_h,
    input wire [15:0] rect_color,

    output wire        fb_ena,
    output wire [16:0] fb_addra,
    output wire [15:0] fb_dina,
    output wire [1:0]  fb_wea,

    output reg busy,
    output reg done
);

    // Extended coordinates prevent endpoint overflow
    reg [9:0] x_start;
    reg [9:0] x_end;

    reg [8:0] y_start;
    reg [8:0] y_end;

    reg [9:0] current_x;
    reg [8:0] current_y;

    reg [15:0] draw_color;

    // Explicitly calculate framebuffer address
    wire [31:0] write_addr;

    assign write_addr =
        (current_y * FB_W) + current_x;

    // Framebuffer write enable
    assign fb_ena =
        busy &&
        (current_x < FB_W) &&
        (current_y < FB_H);

    assign fb_wea = {2{fb_ena}};

    assign fb_addra = write_addr[16:0];
    assign fb_dina  = draw_color;

    always @(posedge clk) begin

        if (reset) begin
            busy       <= 1'b0;
            done       <= 1'b0;

            x_start    <= 0;
            x_end      <= 0;

            y_start    <= 0;
            y_end      <= 0;

            current_x  <= 0;
            current_y  <= 0;

            draw_color <= 0;
        end

        else begin

            done <= 1'b0;

            // Accept a new rectangle
            if (start && !busy) begin

                x_start <= {1'b0, rect_x};
                x_end   <= {1'b0, rect_x} +
                           {1'b0, rect_w};

                y_start <= {1'b0, rect_y};
                y_end   <= {1'b0, rect_y} +
                           {1'b0, rect_h};

                current_x <= {1'b0, rect_x};
                current_y <= {1'b0, rect_y};

                draw_color <= rect_color;

                if (rect_w != 0 && rect_h != 0)
                    busy <= 1'b1;
                else begin
                    busy <= 1'b0;
                    done <= 1'b1;
                end
            end

            // Draw rectangle pixel by pixel
            else if (busy) begin

                // End of current row
                if ((current_x + 10'd1) >= x_end) begin

                    current_x <= x_start;

                    // End of rectangle
                    if ((current_y + 9'd1) >= y_end) begin

                        busy <= 1'b0;
                        done <= 1'b1;

                    end

                    else begin
                        current_y <= current_y + 9'd1;
                    end
                end

                // Continue current row
                else begin
                    current_x <= current_x + 10'd1;
                end
            end
        end
    end

endmodule
