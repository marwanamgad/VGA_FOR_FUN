# program.tcl - Load build/vga_top.bit onto the Nexys 4 DDR over USB (JTAG)
# Usage:  vivado -mode batch -source program.tcl
# The board must be plugged in (PROG/UART port) and switched on.

set dir [file dirname [file normalize [info script]]]
set bit [file join $dir build vga_top.bit]

if {![file exists $bit]} {
    puts "ERROR: $bit not found. Run build.tcl first."
    exit 1
}

# open_hw_manager is the newer command; older Vivado versions use open_hw
if {[catch {open_hw_manager}]} { open_hw }

connect_hw_server
open_hw_target

set dev [lindex [get_hw_devices xc7a100t*] 0]
if {$dev eq ""} {
    puts "ERROR: No xc7a100t found. Check the USB cable and power switch."
    exit 1
}

current_hw_device $dev
refresh_hw_device -update_hw_probes false $dev
set_property PROGRAM.FILE $bit $dev
program_hw_devices $dev

puts "======================================================"
puts " Board programmed with $bit"
puts "======================================================"

close_hw_target
disconnect_hw_server
