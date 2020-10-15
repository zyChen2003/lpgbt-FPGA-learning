proc compile_project {} {

	set library_file_list {
		work {	lpgbt_model/rtl/questa/lpGBT.svp
                lpgbt-fpga/lpgbtfpga_package.vhd
                lpgbt-fpga/downlink/rs_encoder_N7K5.vhd
                lpgbt-fpga/downlink/lpgbtfpga_txgearbox.vhd
                lpgbt-fpga/downlink/lpgbtfpga_interleaver.vhd
                lpgbt-fpga/downlink/lpgbtfpga_scrambler.vhd
                lpgbt-fpga/downlink/lpgbtfpga_encoder.vhd
                lpgbt-fpga/lpgbtfpga_downlink.vhd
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
                hdl/clockemul_top.vhd
				hdl/lpgbt_model_wrapper.vhd
                hdl/top_tb.vhd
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
			if {[catch {vlog $file} ccode]} {
				return -2
			}
		}
	  }
	}

    return 0
}

proc simulate {{restart "restart"}} {

	if { $restart == "start" } {
		eval vsim -voptargs=+acc=lprn work.top_tb -t 1ps
        reset_waves
	}

	restart -force

    #set initRxPMA [expr {round(rand()*256)}]
    #puts $initRxPMA
    #force -freeze sim:/top_tb/rxPMAInitVal_s [format "%x" $initRxPMA] 0

}

