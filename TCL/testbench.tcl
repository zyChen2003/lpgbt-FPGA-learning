proc compile_project {} {

	set library_file_list {
		work {	TestBench_sim/LpGBT_model/gf_add_3.v
                TestBench_sim/LpGBT_model/gf_add_4.v
                TestBench_sim/LpGBT_model/gf_add_5.v
				TestBench_sim/LpGBT_model/gf_inv_3.v
				TestBench_sim/LpGBT_model/gf_log_3.v
				TestBench_sim/LpGBT_model/gf_mult_3.v
				TestBench_sim/LpGBT_model/gf_mult_4.v
				TestBench_sim/LpGBT_model/gf_mult_5.v
				TestBench_sim/LpGBT_model/gf_multBy2_3.v
				TestBench_sim/LpGBT_model/gf_multBy3_4.v
				TestBench_sim/LpGBT_model/gf_multBy2_4.v
				TestBench_sim/LpGBT_model/gf_multBy3_5.v
				TestBench_sim/LpGBT_model/gf_multBy2_5.v
				TestBench_sim/LpGBT_model/rs_decoder_N7K5.v
				TestBench_sim/LpGBT_model/rs_encoder_N15K13.v
				TestBench_sim/LpGBT_model/rs_encoder_N31K29.v
				TestBench_sim/LpGBT_model/dataPathFecCounter.v
				TestBench_sim/LpGBT_model/downLinkFECDecoder.v
				TestBench_sim/LpGBT_model/downLinkDeinterleaver.v
				TestBench_sim/LpGBT_model/descrambler36bitOrder36.v
				TestBench_sim/LpGBT_model/scrambler51bitOrder49.v
				TestBench_sim/LpGBT_model/scrambler53bitOrder49.v
				TestBench_sim/LpGBT_model/scrambler58bitOrder58.v
				TestBench_sim/LpGBT_model/scrambler60bitOrder58.v
				TestBench_sim/LpGBT_model/downLinkDataPath.v				
				TestBench_sim/LpGBT_model/upLinkScrambler.v		
				TestBench_sim/LpGBT_model/upLinkFECEncoder.v	
				TestBench_sim/LpGBT_model/upLinkDataSelect.v				
				TestBench_sim/LpGBT_model/upLinkInterleaver.v				
				TestBench_sim/LpGBT_model/upLinkDataPath.v				
				TestBench_sim/LpGBT_model/dataPath.v				
				LpGBT-FPGA/lpgbtfpga_package.vhd
				LpGBT-FPGA/dataPath/downlink_interleaver.vhd
				LpGBT-FPGA/fecCodec/fec_rsEncoderN7K5.vhd	
				LpGBT-FPGA/dataPath/downlink_fecEncoder.vhd
				LpGBT-FPGA/scrDscr/scrambler_36bitOrder36.vhd
				LpGBT-FPGA/dataPath/downlink_dataPath.vhd
                LpGBT-FPGA/dataPath/uplink_deinterleaverFec5.vhd
                LpGBT-FPGA/dataPath/uplink_deinterleaverFec12.vhd
                LpGBT-FPGA/dataPath/uplink_deinterleaver.vhd
                LpGBT-FPGA/fecCodec/fec_rsDecoderN31K29.vhd
                LpGBT-FPGA/fecCodec/fec_rsDecoderN15K13.vhd
                LpGBT-FPGA/dataPath/uplink_decoder.vhd
                LpGBT-FPGA/scrDscr/descrambler_51bitOrder49.vhd
                LpGBT-FPGA/scrDscr/descrambler_53bitOrder49.vhd
                LpGBT-FPGA/scrDscr/descrambler_58bitOrder58.vhd
                LpGBT-FPGA/scrDscr/descrambler_60bitOrder58.vhd
                LpGBT-FPGA/dataPath/uplink_descrambler.vhd
                LpGBT-FPGA/dataPath/uplink_dataPath.vhd
                LpGBT-FPGA/gearbox/txgearbox.vhd
                LpGBT-FPGA/gearbox/rxgearbox.vhd
                LpGBT-FPGA/mgtFrameAligner/mgt_frameAligner.vhd
                Mgt/mgtEmul_top.vhd
				TestBench_sim/clockemul_top.vhd
				TestBench_sim/resetgen_top.vhd
				TestBench_sim/datarouter_top.vhd
				TestBench_sim/uplinkstimulis_top.vhd
				TestBench_sim/downlinkstimulis_top.vhd
				TestBench_sim/lpgbtemul_top.vhd
				TestBench_sim/lpgbtfpga_top.vhd
				TestBench_sim/top_tb.vhd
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
		eval vsim work.top_tb -t 10ps -novopt
        reset_waves
	}
    
	restart -force
	
    set initRxPMA [expr {round(rand()*256)}]
    puts $initRxPMA
    force -freeze sim:/top_tb/rxPMAInitVal_s [format "%x" $initRxPMA] 0
    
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