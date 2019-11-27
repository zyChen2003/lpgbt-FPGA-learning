# Tools
proc bin2hex bin {
    ## No sanity checking is done
    array set t {
	0000 0 0001 1 0010 2 0011 3 0100 4
	0101 5 0110 6 0111 7 1000 8 1001 9
	1010 a 1011 b 1100 c 1101 d 1110 e 1111 f
    }
    set diff [expr {4-[string length $bin]%4}]
    if {$diff != 4} {
        set bin [format %0${diff}d$bin 0]
    }
    regsub -all .... $bin {$t(&)} hex
    return [subst $hex]
}

#Tester script
source TCL/testbench.tcl

puts "Start simulation ..."
simulate "start"

#Disable NUMERIC_STD.TO_UNSIGNED warnings (known warning from the data pattern generator)
set StdArithNoWarnings 1
set StdNumNoWarnings 1
set NumericStdNoWarnings 1

#Downlink path
#=========================================
#
#  FEC capability: Can correct one symbol (3 bits/symbol)
#  Interleaving (C0/C1/C2/C3/C0/C1...)
#  Error mask: 
#     No error: (0xFFF << (5*i))
#     Error: (0x1FFF)
#  Number of symbols: 20 (12 data + 8 FEC)

puts ""
puts "Simulate downlink ..."

downlink_reset

puts -nonewline [format "\tWait for lock (downlink) ... "]
if {[downlink_waitForLock] != 0} {
  puts "Error"
  puts "Error: Downlink is not locked"
  #quit -code -3
} else {
  puts "Ok"
}

puts -nonewline "\tCheck without error ... "  
downlink_run 1us
  
if { [downlink_getErrorStatus] != 0 } {
  puts "Error"
  puts "Error: Error detected (Downlink)"
  #quit -code -3
} else {
  puts "Ok"
}

for { set i 0} {$i < 20} {incr i} {

  set busImg [format "%064d" 0]
  
  set maskPattern "111111111111"
  set maskStartPos [expr 52 - 3*$i]
  set maskEndPos [expr 63 - 3*$i]
  
  set error_mask_b [string replace $busImg $maskStartPos $maskEndPos $maskPattern]
  set error_mask_h [bin2hex $error_mask_b]
  
  puts -nonewline [format "\tCheck symbol %d (mask: 0x%s) ... " $i $error_mask_h]
  
  downlink_run 1us $error_mask_h
  
  if { [downlink_getErrorStatus] != 0 } {
    puts "Error"
    puts "Error: Error detected (Uplink - FEC5 / 5G12)"
    #quit -code -3
  } else {
    puts "Ok"
  }
  
}

set error_mask_h [format "0x%016x" 0x1FFF]
puts -nonewline [format "\tCheck with error (mask: %s) ... " $error_mask_h]
  
downlink_run 1us $error_mask_h
  
if { [downlink_getErrorStatus] != 1 } {
  puts "Error"
  puts "Error: Error not detected when mask is bigger than the FEC capability (Downlink)"
  #quit -code -3
} else {
  puts "Ok"
}

downlink_run 1us
downlink_setHeaderError
downlink_clrHeaderError

puts -nonewline [format "\tCheck recover from header error (unlock) ... "]
if {[downlink_waitForLock] != 0} {
  puts "Error"
  puts "Error: Downlink is not locked"
  #quit -code -3
} else {
  puts "Ok"
}

puts -nonewline "\tCheck without error ... "  
downlink_run 1us
  
if { [downlink_getErrorStatus] != 0 } {
  puts "Error"
  puts "Error: Error detected (Downlink)"
  #quit -code -3
} else {
  puts "Ok"
}

#Fec = 0 / Datarate = 0 (FEC5 / 5.12 Gbps)
#=========================================
#
#  FEC capability: Can correct one symbol (5 bits/symbol)
#  No interleaving
#  Error mask: 
#     No error: (0x01F << (5*i))
#     Error: (0x3F)
#  Number of symbols: 26 (24 data + 2 FEC)

puts ""
puts "Simulate FEC5 / 5G12 mode ..."
uplink_configure 0 0

