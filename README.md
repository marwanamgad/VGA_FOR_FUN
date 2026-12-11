# Nexys 4 DDR VGA Projects

Projects that use Verilog to drive a VGA monitor from the **Digilent Nexys 4 DDR** FPGA board (Xilinx Artix-7). Each project is in its own folder and has its own README, source code, build scripts, and photos or videos of the result.

## Projects

| # | Project | What it does |
|---|---------|--------------|
| 01 | [VGA Color Bars](01_vga_color_bars/) | Fills the screen with 7 color bars at 640×480 @ 60 Hz. A switch turns on a red border for lining up the screen. |
| 02 | [VGA Bouncing Box](02_vga_bouncing_box/) | A box moves around the screen, bounces off the edges, and changes color on every bounce. Switches set the background and speed. |

## Hardware

- **Board:** Digilent Nexys 4 DDR (`xc7a100tcsg324-1`)
- **Display:** any monitor or TV with a VGA input
- **Cables:** VGA cable, and a micro-USB cable to the board's PROG/UART port

## Tools

- **Vivado 2025.2** (the free Standard edition works). Older versions should work too.
- Everything is built from the terminal with Tcl scripts, so you never need to open the Vivado GUI.

## How to build and run a project

```bash
# 1. Load Vivado into the terminal (change the path to match your install)
source /path/to/Vivado/2025.2/Vivado/settings64.sh

# 2. Go into a project folder
cd 01_vga_color_bars

# 3. Build the bitstream
vivado -mode batch -source build.tcl

# 4. Plug in the board, switch it on, and program it
vivado -mode batch -source program.tcl
```

The bitstream is written to `build/vga_top.bit` inside the project folder. The design is lost when the board is turned off, so run `program.tcl` again after turning it back on.

## Repository structure

```
nexys4ddr-vga-projects/
├── README.md                  <- this file
├── .gitignore                 <- keeps Vivado build files out of git
├── 01_vga_color_bars/
│   ├── README.md
│   ├── build.tcl              <- synthesis + implementation + bitstream
│   ├── program.tcl            <- loads the bitstream onto the board
│   ├── src/vga_top.v          <- Verilog design
│   ├── constraints/nexys4ddr_vga.xdc   <- pin assignments
│   └── media/                 <- photos / videos of the result
└── 02_vga_bouncing_box/
    └── (same layout)
```

## VGA basics (used by every project)

The screen is drawn one dot at a time, left to right and top to bottom, 60 times per second. Each frame is 800 × 525 dots, but only 640 × 480 of them are visible. The rest is a black pause, and the sync pulses that tell the screen "new line" (HS) and "new frame" (VS) are sent during it.

| | Visible | Front porch | Sync pulse | Back porch | Total |
|---|---|---|---|---|---|
| Horizontal (dots) | 640 | 16 | 96 | 48 | 800 |
| Vertical (lines) | 480 | 10 | 2 | 33 | 525 |

- Pixel clock: 25 MHz (the 100 MHz board clock divided by 4)
- Both sync pulses are active-low
- The board's VGA port has 12-bit color (4 bits each for red, green and blue), which gives 4,096 colors

## Troubleshooting

| Problem | Fix |
|---|---|
| `File '/media/.../New' does not exist` | There's a space in the path. The scripts already handle this, but make sure you're using the latest `build.tcl`. |
| `No hardware target` / `No xc7a100t found` | Install the cable drivers: `sudo ./install_drivers` in `Vivado/<version>/data/xicom/cable_drivers/lin64/install_script/install_drivers`, then unplug and replug the board. |
| Image is shifted or doesn't fill the screen | Use the monitor/TV's **PC Settings** (Horizontal/Vertical Position, Sampling Clock, Clock Phase). |
| Monitor says "No signal" | Select the VGA input on the monitor and check that the board's DONE LED is on. |

## Author

Marwan
# VGA_FOR_FUN
# VGA_FOR_FUN
# VGA_FOR_FUN
