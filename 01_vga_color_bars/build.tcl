# build.tcl - Build vga_top for Nexys 4 DDR from the command line (Vivado non-project mode)
# Usage:   vivado -mode batch -source build.tcl
# Output:  build/vga_top.bit  (plus reports in build/)

# Paths are relative to the folder this script lives in
set dir    [file dirname [file normalize [info script]]]
set outdir [file join $dir build]
set top    vga_top
set part   xc7a100tcsg324-1

file mkdir $outdir

# 1. Read sources and constraints
# [list ...] keeps paths with spaces (e.g. "New Volume") as one file name
read_verilog [list [file join $dir vga_top.v]]
read_xdc     [list [file join $dir nexys4ddr_vga.xdc]]

# 2. Synthesis
synth_design -top $top -part $part
write_checkpoint -force [file join $outdir post_synth.dcp]
report_utilization -file [file join $outdir utilization_synth.rpt]

# 3. Implementation
opt_design
place_design
route_design
write_checkpoint -force [file join $outdir post_route.dcp]
report_timing_summary -file [file join $outdir timing.rpt]
report_utilization    -file [file join $outdir utilization_impl.rpt]

# 4. Bitstream
write_bitstream -force [file join $outdir $top.bit]

puts "======================================================"
puts " DONE: [file join $outdir $top.bit]"
puts " Next: vivado -mode batch -source program.tcl"
puts "======================================================"