proc reset_waves {} {
	delete wave *

	add wave -noupdate -divider -height 20 "Clock & Reset"
	add wave -label "LpGBT RefClk"  	        sim:/top_tb/clk_lpgbtRefClk_s
	add wave -label "Clock MGTSerial"  	        sim:/top_tb/clk_mgtSerial_s

	add wave -label "FPGA Down rst"             sim:/top_tb/lpgbtfpga_downlinkrst_s
	add wave -label "FPGA Down rdy"             sim:/top_tb/lpgbtfpga_sim_10g24_inst/lpgbtfpga_downlinkrdy_s
	add wave -label "FPGA Up rst"               sim:/top_tb/lpgbtfpga_uplinkrst_s
	add wave -label "FPGA Up rdy"               sim:/top_tb/lpgbtfpga_sim_10g24_inst/lpgbtfpga_uplinkrdy_s

    add wave -label "ASIC RstN"                 sim:/top_tb/lpgbt_rstn_s
    add wave -label "ASIC Rdy"                  sim:/top_tb/lpgbt_rdy_s

	add wave -noupdate -divider -height 20 "Serial lanes"
	add wave -label "Clock"  	                sim:/top_tb/clk_mgtSerial_s
	add wave -label "Downlink"  		        sim:/top_tb/downlinkSerial_s
    add wave -label "Uplink"                    sim:/top_tb/uplinkSerial_s

	add wave -noupdate -divider -height 20 "LpGBT-FPGA Config"
	#add wave -label "MGT Init ph."  	        sim:/top_tb/rxPMAInitVal_s

	add wave -noupdate -divider -height 20 "LpGBT-FPGA Downlink"
	add wave -label "Downlink user"  	        sim:/top_tb/lpgbtfpga_sim_10g24_inst/lpgbtfpga_downlinkUserData_s
	add wave -label "Downlink EC"  	            sim:/top_tb/lpgbtfpga_sim_10g24_inst/lpgbtfpga_downlinkEcData_s
	add wave -label "Downlink IC"     	        sim:/top_tb/lpgbtfpga_sim_10g24_inst/lpgbtfpga_downlinkIcData_s

	add wave -noupdate -divider -height 20 "LpGBT-FPGA Uplink"
	add wave -label "Uplink user"  	            sim:/top_tb/lpgbtfpga_sim_10g24_inst/lpgbtfpga_uplinkUserData_s
	add wave -label "Uplink EC"  	            sim:/top_tb/lpgbtfpga_sim_10g24_inst/lpgbtfpga_uplinkEcData_s
	add wave -label "Uplink IC"     	        sim:/top_tb/lpgbtfpga_sim_10g24_inst/lpgbtfpga_uplinkIcData_s

    #add wave -noupdate -divider -height 20 "LpGBT-FPGA IC"
    #add wave -label "Tx. LpGBT Register"         sim:/top_tb/icInternalRegister
	#add wave -label "Tx. Data (Fifo)"            sim:/top_tb/icDataToFifo
	#add wave -label "Tx. Write (Fifo)"           sim:/top_tb/icWriteInFifo
    #add wave -label "Rx. Number to be read"      sim:/top_tb/icNbToBeRead
    #add wave -label "Rx. Empty (Fifo)"           sim:/top_tb/icRxEmpty
    #add wave -label "Rx. read (Fifo)"            sim:/top_tb/icRdFromFifo
    #add wave -label "Rx. data (Fifo)"            sim:/top_tb/icDataFromFifo

	#add wave -label "Tx. Send write"             sim:/top_tb/icStartWrite
	#add wave -label "Tx. Send read"              sim:/top_tb/icStartRead

    #add wave -noupdate -divider -height 20 "LpGBT-FPGA EC"
    #add wave -label "Tx. Channel"                sim:/top_tb/ecChannel
    #add wave -label "Tx. Command"                sim:/top_tb/ecCmd
    #add wave -label "Tx. Data"                   sim:/top_tb/ecData
    #add wave -label "Tx. Len"                    sim:/top_tb/ecLen
    #add wave -label "Tx. Transaction ID"         sim:/top_tb/ecTransactionId
    #add wave -label "Tx. Send command"           sim:/top_tb/ecSendCmd
    #add wave -label "Tx. Send connect"           sim:/top_tb/ecSendConnectCmd
    #add wave -label "Tx. Send reset"             sim:/top_tb/ecSendRstCmd

    #add wave -label "Rx. Addr"                   sim:/top_tb/ecRecAddr
    #add wave -label "Rx. Channel"                sim:/top_tb/ecRecChannel
    #add wave -label "Rx. Control"                sim:/top_tb/ecRecCtrl
    #add wave -label "Rx. Data"                   sim:/top_tb/ecRecData
    #add wave -label "Rx. Error"                  sim:/top_tb/ecRecError
    #add wave -label "Rx. Flag"                   sim:/top_tb/ecRecFlag
    #add wave -label "Rx. Len"                    sim:/top_tb/ecRecLen
    #add wave -label "Rx. Transaction ID"         sim:/top_tb/ecRecTrID

    #add wave -noupdate -divider -height 20 "External control"
    #add wave -label "EC from SCA"                 sim:/top_tb/lpgbt_model_wrapper_inst/dat_ec_fromsca_s
    #add wave -label "EC To SCA"                   sim:/top_tb/lpgbt_model_wrapper_inst/dat_ec_tosca_s

    add wave -noupdate -divider -height 20 "LpGBT Downlink"
    add wave -label "ePort 0"                   sim:/top_tb/dat_eport0_downlink_s
    add wave -label "ePort 1"                   sim:/top_tb/dat_eport1_downlink_s
    add wave -label "ePort 2"                   sim:/top_tb/dat_eport2_downlink_s
    add wave -label "ePort 3"                   sim:/top_tb/dat_eport3_downlink_s
    add wave -label "ePort 4"                   sim:/top_tb/dat_eport10_downlink_s
    add wave -label "ePort 5"                   sim:/top_tb/dat_eport11_downlink_s
    add wave -label "ePort 6"                   sim:/top_tb/dat_eport12_downlink_s
    add wave -label "ePort 7"                   sim:/top_tb/dat_eport13_downlink_s
    add wave -label "ePort 8"                   sim:/top_tb/dat_eport20_downlink_s
    add wave -label "ePort 9"                   sim:/top_tb/dat_eport21_downlink_s
    add wave -label "ePort 10"                  sim:/top_tb/dat_eport22_downlink_s
    add wave -label "ePort 11"                  sim:/top_tb/dat_eport23_downlink_s
    add wave -label "ePort 12"                  sim:/top_tb/dat_eport30_downlink_s
    add wave -label "ePort 13"                  sim:/top_tb/dat_eport31_downlink_s
    add wave -label "ePort 14"                  sim:/top_tb/dat_eport32_downlink_s
    add wave -label "ePort 15"                  sim:/top_tb/dat_eport33_downlink_s

    add wave -noupdate -divider -height 20 "LpGBT Uplink"
    add wave -label "ePort 0"                   sim:/top_tb/dat_eport0_uplink_s
    add wave -label "ePort 1"                   sim:/top_tb/dat_eport1_uplink_s
    add wave -label "ePort 2"                   sim:/top_tb/dat_eport2_uplink_s
    add wave -label "ePort 3"                   sim:/top_tb/dat_eport3_uplink_s
    add wave -label "ePort 4"                   sim:/top_tb/dat_eport10_uplink_s
    add wave -label "ePort 5"                   sim:/top_tb/dat_eport11_uplink_s
    add wave -label "ePort 6"                   sim:/top_tb/dat_eport12_uplink_s
    add wave -label "ePort 7"                   sim:/top_tb/dat_eport13_uplink_s
    add wave -label "ePort 8"                   sim:/top_tb/dat_eport20_uplink_s
    add wave -label "ePort 9"                   sim:/top_tb/dat_eport21_uplink_s
    add wave -label "ePort 10"                  sim:/top_tb/dat_eport22_uplink_s
    add wave -label "ePort 11"                  sim:/top_tb/dat_eport23_uplink_s
    add wave -label "ePort 12"                  sim:/top_tb/dat_eport30_uplink_s
    add wave -label "ePort 13"                  sim:/top_tb/dat_eport31_uplink_s
    add wave -label "ePort 14"                  sim:/top_tb/dat_eport32_uplink_s
    add wave -label "ePort 15"                  sim:/top_tb/dat_eport33_uplink_s
    add wave -label "ePort 16"                  sim:/top_tb/dat_eport40_uplink_s
    add wave -label "ePort 17"                  sim:/top_tb/dat_eport41_uplink_s
    add wave -label "ePort 18"                  sim:/top_tb/dat_eport42_uplink_s
    add wave -label "ePort 19"                  sim:/top_tb/dat_eport43_uplink_s
    add wave -label "ePort 20"                  sim:/top_tb/dat_eport50_uplink_s
    add wave -label "ePort 21"                  sim:/top_tb/dat_eport51_uplink_s
    add wave -label "ePort 22"                  sim:/top_tb/dat_eport52_uplink_s
    add wave -label "ePort 23"                  sim:/top_tb/dat_eport53_uplink_s
    add wave -label "ePort 24"                  sim:/top_tb/dat_eport60_uplink_s
    add wave -label "ePort 25"                  sim:/top_tb/dat_eport61_uplink_s
    add wave -label "ePort 26"                  sim:/top_tb/dat_eport62_uplink_s
    add wave -label "ePort 27"                  sim:/top_tb/dat_eport63_uplink_s

    add wave -noupdate -divider -height 20 "LpGBT eClks"
    add wave -label "eClk0"                      sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport0_o
    add wave -label "eClk1"                      sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport1_o
    add wave -label "eClk2"                      sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport2_o
    add wave -label "eClk3"                      sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport3_o
    add wave -label "eClk4"                      sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport4_o
    add wave -label "eClk5"                      sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport5_o
    add wave -label "eClk6"                      sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport6_o
    add wave -label "eClk7"                      sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport7_o
    add wave -label "eClk8"                      sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport8_o
    add wave -label "eClk9"                      sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport9_o
    add wave -label "eClk10"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport10_o
    add wave -label "eClk11"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport11_o
    add wave -label "eClk12"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport12_o
    add wave -label "eClk13"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport13_o
    add wave -label "eClk14"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport14_o
    add wave -label "eClk15"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport15_o
    add wave -label "eClk16"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport16_o
    add wave -label "eClk17"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport17_o
    add wave -label "eClk18"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport18_o
    add wave -label "eClk19"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport19_o
    add wave -label "eClk20"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport20_o
    add wave -label "eClk21"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport21_o
    add wave -label "eClk22"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport22_o
    add wave -label "eClk23"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport23_o
    add wave -label "eClk24"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport24_o
    add wave -label "eClk25"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport25_o
    add wave -label "eClk26"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport26_o
    add wave -label "eClk27"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport27_o
    add wave -label "eClk28"                     sim:/top_tb/lpgbt_model_wrapper_inst/clk_eport28_o
}

