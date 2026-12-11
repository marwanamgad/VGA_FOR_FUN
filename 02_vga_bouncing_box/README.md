# 02 – VGA Bouncing Box

A 48×48 box that moves around a 640×480 @ 60 Hz VGA screen, bounces off the edges, and changes color every time it hits one. Written in Verilog for the **Nexys 4 DDR**.

<!-- Add your photo or video to the media/ folder, then remove the comment marks below.
     GitHub plays .mp4 files when you drag them into the README editor on github.com. -->
<!-- ![Bouncing box](media/bouncing_box.jpg) -->
<!-- [Watch the video](media/bouncing_box.mp4) -->

## Controls

| Control | Function |
|---|---|
| **SW0** ON / OFF | Color bars background / plain dark background |
| **SW1** ON / OFF | Fast speed (5 px per frame) / normal speed (2 px per frame) |
| **CPU RESET** (red button) | Sends the box back to its start position |

Color order on each bounce: red → green → blue → yellow → cyan → magenta → (repeat)

## How it works

1. **VGA timing:** the same as project 01. A 25 MHz pixel tick drives the `h` (0–799) and `v` (0–524) counters, which generate HS and VS.
2. **Box position:** `box_x` and `box_y` store the box's top-left corner.
3. **Moving once per frame:** `frame_tick` pulses once per frame, right after the last visible line. The box moves only then, during the black pause, so it never moves halfway through being drawn and doesn't tear.
4. **Direction:** `go_right` and `go_down` remember which way the box is moving. Each frame, the code adds `step` to the position or subtracts it.
5. **Bouncing:** before each move, the code checks whether the next step would go past an edge (`hit_right`, `hit_left`, `hit_bottom`, `hit_top`). If it would, the box is placed against the wall, its direction flips, and `color` advances to the next color.
6. **Drawing:** for each dot, `in_box` checks whether it lies inside the box. Dots inside get the box color, with a 3-pixel black outline so the box stays visible on any background. All other dots get the background.

## Things to try

| Change | Where |
|---|---|
| Bigger or smaller box | `localparam BOX = 48;` |
| Different speeds | `wire [9:0] step = SW1 ? 10'd5 : 10'd2;` |
| Thicker outline | `localparam OUTLINE = 3;` |
| Start position | `box_x` / `box_y` reset values |

## Build and run

```bash
cd 02_vga_bouncing_box
vivado -mode batch -source build.tcl     # build the bitstream
vivado -mode batch -source program.tcl   # program the board
```

## Files

| File | Purpose |
|---|---|
| `src/vga_top.v` | Verilog design |
| `constraints/nexys4ddr_vga.xdc` | Pin assignments: clock, reset, SW0, SW1, VGA port |
| `build.tcl` | Builds the bitstream from the terminal |
| `program.tcl` | Programs the board over USB |
| `media/` | Photos / videos of the result |
