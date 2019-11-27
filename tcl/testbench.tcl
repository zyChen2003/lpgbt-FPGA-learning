proc compile_project {} {

	set library_file_list {
		work {	lpgbt-fpga/lpgbtfpga_package.vhd
                lpgbt-fpga/downlink/rs_encoder_N7K5.vhd
                lpgbt-fpga/downlink/lpgbtfpga_txgearbox.vhd
                lpgbt-fpga/downlink/lpgbtfpga_interleaver.vhd
                lpgbt-fpga/downlink/lpgbtfpga_scrambler.vhd
                lpgbt-fpga/downlink/lpgbtfpga_encoder.vhd
                lpgbt-fpga/lpbgtfpga_downlink.vhd
                lpgbt-fpga/uplink/descrambler_51bitOrder49.vhd
                lpgbt-fpga/uplink/descrambler_53bitOrder49.vhd
                lpgbt-fpga/uplink/descrambler_58bitOrder58.vhd
                lpgbt-fpga/uplink/descrambler_60bitOrder58.vhd
                lpgbt-fpga/uplink/fec_rsDecoderN15K13.vhd
                lpgbt-fpga/uplink/fec_rsDecoderN31K29.vhd
                lpgbt-fpga/uplink/lpgbtfpga_decoder.vhd
                lpgbt-fpga/uplink/lpgbtfpga_deinterleaver.vhd
                lpgbt-fpga/uplink/lpgbtfpga_descrambler.vhd
                lpgbt-fpga/uplink/lpgbtfpga_framealigner.vhd
                lpgbt-fpga/uplink/lpgbtfpga_rxgearbox.vhd
                lpgbt-fpga/lpgbtfpga_uplink.vhd
                mgt/mgtEmul_top.vhd
                hdl/bus_multiplexer_pkg.vhd
                hdl/lpgbtfpga_10g24.vhd
                hdl/prbs/prbs7_1b_checker.vhd
                hdl/prbs/prbs7_2b_checker.vhd
                hdl/prbs/prbs7_4b_checker.vhd
                hdl/prbs/prbs7_8b_checker.vhd
                hdl/prbs/prbs7_16b_checker.vhd
                hdl/prbs/prbs7_32b_checker.vhd
                hdl/prbs/prbs7_1b_generator.vhd
                hdl/prbs/prbs7_2b_generator.vhd
                hdl/prbs/prbs7_4b_generator.vhd
                hdl/prbs/prbs7_8b_generator.vhd
                hdl/prbs/prbs7_64b_generator.vhd
                hdl/lpgbtfpga_patternchecker.vhd
                hdl/lpgbtfpga_patterngen.vhd
                hdl/lpgbtfpga_sim_10g24.vhd
				}

	}

	foreach {library file_list} $library_file_list {
	  vlib $library
	  vmap work $library

	  foreach file $file_list {
		if [regexp {.vhdl?$} $file] {
			if {[catch {vcom -93 $file} ccode]} {
				return -2
			}
		} else {
			if {[catch {vlog $file +incdir+./Testbench/LpGBT_model} ccode]} {
				return -2
			}
		}
	  }
	}

    return 0
}

proc simulate {{restart "restart"}} {

	if { $restart == "start" } {
		eval vsim work.lpgbtfpga_sim_10g24 -t 10ps -novopt
        #reset_waves
	}

	restart -force

    #set initRxPMA [expr {round(rand()*256)}]
    #puts $initRxPMA
    #force -freeze sim:/top_tb/rxPMAInitVal_s [format "%x" $initRxPMA] 0

}

