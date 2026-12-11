// VGA color bars for Digilent Nexys 4 DDR
// 640x480 @ 60 Hz, 12-bit color (4 bits per channel)
// 7 full-height color bars that fill the whole image:
//   white, yellow, cyan, green, magenta, red, blue
// SW0 = ON  -> red border around the image edge (use it to line up the TV)
// SW0 = OFF -> bars only
// Press CPU RESET (red button) to reset.

module vga_top (
    input  wire       CLK100MHZ,   // 100 MHz board clock
    input  wire       CPU_RESETN,  // red reset button, active low
    input  wire       SW0,         // switch 0: border on/off
    output reg  [3:0] VGA_R,
    output reg  [3:0] VGA_G,
    output reg  [3:0] VGA_B,
    output reg        VGA_HS,
    output reg        VGA_VS
);

    // ---- 640x480 @ 60 Hz timing ----
    localparam H_VISIBLE = 640, H_FP = 16, H_SYNC = 96, H_BP = 48;
    localparam H_TOTAL   = H_VISIBLE + H_FP + H_SYNC + H_BP;   // 800
    localparam V_VISIBLE = 480, V_FP = 10, V_SYNC = 2,  V_BP = 33;
    localparam V_TOTAL   = V_VISIBLE + V_FP + V_SYNC + V_BP;   // 525

    wire rst = ~CPU_RESETN;

    // ---- 25 MHz pixel tick: 100 MHz / 4 ----
    reg [1:0] div = 2'd0;
    always @(posedge CLK100MHZ)
        div <= rst ? 2'd0 : div + 2'd1;
    wire pix_en = (div == 2'd3);

    // ---- Horizontal and vertical counters ----
    reg [9:0] h = 10'd0;
    reg [9:0] v = 10'd0;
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

    // ---- 7 equal bars across 640 pixels: bar = h * 7 / 640 (0..6) ----
    wire [12:0] h_x7 = h * 13'd7;
    wire [2:0]  bar  = h_x7[12:0] / 13'd640;

    reg [2:0] rgb;  // {R,G,B} on/off for the bar
    always @(*) begin
        case (bar)
            3'd0: rgb = 3'b111; // white
            3'd1: rgb = 3'b110; // yellow
            3'd2: rgb = 3'b011; // cyan
            3'd3: rgb = 3'b010; // green
            3'd4: rgb = 3'b101; // magenta
            3'd5: rgb = 3'b100; // red
            default: rgb = 3'b001; // blue
        endcase
    end

    wire border = (h < 2) || (h > H_VISIBLE - 3) || (v < 2) || (v > V_VISIBLE - 3);

    // ---- Registered outputs (sync and color stay aligned) ----
    initial begin
        VGA_HS = 1'b1; VGA_VS = 1'b1;
        VGA_R = 4'd0;  VGA_G = 4'd0; VGA_B = 4'd0;
    end

    always @(posedge CLK100MHZ) begin
        if (pix_en) begin
            // Sync pulses are active-low for 640x480
            VGA_HS <= ~((h >= H_VISIBLE + H_FP) && (h < H_VISIBLE + H_FP + H_SYNC));
            VGA_VS <= ~((v >= V_VISIBLE + V_FP) && (v < V_VISIBLE + V_FP + V_SYNC));

            if (!visible) begin
                VGA_R <= 4'd0; VGA_G <= 4'd0; VGA_B <= 4'd0;   // must be black outside visible area
            end else if (SW0 && border) begin
                VGA_R <= 4'hF; VGA_G <= 4'h0; VGA_B <= 4'h0;   // red alignment border
            end else begin
                VGA_R <= {4{rgb[2]}};
                VGA_G <= {4{rgb[1]}};
                VGA_B <= {4{rgb[0]}};
            end
        end
    end

endmodule