uplink_reset
puts -nonewline [format "\tWait for lock (uplink) ... "]
if {[uplink_waitForLock] != 0} {
  puts "Error"
  puts "Error: Uplink is not locked"
  #quit -code -3
} else {
  puts "Ok"
}

puts -nonewline "\tCheck without error ... "  
uplink_run 1us
  
if { [uplink_getErrorStatus] != 0 } {
  puts "Error"
  puts "Error: Error detected (Uplink - FEC5 / 5G12)"
  #quit -code -3
} else {
  puts "Ok"
}

for { set i 0} {$i < 26} {incr i} {

  set busImg [format "%0256d" 0]
  
  set maskPattern "11111"
  set maskStartPos [expr 251 - 5*$i]
  set maskEndPos [expr 255 - 5*$i]
  
  set error_mask_b [string replace $busImg $maskStartPos $maskEndPos $maskPattern]
  set error_mask_h [bin2hex $error_mask_b]
  
  puts -nonewline [format "\tCheck symbol %d (mask: 0x%s) ... " $i $error_mask_h]
  
  uplink_run 1us $error_mask_h
  
  if { [uplink_getErrorStatus] != 0 } {
    puts "Error"
    puts "Error: Error detected (Uplink - FEC5 / 5G12)"
    #quit -code -3
  } else {
    puts "Ok"
  }
  
}

set error_mask_h [format "0x%064x" 0x3F]
puts -nonewline [format "\tCheck with error (mask: %s) ... " $error_mask_h]
  
uplink_run 1us $error_mask_h
  
if { [uplink_getErrorStatus] != 1 } {
  puts "Error"
  puts "Error: Error not detected when mask is bigger than the FEC capability (Uplink - FEC5 / 5G12)"
  #quit -code -3
} else {
  puts "Ok"
}

uplink_run 1us

uplink_setHeaderError
puts -nonewline [format "\tCheck unlock from header error ... "]
if {[uplink_waitForUnLock] != 0} {
  puts "Error"
  puts "Error: Uplink is still locked"
  #quit -code -3
} else {
  puts "Ok"
}

uplink_clrHeaderError
puts -nonewline [format "\tCheck recover after header error ... "]
if {[uplink_waitForLock] != 0} {
  puts "Error"
  puts "Error: Uplink is not locked"
  #quit -code -3
} else {
  puts "Ok"
}

puts -nonewline "\tCheck without error ... "  
uplink_run 1us
  
if { [uplink_getErrorStatus] != 0 } {
  puts "Error"
  puts "Error: Error detected (Uplink)"
  #quit -code -3
} else {
  puts "Ok"
}

#Fec = 0 / Datarate = 1 (FEC5 / 10.24 Gbps)
#=========================================
#
#  FEC capability: Can correct 2 consecutive symbols (5 bits/symbol)
#  Interleaving (C0/C1/C0/C1/...)
#  Error mask: 
#     No error: (0x3FF << (5*i))
#     Error: (0x7FF)
#  Number of symbols: 51 (47 data + 4 FEC)

puts ""
puts "Simulate FEC5 / 10G24 mode ..."
uplink_configure 0 1

uplink_reset
puts -nonewline [format "\tWait for lock (uplink) ... "]
if {[uplink_waitForLock] != 0} {
  puts "Error"
  puts "Error: Uplink is not locked"
  #quit -code -3
} else {
  puts "Ok"
}

puts -nonewline "\tCheck without error ... "  
uplink_run 1us
  
if { [uplink_getErrorStatus] != 0 } {
  puts "Error"
  puts "Error: Error detected (Uplink - FEC5 / 10G24)"
  #quit -code -3
} else {
  puts "Ok"
}

for { set i 0} {$i < 51} {incr i} {

  set busImg [format "%0256d" 0]
  
  set maskPattern "1111111111"
  set maskStartPos [expr 246 - 5*$i]
  set maskEndPos [expr 255 - 5*$i]
  
  set error_mask_b [string replace $busImg $maskStartPos $maskEndPos $maskPattern]
  set error_mask_h [bin2hex $error_mask_b]
  
  puts -nonewline [format "\tCheck symbols %d to %d (mask: 0x%s) ... " $i [expr $i + 1] $error_mask_h]
  
  uplink_run 1us $error_mask_h
  
  if { [uplink_getErrorStatus] != 0 } {
    puts "Error"
    puts "Error: Error detected (Uplink - FEC5 / 10G24)"
    #quit -code -3
  } else {
    puts "Ok"
  }
  
}

