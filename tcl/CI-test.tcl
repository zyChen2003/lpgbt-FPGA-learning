source TCL/testbench.tcl

simulate "start"

#Disable NUMERIC_STD.TO_UNSIGNED warnings (known warning from the data pattern generator)
set StdArithNoWarnings 1
set StdNumNoWarnings 1
set NumericStdNoWarnings 1

uplink_configure 0 1
downlink_reset
uplink_reset

if {[lpgbt_waitForLock] != 0} {
  puts "Error: lpGBT is not locked"
  #quit -code -1
} else {
  puts "Ok"
}

if {[uplink_waitForUnLock] != 0} {
  puts "Error: uplink is not locked"
  #quit -code -1
} else {
  puts "Ok"
}