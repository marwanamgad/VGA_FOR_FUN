# 01 – VGA Color Bars

A VGA test pattern written in Verilog for the **Nexys 4 DDR**. It fills a 640×480 @ 60 Hz screen with 7 full-height color bars: white, yellow, cyan, green, magenta, red and blue.

![Color bars on the TV](media/color_bars_on_tv.jpg)

*An early version of the pattern (with a gray ramp along the bottom) running on a Toshiba REGZA TV over VGA.*

## Controls

| Control | Function |
|---|---|
| **SW0** ON | Shows a red 2-pixel border around the image edge, for lining up the screen |
| **SW0** OFF | Color bars only |
| **CPU RESET** (red button) | Resets the counters |

## How it works

1. **Clock divider:** the 100 MHz board clock is divided by 4 to make a 25 MHz pixel tick.
2. **Counters:** `h` counts dots across a line (0–799), and `v` counts lines down the screen (0–524).
3. **Sync signals:** `VGA_HS` and `VGA_VS` go low at the right counter values to tell the screen "new line" and "new frame".
4. **Visible area:** colors are output only when `h < 640` and `v < 480`. Everywhere else the output is black.
5. **Choosing the bar:** `bar = h × 7 / 640` splits the screen into 7 equal bars, about 91 dots each, and a `case` statement gives each bar its {R, G, B} color.

| Bar | R G B | Color |
|---|---|---|
| 0 | 1 1 1 | White |
| 1 | 1 1 0 | Yellow |
| 2 | 0 1 1 | Cyan |
| 3 | 0 1 0 | Green |
| 4 | 1 0 1 | Magenta |
| 5 | 1 0 0 | Red |
| 6 | 0 0 1 | Blue |

## Build and run

```bash
cd 01_vga_color_bars
vivado -mode batch -source build.tcl     # build the bitstream
vivado -mode batch -source program.tcl   # program the board
```

## Lining up the screen

Turn **SW0 ON** to show the red border. Then use the screen's **PC Settings** menu:

![TV PC settings menu](media/tv_pc_settings.jpg)

- **Horizontal / Vertical Position:** move the image until the border touches all 4 edges
- **Sampling Clock:** adjust the width if the right edge is cut off
- **Clock Phase:** adjust until the border looks sharp

## Files

| File | Purpose |
|---|---|
| `src/vga_top.v` | Verilog design |
| `constraints/nexys4ddr_vga.xdc` | Pin assignments: clock, reset, SW0, VGA port |
| `build.tcl` | Builds the bitstream from the terminal |
| `program.tcl` | Programs the board over USB |
| `media/` | Photos of the result |