proc reset_waves {} {
	delete wave *

	add wave -noupdate -divider -height 20 "Clock & Reset"
	add wave -label "Clock 40MHz"  		        sim:/top_tb/clk_40MHz_s
	add wave -label "Clock MGTSerial"  	        sim:/top_tb/clk_mgtSerial_s

	add wave -label "FPGA Down rst"             sim:/top_tb/lpgbtfpga_downlinkrst_s
	add wave -label "FPGA Up rst"               sim:/top_tb/lpgbtfpga_uplinkrst_s
	add wave -label "Emul Down rst"             sim:/top_tb/lpgbtemul_downlinkrst_s
	add wave -label "Emul Up rst"               sim:/top_tb/lpgbtemul_uplinkrst_s

	add wave -label "FPGA Up rdy"               sim:/top_tb/lpgbtfpga_uplinkrdy_s
	add wave -label "FPGA Down rdy"             sim:/top_tb/lpgbtfpga_downlinkrdy_s
	add wave -label "Emul Up rdy"               sim:/top_tb/lpgbtemul_uplinkrdy_s
	add wave -label "Emul Down rdy"             sim:/top_tb/lpgbtemul_downlinkrdy_s

	add wave -noupdate -divider -height 20 "Serial lanes"
	add wave -label "Clock"  	                sim:/top_tb/clk_mgtSerial_s
	add wave -label "Downlink"  		        sim:/top_tb/downlinkSerial_s
    add wave -label "Uplink"                    sim:/top_tb/uplinkSerial_s

	add wave -noupdate -divider -height 20 "LpGBT-FPGA Config"
	add wave -label "MGT Init ph."  	        sim:/top_tb/rxPMAInitVal_s
    add wave -label "FEC sel."  	            sim:/top_tb/uplinkSelectFEC_s
    add wave -label "Datarate sel."  	        sim:/top_tb/uplinkSelectDataRate_s

	add wave -noupdate -divider -height 20 "LpGBT-FPGA Downlink"
	add wave -label "Downlink user"  	        sim:/top_tb/lpgbtfpga_downlinkUserData_s
	add wave -label "Downlink EC"  	            sim:/top_tb/lpgbtfpga_downlinkEcData_s
	add wave -label "Downlink IC"     	        sim:/top_tb/lpgbtfpga_downlinkIcData_s

	add wave -noupdate -divider -height 20 "LpGBT-Emul. Downlink"
	add wave -label "Clock"  	                sim:/top_tb/lpgbtemul_downlinkclk_s
	add wave -label "Clock En."                 sim:/top_tb/lpgbtemul_downlinkclken_s
	add wave -label "Downlink user"  	        sim:/top_tb/lpgbtemul_downlinkUserData_s
	add wave -label "Downlink EC"  	            sim:/top_tb/lpgbtemul_downlinkEcData_s
	add wave -label "Downlink IC"     	        sim:/top_tb/lpgbtemul_downlinkIcData_s

	add wave -noupdate -divider -height 20 "LpGBT-FPGA Uplink"
	add wave -label "Uplink user"  	            sim:/top_tb/lpgbtfpga_uplinkUserData_s
	add wave -label "Uplink EC"  	            sim:/top_tb/lpgbtfpga_uplinkEcData_s
	add wave -label "Uplink IC"     	        sim:/top_tb/lpgbtfpga_uplinkIcData_s

	add wave -noupdate -divider -height 20 "LpGBT-Emul Uplink"
	add wave -label "Uplink user"               sim:/top_tb/lpgbtemul_uplinkUserData_s
	add wave -label "Uplink EC"  	            sim:/top_tb/lpgbtemul_uplinkEcData_s
	add wave -label "Uplink IC"     	        sim:/top_tb/lpgbtemul_uplinkIcData_s

	add wave -noupdate -divider -height 20 "Checker"
	add wave -label "Uplink error"              sim:/top_tb/uplink_error_s
	add wave -label "Downlink error"            sim:/top_tb/downlink_error_s

	add wave -noupdate -divider -height 20 "Test signals"
	add wave -label "Uplink error mask"         sim:/top_tb/uplinkErrorMaskInject_s
	add wave -label "Downlink error maks"       sim:/top_tb/downlinkErrorMaskInject_s
	add wave -label "Downlink header error"     sim:/top_tb/downlink_forceHeaderErr_s
	add wave -label "Uplink header error"       sim:/top_tb/uplink_forceHeaderErr_s
}

#DOWNLINK Functions
proc downlink_reset {} {

	force -freeze sim:/top_tb/lpgbtfpga_downlinkrst_s 0 0
	force -freeze sim:/top_tb/lpgbtfpga_downlinkrst_s 1 50 ns
	force -freeze sim:/top_tb/lpgbtfpga_downlinkrst_s 0 100 ns

	run 100ns

	return 0
}

proc downlink_run {{duration 1us} {errorMask 0x0000000000000000}} {
    force -freeze sim:/top_tb/downlinkErrorMaskInject_s 64'h$errorMask 0
	run $duration
}

proc downlink_waitForLock {{timeout 100}} {

    for {set i 0} {$i < $timeout} {incr i} {
        run 1us

        if {[downlink_isLocked] == 1} {
            return 0
        }
    }

    return -1
}

proc downlink_isLocked {} {
    return [exa sim:/top_tb/lpgbtemul_downlinkrdy_s]
}

proc downlink_getErrorStatus {} {
    return [exa sim:/top_tb/downlink_error_s]
}

proc downlink_setHeaderError {} {
    force -freeze sim:/top_tb/downlink_forceHeaderErr_s 1 0
    run 1us
}

proc downlink_clrHeaderError {} {
    force -freeze sim:/top_tb/downlink_forceHeaderErr_s 0 0
    run 1us
}

#UPLINK functions
proc uplink_configure {fecmode datarate} {

	force -freeze sim:/top_tb/uplinkSelectFEC_s $fecmode 0
	force -freeze sim:/top_tb/uplinkSelectDataRate_s $datarate 0

	return 0
}

proc uplink_reset {} {

	force -freeze sim:/top_tb/lpgbtfpga_uplinkrst_s 0 0
	force -freeze sim:/top_tb/lpgbtfpga_uplinkrst_s 1 50 ns
	force -freeze sim:/top_tb/lpgbtfpga_uplinkrst_s 0 100 ns

	run 100ns

	return 0
}

proc uplink_run {{duration 1us} {errorMask 0}} {
    force -freeze sim:/top_tb/uplinkErrorMaskInject_s 256'h$errorMask 0
	run $duration
}

proc uplink_waitForLock {{timeout 100}} {

    for {set i 0} {$i < $timeout} {incr i} {
        run 1us

        if {[uplink_isLocked] == 1} {
            return 0
        }
    }

    return -1
}

proc uplink_waitForUnLock {{timeout 30}} {

    for {set i 0} {$i < $timeout} {incr i} {
        run 1us

        if {[uplink_isLocked] == 0} {
            return 0
        }
    }

    return -1
}

proc uplink_isLocked {} {
    return [exa sim:/top_tb/lpgbtfpga_uplinkrdy_s]
}

proc uplink_getErrorStatus {} {
    return [exa sim:/top_tb/uplink_error_s]
}

proc uplink_setHeaderError {} {
    force -freeze sim:/top_tb/uplink_forceHeaderErr_s 1 0
    run 1us
}

proc uplink_clrHeaderError {} {
    force -freeze sim:/top_tb/uplink_forceHeaderErr_s 0 0
    run 1us
}