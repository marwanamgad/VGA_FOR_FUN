// Bouncing box on VGA for Digilent Nexys 4 DDR
// 640x480 @ 60 Hz, 12-bit color (4 bits per channel)
//
// A 48x48 box moves around the screen and bounces off the edges.
// Every time it hits an edge it changes color.
//
// SW0 = ON  -> color bars in the background
// SW0 = OFF -> plain dark background
// SW1 = ON  -> fast speed
// SW1 = OFF -> normal speed
// CPU RESET (red button) -> box goes back to its start position

module vga_top (
    input  wire       CLK100MHZ,   // 100 MHz board clock
    input  wire       CPU_RESETN,  // red reset button, active low
    input  wire       SW0,         // background: color bars / dark
    input  wire       SW1,         // speed: fast / normal
    output reg  [3:0] VGA_R,
    output reg  [3:0] VGA_G,
    output reg  [3:0] VGA_B,
    output reg        VGA_HS,
    output reg        VGA_VS
);

    // ---------------- 640x480 @ 60 Hz timing ----------------
    localparam H_VISIBLE = 640, H_FP = 16, H_SYNC = 96, H_BP = 48;
    localparam H_TOTAL   = H_VISIBLE + H_FP + H_SYNC + H_BP;   // 800
    localparam V_VISIBLE = 480, V_FP = 10, V_SYNC = 2,  V_BP = 33;
    localparam V_TOTAL   = V_VISIBLE + V_FP + V_SYNC + V_BP;   // 525

    // ---------------- Box settings ----------------
    localparam BOX     = 48;   // box size in pixels
    localparam OUTLINE = 3;    // black outline thickness

    wire rst = ~CPU_RESETN;

    // ---------------- 25 MHz pixel tick: 100 MHz / 4 ----------------
    reg [1:0] div = 2'd0;
    always @(posedge CLK100MHZ)
        div <= rst ? 2'd0 : div + 2'd1;
    wire pix_en = (div == 2'd3);

    // ---------------- Dot counters ----------------
    reg [9:0] h = 10'd0;   // which dot across (0..799)
    reg [9:0] v = 10'd0;   // which line down (0..524)
    always @(posedge CLK100MHZ) begin
        if (rst) begin
            h <= 10'd0;
            v <= 10'd0;
        end else if (pix_en) begin
            if (h == H_TOTAL - 1) begin
                h <= 10'd0;
                v <= (v == V_TOTAL - 1) ? 10'd0 : v + 10'd1;
            end else begin
                h <= h + 10'd1;
            end
        end
    end

    wire visible = (h < H_VISIBLE) && (v < V_VISIBLE);

    // One pulse per picture, right after the last visible line.
    // We move the box here, while the screen is in its black pause,
    // so the box never moves in the middle of being drawn.
    wire frame_tick = pix_en && (h == 0) && (v == V_VISIBLE);

    // ---------------- Box position and movement ----------------
    reg [9:0] box_x = 10'd100;   // left edge of the box
    reg [9:0] box_y = 10'd80;    // top edge of the box
    reg       go_right = 1'b1;   // 1 = moving right, 0 = moving left
    reg       go_down  = 1'b1;   // 1 = moving down,  0 = moving up
    reg [2:0] color    = 3'd0;   // which color the box is (0..5)

    wire [9:0] step = SW1 ? 10'd5 : 10'd2;   // pixels moved per picture

    // Checks for "will the next step go past an edge?"
    wire hit_right  =  go_right && (box_x + BOX + step >= H_VISIBLE);
    wire hit_left   = !go_right && (box_x <= step);
    wire hit_bottom =  go_down  && (box_y + BOX + step >= V_VISIBLE);
    wire hit_top    = !go_down  && (box_y <= step);
    wire bounced    = hit_right || hit_left || hit_bottom || hit_top;

    always @(posedge CLK100MHZ) begin
        if (rst) begin
            box_x    <= 10'd100;
            box_y    <= 10'd80;
            go_right <= 1'b1;
            go_down  <= 1'b1;
            color    <= 3'd0;
        end else if (frame_tick) begin
            // ---- left / right ----
            if (hit_right) begin
                box_x    <= H_VISIBLE - BOX;   // stick to the right wall
                go_right <= 1'b0;              // turn around
            end else if (hit_left) begin
                box_x    <= 10'd0;             // stick to the left wall
                go_right <= 1'b1;
            end else if (go_right) begin
                box_x <= box_x + step;
            end else begin
                box_x <= box_x - step;
            end

            // ---- up / down ----
            if (hit_bottom) begin
                box_y   <= V_VISIBLE - BOX;
                go_down <= 1'b0;
            end else if (hit_top) begin
                box_y   <= 10'd0;
                go_down <= 1'b1;
            end else if (go_down) begin
                box_y <= box_y + step;
            end else begin
                box_y <= box_y - step;
            end

            // ---- new color on every bounce ----
            if (bounced)
                color <= (color == 3'd5) ? 3'd0 : color + 3'd1;
        end
    end

    // ---------------- Is this dot part of the box? ----------------
    wire in_box = (h >= box_x) && (h < box_x + BOX) &&
                  (v >= box_y) && (v < box_y + BOX);

    wire in_outline = in_box && ((h <  box_x + OUTLINE) || (h >= box_x + BOX - OUTLINE) ||
                                 (v <  box_y + OUTLINE) || (v >= box_y + BOX - OUTLINE));

    // Box color: {R,G,B} on/off
    reg [2:0] box_rgb;
    always @(*) begin
        case (color)
            3'd0: box_rgb = 3'b100; // red
            3'd1: box_rgb = 3'b010; // green
            3'd2: box_rgb = 3'b001; // blue
            3'd3: box_rgb = 3'b110; // yellow
            3'd4: box_rgb = 3'b011; // cyan
            default: box_rgb = 3'b101; // magenta
        endcase
    end

    // ---------------- Background: 7 color bars ----------------
    wire [12:0] h_x7 = h * 13'd7;
    wire [2:0]  bar  = h_x7 / 13'd640;   // 0..6

    reg [2:0] bar_rgb;
    always @(*) begin
        case (bar)
            3'd0: bar_rgb = 3'b111; // white
            3'd1: bar_rgb = 3'b110; // yellow
            3'd2: bar_rgb = 3'b011; // cyan
            3'd3: bar_rgb = 3'b010; // green
            3'd4: bar_rgb = 3'b101; // magenta
            3'd5: bar_rgb = 3'b100; // red
            default: bar_rgb = 3'b001; // blue
        endcase
    end

    // ---------------- Outputs ----------------
    initial begin
        VGA_HS = 1'b1; VGA_VS = 1'b1;
        VGA_R = 4'd0;  VGA_G = 4'd0; VGA_B = 4'd0;
    end

    always @(posedge CLK100MHZ) begin
        if (pix_en) begin
            // Sync pulses (active-low for 640x480)
            VGA_HS <= ~((h >= H_VISIBLE + H_FP) && (h < H_VISIBLE + H_FP + H_SYNC));
            VGA_VS <= ~((v >= V_VISIBLE + V_FP) && (v < V_VISIBLE + V_FP + V_SYNC));

            if (!visible) begin
                // black during the hidden pause
                VGA_R <= 4'h0; VGA_G <= 4'h0; VGA_B <= 4'h0;
            end else if (in_outline) begin
                // black outline so the box shows on any background
                VGA_R <= 4'h0; VGA_G <= 4'h0; VGA_B <= 4'h0;
            end else if (in_box) begin
                VGA_R <= {4{box_rgb[2]}};
                VGA_G <= {4{box_rgb[1]}};
                VGA_B <= {4{box_rgb[0]}};
            end else if (SW0) begin
                VGA_R <= {4{bar_rgb[2]}};
                VGA_G <= {4{bar_rgb[1]}};
                VGA_B <= {4{bar_rgb[0]}};
            end else begin
                // dark blue-gray background
                VGA_R <= 4'h1; VGA_G <= 4'h1; VGA_B <= 4'h3;
            end
        end
    end

endmodule