#lpGBT Functions
proc lpgbt_waitForLock {{timeout 100}} {

    for {set i 0} {$i < $timeout} {incr i} {
        run 1us

        if {[lpgbt_isLocked] == 1} {
            return 0
        }
    }

    return -1
}

proc lpgbt_isLocked {} {
    return [exa sim:/top_tb/lpgbt_rdy_s]
}

#DOWNLINK Functions
proc downlink_reset {} {

	force -freeze sim:/top_tb/lpgbtfpga_downlinkrst_s 0 0
	force -freeze sim:/top_tb/lpgbtfpga_downlinkrst_s 1 50 ns
	force -freeze sim:/top_tb/lpgbtfpga_downlinkrst_s 0 100 ns

	run 100ns

	return 0
}

proc setDownlinkELinks {} {
    force -freeze sim:/top_tb/lpgbtfpga_sim_10g24_inst/lpgbtfpga_downlinkUserData_s 32'hFFFFFFFF 0
}

proc clearDownlinkELinks {} {
    force -freeze sim:/top_tb/lpgbtfpga_sim_10g24_inst/lpgbtfpga_downlinkUserData_s 32'h00000000 0
}

proc downlink_run {{duration 1us} {errorMask 0x0000000000000000}} {
    force -freeze sim:/top_tb/lpgbtfpga_sim_10g24_inst/downlinkErrorMaskInject_s 64'h$errorMask 0
	run $duration
}