set error_mask_h [format "0x%064x" 0x7FF]
puts -nonewline [format "\tCheck with error (mask: %s) ... " $error_mask_h]
  
uplink_run 1us $error_mask_h
  
if { [uplink_getErrorStatus] != 1 } {
  puts "Error"
  puts "Error: Error not detected when mask is bigger than the FEC capability (Uplink - FEC5 / 10G24)"
  #quit -code -3
} else {
  puts "Ok"
}

uplink_run 1us

uplink_setHeaderError
puts -nonewline [format "\tCheck unlock from header error ... "]
if {[uplink_waitForUnLock] != 0} {
  puts "Error"
  puts "Error: Uplink is still locked"
  #quit -code -3
} else {
  puts "Ok"
}

uplink_clrHeaderError
puts -nonewline [format "\tCheck recover after header error ... "]
if {[uplink_waitForLock] != 0} {
  puts "Error"
  puts "Error: Uplink is not locked"
  #quit -code -3
} else {
  puts "Ok"
}

puts -nonewline "\tCheck without error ... "  
uplink_run 1us
  
if { [uplink_getErrorStatus] != 0 } {
  puts "Error"
  puts "Error: Error detected (Uplink)"
  #quit -code -3
} else {
  puts "Ok"
}

#Fec = 1 / Datarate = 0 (FEC12 / 5.12 Gbps)
#=========================================
#
#  FEC capability: Can correct 3 consecutive symbols (4 bits/symbol)
#  Interleaving (C0/C1/C2/C0/C1/C2/C0...)
#  Error mask: 
#     No error: (0xFFF << (4*i))
#     Error: (0x1FFF)
#  Number of symbols: 32 (26 data + 6 FEC)

puts ""
puts "Simulate FEC12 / 5G12 mode ..."
uplink_configure 1 0

uplink_reset
puts -nonewline [format "\tWait for lock (uplink) ... "]
if {[uplink_waitForLock] != 0} {
  puts "Error"
  puts "Error: Uplink is not locked"
  #quit -code -3
} else {
  puts "Ok"
}

puts -nonewline "\tCheck without error ... "  
uplink_run 1us
  
if { [uplink_getErrorStatus] != 0 } {
  puts "Error"
  puts "Error: Error detected (Uplink - FEC12 / 5G12)"
  #quit -code -3
} else {
  puts "Ok"
}

for { set i 0} {$i < 32} {incr i} {

  set busImg [format "%0256d" 0]
  
  set maskPattern "111111111111"
  set maskStartPos [expr 244 - 4*$i]
  set maskEndPos [expr 255 - 4*$i]
  
  set error_mask_b [string replace $busImg $maskStartPos $maskEndPos $maskPattern]
  set error_mask_h [bin2hex $error_mask_b]
  
  puts -nonewline [format "\tCheck symbols %d to %d (mask: 0x%s) ... " $i [expr $i + 2] $error_mask_h]
  
  uplink_run 1us $error_mask_h
  
  if { [uplink_getErrorStatus] != 0 } {
    puts "Error"
    puts "Error: Error detected (Uplink - FEC12 / 5G12)"
    #quit -code -3
  } else {
    puts "Ok"
  }
  
}

set error_mask_h [format "0x%064x" 0x1FFF]
puts -nonewline [format "\tCheck with error (mask: %s) ... " $error_mask_h]
  
uplink_run 1us $error_mask_h
  
if { [uplink_getErrorStatus] != 1 } {
  puts "Error"
  puts "Error: Error not detected when mask is bigger than the FEC capability (Uplink - FEC12 / 5G12)"
  #quit -code -3
} else {
  puts "Ok"
}

uplink_run 1us

uplink_setHeaderError
puts -nonewline [format "\tCheck unlock from header error ... "]
if {[uplink_waitForUnLock] != 0} {
  puts "Error"
  puts "Error: Uplink is still locked"
  #quit -code -3
} else {
  puts "Ok"
}

uplink_clrHeaderError
puts -nonewline [format "\tCheck recover after header error ... "]
if {[uplink_waitForLock] != 0} {
  puts "Error"
  puts "Error: Uplink is not locked"
  #quit -code -3
} else {
  puts "Ok"
}

puts -nonewline "\tCheck without error ... "  
uplink_run 1us
  
if { [uplink_getErrorStatus] != 0 } {
  puts "Error"
  puts "Error: Error detected (Uplink)"
  #quit -code -3
} else {
  puts "Ok"
}

#Fec = 1 / Datarate = 1 (FEC12 / 10.24 Gbps)
#=========================================
#
#  FEC capability: Can correct 6 consecutive symbols (4 bits/symbol)
#  Interleaving (C0/C1/C2/C3/C4/C5/C0/C1...)
#  Error mask: 
#     No error: (0xFFFFFF << (4*i))
#     Error: (0x1FFFFFF)
#  Number of symbols: 63 (51 data + 12 FEC)

puts ""
puts "Simulate FEC12 / 10G24 mode ..."

uplink_configure 1 1

uplink_reset
puts -nonewline [format "\tWait for lock (uplink) ... "]
if {[uplink_waitForLock] != 0} {
  puts "Error"
  puts "Error: Uplink is not locked"
  #quit -code -3
} else {
  puts "Ok"
}

puts -nonewline "\tCheck without error ... "  
uplink_run
  
if { [uplink_getErrorStatus] != 0 } {
  puts "Error"
  puts "Error: Error detected (Uplink - FEC12 / 10G24)"
  #quit -code -3
} else {
  puts "Ok"
}

for { set i 0} {$i < 63} {incr i} {

  set busImg [format "%0256d" 0]
  
  set maskPattern "111111111111111111111111"
  set maskStartPos [expr 231 - 4*$i]
  set maskEndPos [expr 255 - 4*$i]
  
  set error_mask_b [string replace $busImg $maskStartPos $maskEndPos $maskPattern]
  set error_mask_h [bin2hex $error_mask_b]
  
  puts -nonewline [format "\tCheck symbol %d to %d (mask: 0x%s) ... " $i [expr $i + 5] $error_mask_h]
  
  uplink_run 1us $error_mask_h
  
  if { [uplink_getErrorStatus] != 0 } {
    puts "Error"
    puts "Error: Error detected (Uplink - FEC12 / 10G24)"
    #quit -code -3
  } else {
    puts "Ok"
  }
  
}

set error_mask_h [format "0x%064x" 0x1FFFFFF]
puts -nonewline [format "\tCheck with error (mask: %s) ... " $error_mask_h]
  
uplink_run 1us $error_mask_h
  
if { [uplink_getErrorStatus] != 1 } {
  puts "Error"
  puts "Error: Error not detected when mask is bigger than the FEC capability (Uplink - FEC12 / 10G24)"
  #quit -code -3
} else {
  puts "Ok"
}

uplink_run 1us

uplink_setHeaderError
puts -nonewline [format "\tCheck unlock from header error ... "]
if {[uplink_waitForUnLock] != 0} {
  puts "Error"
  puts "Error: Uplink is still locked"
  #quit -code -3
} else {
  puts "Ok"
}

uplink_clrHeaderError
puts -nonewline [format "\tCheck recover after header error ... "]
if {[uplink_waitForLock] != 0} {
  puts "Error"
  puts "Error: Uplink is not locked"
  #quit -code -3
} else {
  puts "Ok"
}

puts -nonewline "\tCheck without error ... "  
uplink_run 1us
  
if { [uplink_getErrorStatus] != 0 } {
  puts "Error"
  puts "Error: Error detected (Uplink)"
  #quit -code -3
} else {
  puts "Ok"
}

puts "Simulation passed successfully"

#Enable back NUMERIC_STD.TO_UNSIGNED warnings(known warning from the data pattern generator)
set StdArithNoWarnings 0
set StdNumNoWarnings 0
set NumericStdNoWarnings 0

#quit -code 0