proc downlink_setHeaderError {} {
    force -freeze sim:/top_tb/lpgbtfpga_sim_10g24_inst/downlink_forceHeaderErr_s 1 0
    run 1us
}

proc downlink_clrHeaderError {} {
    force -freeze sim:/top_tb/lpgbtfpga_sim_10g24_inst/downlink_forceHeaderErr_s 0 0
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
    force -freeze sim:/top_tb/lpgbtfpga_sim_10g24_inst/uplinkErrorMaskInject_s 256'h$errorMask 0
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
    return [exa sim:/top_tb/lpgbtfpga_sim_10g24_inst/lpgbtfpga_uplinkrdy_s]
}
proc uplink_setHeaderError {} {
    force -freeze sim:/top_tb/lpgbtfpga_sim_10g24_inst/uplink_forceHeaderErr_s 1 0
    run 1us
}

proc uplink_clrHeaderError {} {
    force -freeze sim:/top_tb/lpgbtfpga_sim_10g24_inst/uplink_forceHeaderErr_s 0 0
    run 1us
}

proc setUplinkELinks {} {
    force -freeze sim:/top_tb/dat_eport0_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport1_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport2_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport3_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport10_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport11_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport12_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport13_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport20_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport21_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport22_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport23_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport30_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport31_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport32_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport33_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport40_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport41_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport42_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport43_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport50_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport51_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport52_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport53_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport60_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport61_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport62_uplink_s 1 0
    force -freeze sim:/top_tb/dat_eport63_uplink_s 1 0

}

proc clearUplinkELinks {} {
    force -freeze sim:/top_tb/dat_eport0_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport1_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport2_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport3_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport10_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport11_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport12_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport13_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport20_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport21_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport22_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport23_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport30_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport31_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport32_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport33_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport40_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport41_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport42_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport43_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport50_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport51_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport52_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport53_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport60_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport61_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport62_uplink_s 0 0
    force -freeze sim:/top_tb/dat_eport63_uplink_s 0 0
}