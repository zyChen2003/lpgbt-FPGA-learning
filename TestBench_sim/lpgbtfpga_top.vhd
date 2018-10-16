-------------------------------------------------------
--! @file
--! @author Julian Mendez <julian.mendez@cern.ch> (CERN - EP-ESE-BE)
--! @version 1.0
--! @brief LpGBT-FPGA Top
-------------------------------------------------------

--! Include the IEEE VHDL standard library
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

--! Include the LpGBT-FPGA specific package
use work.lpgbtfpga_package.all;

entity lpgbtFpga_top is 
   GENERIC (
        c_enableErrInj                   : std_logic := '0'                     --! Serial error injector enable ('1': ON / '0': OFF) - Used to test the encoding robustness
   );
   PORT (
        -- Clocks
        donwlinkClk_i                    : in  std_logic;                       --! Downlink datapath clock (either 320 or 40MHz)
        downlinkClkEn_i                  : in  std_logic;                       --! Clock enable (1 over 8 when encoding runs @ 320Mhz, '1' @ 40MHz)
        
        uplinkClk_o                      : out std_logic;                       --! Clock provided by the Rx serdes: in phase with data
        uplinkClkEn_o                    : out std_logic;                       --! Clock enable pulsed when new data is ready
        
        downlinkRst_i                    : in  std_logic;                       --! Reset the downlink path
        uplinkRst_i                      : in  std_logic;                       --! Reset the uplink path
        
        -- Down link
        downlinkUserData_i               : in  std_logic_vector(31 downto 0);   --! Downlink data (user)
        downlinkEcData_i                 : in  std_logic_vector(1 downto 0);    --! Downlink EC field
        downlinkIcData_i                 : in  std_logic_vector(1 downto 0);    --! Downlink IC field
                
        downLinkBypassInterleaver_i      : in  std_logic;                       --! Bypass downlink interleaver (test purpose only)
        downLinkBypassFECEncoder_i       : in  std_logic;                       --! Bypass downlink FEC (test purpose only)
        downLinkBypassScrambler_i        : in  std_logic;                       --! Bypass downlink scrambler (test purpose only)
        
        downlinkReady_o                  : out std_logic;                       --! Downlink ready status
        
        -- Up link
        uplinkUserData_o                 : out std_logic_vector(229 downto 0);  --! Uplink data (user)
        uplinkEcData_o                   : out std_logic_vector(1 downto 0);    --! Uplink EC field
        uplinkIcData_o                   : out std_logic_vector(1 downto 0);    --! Uplink IC field
                
        uplinkSelectDataRate_i           : in  std_logic;                       --! Uplink datarate selection (dynamic mode only - '0': 5.12Gbps / '1': 10.24Gbps)
        uplinkSelectFEC_i                : in  std_logic;                       --! Uplink FEC selection (dynamic mode only - '0': FEC5 / '1': FEC12)
        uplinkBypassInterleaver_i        : in  std_logic;                       --! Bypass uplink interleaver (test purpose only)
        uplinkBypassFECEncoder_i         : in  std_logic;                       --! Bypass uplink FEC (test purpose only)
        uplinkBypassScrambler_i          : in  std_logic;                       --! Bypass uplink scrambler (test purpose only)

        uplinkReady_o                    : out std_logic;                       --! Uplink ready status
        
        -- MGT
        clk_mgtSerialClk_i               : in  std_logic;                       --! Transceiver serial clock
        rxPMAInitVal_i                   : in  std_logic_vector(7 downto 0); --integer range 0 to 256;          --! Start-up time emulation (random value set by the TCL script)

        
        clk_mgtTxClk_o                   : out std_logic;
        clk_mgtRxClk_o                   : out std_logic;

        downlinkSerial_o                 : out std_logic;                       --! Tx serial lane
        uplinkSerial_i                   : in  std_logic;                       --! Rx serial lane
        

        -- Test feature
		downlink_skipCycle				 : in  std_logic_vector(1 downto 0);	--! skipCycle in the downlink frame. makes the lpGBT lose lock and forces a new relock; this is clk'ed with txclk
																							--! MSB is direction, LSB is enable
																							
        downlink_forceHeaderErr_i        : in  std_logic;                       --! Force wrong header (downlink)
        downlinkErrorMaskInject_i        : in  std_logic_vector(63 downto 0);   --! Force bit flip (downlink - serial)
        uplink_forceHeaderErr_i          : in  std_logic;                       --! Force wrong header (uplink)
        uplinkErrorMaskInject_i          : in  std_logic_vector(255 downto 0)   --! Force bit flip (uplink - serial)
        
   ); 
end lpgbtFpga_top;

--=================================================================================================--
--####################################   Architecture   ###########################################-- 
--=================================================================================================--

architecture behavioral of lpgbtFpga_top is
    
    -- Components declaration
    COMPONENT LpGBT_FPGA_Downlink_datapath
       PORT (
            -- Clocks
            donwlinkClk_i                    : in  std_logic;
            downlinkClkEn_i                  : in  std_logic;
            
            downlinkRst_i                    : in  std_logic;
            
            -- Down link
            downlinkUserData_i               : in  std_logic_vector(31 downto 0);
            downlinkEcData_i                 : in  std_logic_vector(1 downto 0);
            downlinkIcData_i                 : in  std_logic_vector(1 downto 0);
            
            downLinkFrame_o                  : out std_logic_vector(63 downto 0);
            
            downLinkBypassInterleaver_i      : in  std_logic;
            downLinkBypassFECEncoder_i       : in  std_logic;
            downLinkBypassScrambler_i        : in  std_logic;
            
            downlinkReady_o                  : out std_logic
       );   
    END COMPONENT;
    
    COMPONENT txGearbox
        generic (
            c_clockRatio                  : integer;
            c_inputWidth                  : integer;
            c_outputWidth                 : integer
        );
        port (
            -- Clock and reset
            clk_inClk_i                   : in  std_logic;
            clk_clkEn_i                   : in  std_logic;
            clk_outClk_i                  : in  std_logic;
            
            rst_gearbox_i                 : in  std_logic;

            -- Data
            dat_inFrame_i                 : in  std_logic_vector((c_inputWidth-1) downto 0);
            dat_outFrame_o                : out std_logic_vector((c_outputWidth-1) downto 0);
            
            -- Status
            sta_gbRdy_o                   : out std_logic   
        );
    END COMPONENT;
    
    COMPONENT LpGBT_FPGA_Uplink_datapath
       GENERIC(
            DATARATE                         : integer range 0 to 2 := DYNAMIC;
            FEC                              : integer range 0 to 2 := DYNAMIC
       );                                    
       PORT (                                
            -- Clock and reset               
            uplinkClk_i                      : in  std_logic;
            uplinkClkInEn_i                  : in  std_logic;
            uplinkClkOutEn_o                 : out std_logic;
            uplinkRst_i                      : in  std_logic;

            -- Input                         
            uplinkFrame_i                    : in  std_logic_vector(255 downto 0);

            -- Data                          
            uplinkUserData_o                 : out std_logic_vector(229 downto 0);
            uplinkEcData_o                   : out std_logic_vector(1 downto 0);
            uplinkIcData_o                   : out std_logic_vector(1 downto 0);

            -- Control                       
            uplinkSelectDataRate_i           : in  std_logic;      -- '0': 5.12Gbps / '1': 10.24Gbps
            uplinkSelectFEC_i                : in  std_logic;      -- '0': FEC5 / '1': FEC12
            uplinkBypassInterleaver_i        : in  std_logic;  
            uplinkBypassFECEncoder_i         : in  std_logic;
            uplinkBypassScrambler_i          : in  std_logic;

            uplinkReady_o                    : out std_logic
       );  
    END COMPONENT;
    
    COMPONENT mgtEmul_top
       PORT (
            -- Reset
            rst_txRst_i                      : in  std_logic;
            rst_rxRst_i                      : in  std_logic;

            -- Clocks                        
            clk_mgtSerialClk_i               : in  std_logic;            
            clk_mgtTxUsrclk_o                : out std_logic;
            clk_mgtRxUsrclk_o                : out std_logic;

            -- PCS Data                      
            data_txword_i                    : in  std_logic_vector(31 downto 0);
            data_rxword_o                    : out std_logic_vector(31 downto 0);

            -- Serial lane                   
            ser_tx_o                         : out std_logic;
            ser_rx_i                         : in  std_logic;

            -- Status                        
            sta_mgtTxRdy_o                   : out std_logic;
            sta_mgtRxRdy_o                   : out std_logic;

            -- Control                       
            ctr_clkSlip_i                    : in  std_logic;

            -- Config
            rxPMAInitVal_i                   : in  std_logic_vector(7 downto 0) --in  integer range 0 to 256 -- Shall be random value set by a TCL script to make the startup time random
       );
    END COMPONENT;
    
    COMPONENT mgt_framealigner
        generic (
            c_wordRatio                      : integer;
            c_headerPattern                  : std_logic_vector;
            c_wordSize                       : integer;
            c_allowedFalseHeader             : integer;
            c_allowedFalseHeaderOverN        : integer;
            c_requiredTrueHeader             : integer;
            
            c_resetOnEven                    : integer := 0;
            c_bitslip_mindly                 : integer := 40
        );
        port (     
            -- Clock(s)
            clk_pcsRx_i                      : in  std_logic;
            clk_freeRunningClk_i             : in  std_logic;
            
            -- Reset(s)
            rst_pattsearch_i                 : in  std_logic;
            rst_mgtctrler_i                  : in  std_logic;
            rst_rstoneven_o                  : out std_logic;
            
            -- Control
            cmd_bitslipCtrl_o                : out std_logic;
            cmd_rstonevenoroddsel_i          : in  std_logic;
            
            -- Status
            sta_headerLocked_o               : out std_logic;
            sta_headerFlag_o                 : out std_logic;
            
            -- Data
            dat_word_i                       : in  std_logic_vector(c_headerPattern'length-1 downto 0)
       );  
    END COMPONENT;
    
    COMPONENT rxGearbox
        generic (
            c_clockRatio                  : integer;
            c_inputWidth                  : integer;
            c_outputWidth                 : integer;
            c_counterInitValue            : integer
        );
        port (
            -- Clock and reset
            clk_inClk_i                   : in  std_logic;
            clk_clkEn_i                   : in  std_logic;
            clk_dataFlag_o                : out std_logic;
            
            rst_gearbox_i                 : in  std_logic;

            -- Data
            dat_inFrame_i                 : in  std_logic_vector((c_inputWidth-1) downto 0);
            dat_outFrame_o                : out std_logic_vector((c_inputWidth*c_clockRatio)-1 downto 0);
            
            -- Status
            sta_gbRdy_o                   : out std_logic    
        );
    END COMPONENT;
    
    -- Signals
    
        -- MGT:
        signal clk_mgtTxUsrclk_s                     : std_logic;
        signal clk_mgtRxUsrclk_s                     : std_logic;
        signal sta_mgtTxRdy_s                        : std_logic;
        signal sta_mgtRxRdy_s                        : std_logic;        
        signal upLinkFrame_from_mgt_s                : std_logic_vector(31 downto 0);
                
        -- Pattern search:
        signal rst_patternsearch_s                   : std_logic;
        signal dat_upLinkWord_toPattSrch_10g24_s     : std_logic_vector(1 downto 0);
        signal dat_upLinkWord_toPattSrch_5g12_s      : std_logic_vector(3 downto 0);
        signal ctr_clkSlip_s                         : std_logic;
        signal ctr_clkSlip_5g12_s                    : std_logic;
        signal ctr_clkSlip_10g24_s                   : std_logic;
        signal sta_headeLocked_s                     : std_logic;
        signal sta_headeLocked_10g24_s               : std_logic;
        signal sta_headeLocked_5g12_s                : std_logic;
        signal sta_headerFlag_10g24_s                : std_logic;
        signal sta_headerFlag_5g12_s                 : std_logic;
        signal sta_headerFlag_s                      : std_logic;
        
        -- Downlink datapath:
        signal downlinkRst_to_datapath_s             : std_logic;
        signal downlinkFrame_from_datapath_s         : std_logic_vector(63 downto 0);
        
        -- Tx gearbox:
        signal rst_txgearbox_s                       : std_logic;
        signal sta_txGbRdy_s                         : std_logic;
        signal downLinkFrame_to_mgt_s                : std_logic_vector(31 downto 0);
        
        -- Rx gearbox:
        signal rst_rxgearbox_10g24_s                 : std_logic;
        signal rst_rxgearbox_5g12_s                  : std_logic;
        signal sta_rxGbRdy_s                         : std_logic;
        signal uplinkFrame_from_rxgb_s               : std_logic_vector(255 downto 0);
        signal uplinkFrame_from_5g12_rxgb_s          : std_logic_vector(255 downto 0);
        signal uplinkFrame_from_10g24_rxgb_s         : std_logic_vector(255 downto 0);
        signal sta_rxGbRdy_10g24_s                   : std_logic;
        signal sta_rxGbRdy_5g12_s                    : std_logic;
        
        signal clk_dataFlag_rxgearbox_10g24_s        : std_logic;
        signal clk_dataFlag_rxgearbox_5g12_s         : std_logic;
        signal clk_dataFlag_rxgearbox_s              : std_logic;
        
        -- Uplink datapath:
        signal rst_uplinkdatapath_s                  : std_logic;
        signal uplinkUserData_s                      : std_logic_vector(229 downto 0);
        signal uplinkEcData_s                        : std_logic_vector(1 downto 0);
        signal uplinkIcData_s                        : std_logic_vector(1 downto 0);
        signal uplinkClkEn_s                         : std_logic;
        signal uplinkReady_s                         : std_logic;

        -- Error injector:
        signal downlinkErrorMaskInject_synch_s       : std_logic_vector(63 downto 0);
        signal uplinkErrorMaskInject_synch_s         : std_logic_vector(255 downto 0);
        signal downlinkFrame_from_errInj_s           : std_logic_vector(63 downto 0);
        signal downlinkFrame_from_errInj_2_s           : std_logic_vector(63 downto 0);        
        signal uplinkFrame_from_errInj_s             : std_logic_vector(255 downto 0);
        signal upLinkWord_from_errInj_s              : std_logic_vector(31 downto 0);
        
        signal skipCycleCounter 					: integer range 0 to 62;
        
begin                 --========####   Architecture Body   ####========--

    -- Downlink reset scheme:
    --      Step 1: Reset the MGT Tx (using downlinkRst_i signal)
    --      Step 2: Tx gearbox is reseted by the sta_mgtTxRdy_s signal from the MGT
    --      Step 3: Tx datapath is reseted by the sta_txGbRdy_s signal from the tx Gearbox
    rst_txgearbox_s             <= not(sta_mgtTxRdy_s);
    downlinkRst_to_datapath_s   <= not(sta_txGbRdy_s);
    
    -- Uplink reset scheme:
    --      Step 1: Reset the MGT Rx (using signal)
    --      Step 2: Pattern search is reseted until the sta_mgtRxRdy_s signal is asserted
    --      Step 3: Rx gearbox reseted until the header is locked (sta_headeLocked_s)
    --      Step 4: Rx uplink datapath until the Rx gearbox is ready (sta_rxGbRdy_s)
    rst_patternsearch_s   <= not(sta_mgtRxRdy_s);
    rst_rxgearbox_10g24_s <= not(sta_headeLocked_10g24_s);
    rst_rxgearbox_5g12_s  <= not(sta_headeLocked_5g12_s);
    rst_uplinkdatapath_s  <= not(sta_rxGbRdy_s);
    
    -- Uplink clock connection  
    uplinkClk_o     <= clk_mgtRxUsrclk_s;
    uplinkClkEn_o   <= uplinkClkEn_s;
    
    clk_mgtTxClk_o  <= clk_mgtTxUsrclk_s;
    clk_mgtRxClk_o  <= clk_mgtRxUsrclk_s;
    
    -- LpGBT FPGA    
   LpGBT_FPGA_dataPath_inst: LpGBT_FPGA_Downlink_datapath
        port map (
            -- Clocks
            donwlinkClk_i                    => donwlinkClk_i,              -- User clock is used for the encoding part (user is the master)
            downlinkClkEn_i                  => downlinkClkEn_i,            -- User enable signal is used for the encoding part
            
            downlinkRst_i                    => downlinkRst_to_datapath_s,
            
            -- Down link
            downlinkUserData_i               => downlinkUserData_i,
            downlinkEcData_i                 => downlinkEcData_i,
            downlinkIcData_i                 => downlinkIcData_i,
            
            -- Output
            downLinkFrame_o                  => downlinkFrame_from_datapath_s,
            
            -- Configuration
            downLinkBypassInterleaver_i      => downLinkBypassInterleaver_i,
            downLinkBypassFECEncoder_i       => downLinkBypassFECEncoder_i,
            downLinkBypassScrambler_i        => downLinkBypassScrambler_i,
            
            -- Status
            downlinkReady_o                  => downlinkReady_o
        );
    
    txGearbox_inst: txGearbox
        generic map(
            c_clockRatio                  => 8,
            c_inputWidth                  => 64,
            c_outputWidth                 => 32
        )
        port map(
            -- Clock and reset
            clk_inClk_i                   => donwlinkClk_i,
            clk_clkEn_i                   => downlinkClkEn_i,
            clk_outClk_i                  => clk_mgtTxUsrclk_s,
            
            rst_gearbox_i                 => rst_txgearbox_s,

            -- Data
            dat_inFrame_i                 => downlinkFrame_from_errInj_2_s, --downlinkFrame_from_errInj_s,
            dat_outFrame_o                => downLinkFrame_to_mgt_s,
            
            -- Status
            sta_gbRdy_o                   => sta_txGbRdy_s
        );
    
    rxGearbox_10g24_inst: rxGearbox
        generic map (
            c_clockRatio                  => 8,
            c_inputWidth                  => 32,
            c_outputWidth                 => 256,
            c_counterInitValue            => 3
        )
        port map (
            -- Clock and reset
            clk_inClk_i                   => clk_mgtRxUsrclk_s,
            clk_clkEn_i                   => sta_headerFlag_10g24_s,
            clk_dataFlag_o                => clk_dataFlag_rxgearbox_10g24_s,
            
            rst_gearbox_i                 => rst_rxgearbox_10g24_s,

            -- Data
            dat_inFrame_i                 => upLinkFrame_from_mgt_s,
            dat_outFrame_o                => uplinkFrame_from_10g24_rxgb_s,
            
            -- Status
            sta_gbRdy_o                   => sta_rxGbRdy_10g24_s
        );
        
    rxGearbox_5g12_inst: rxGearbox
        generic map (
            c_clockRatio                  => 8,
            c_inputWidth                  => 32,
            c_outputWidth                 => 128,
            c_counterInitValue            => 3
        )
        port map (
            -- Clock and reset
            clk_inClk_i                   => clk_mgtRxUsrclk_s,
            clk_clkEn_i                   => sta_headerFlag_5g12_s,
            clk_dataFlag_o                => clk_dataFlag_rxgearbox_5g12_s,
            
            rst_gearbox_i                 => rst_rxgearbox_5g12_s,

            -- Data
            dat_inFrame_i                 => upLinkFrame_from_mgt_s,
            dat_outFrame_o                => uplinkFrame_from_5g12_rxgb_s,
            
            -- Status
            sta_gbRdy_o                   => sta_rxGbRdy_5g12_s
        );
    
    clk_dataFlag_rxgearbox_s   <= clk_dataFlag_rxgearbox_10g24_s when uplinkSelectDataRate_i = '1' else clk_dataFlag_rxgearbox_5g12_s;
    sta_rxGbRdy_s              <= sta_rxGbRdy_10g24_s when uplinkSelectDataRate_i = '1' else sta_rxGbRdy_5g12_s;
    
    uplinkFrame_from_rxgb_s    <= uplinkFrame_from_10g24_rxgb_s when uplinkSelectDataRate_i = '1' else
                                  uplinkFrame_from_5g12_rxgb_s;
                    
    
    -- Uplink decoder
    LpGBT_FPGA_Uplink_datapath_inst: LpGBT_FPGA_Uplink_datapath
       generic map(
            DATARATE                        => DYNAMIC,
            FEC                             => DYNAMIC
       )
       port map (
            -- Clock and reset
            uplinkClk_i                     => clk_mgtRxUsrclk_s,
            uplinkClkInEn_i                 => clk_dataFlag_rxgearbox_s,
            uplinkClkOutEn_o                => uplinkClkEn_s,
                        
            uplinkRst_i                     => rst_uplinkdatapath_s,

            -- Input
            uplinkFrame_i                   => uplinkFrame_from_errInj_s,

            -- Data
            uplinkUserData_o                => uplinkUserData_s,
            uplinkEcData_o                  => uplinkEcData_s,
            uplinkIcData_o                  => uplinkIcData_s,

            -- Control
            uplinkSelectDataRate_i          => uplinkSelectDataRate_i,
            uplinkSelectFEC_i               => uplinkSelectFEC_i,
            uplinkBypassInterleaver_i       => uplinkBypassInterleaver_i,
            uplinkBypassFECEncoder_i        => uplinkBypassFECEncoder_i,
            uplinkBypassScrambler_i         => uplinkBypassScrambler_i,
            
            uplinkReady_o                   => uplinkReady_s
       );
    
    uplinkReady_o     <= uplinkReady_s;   
    uplinkUserData_o  <= uplinkUserData_s;
    uplinkEcData_o    <= uplinkEcData_s;
    uplinkIcData_o    <= uplinkIcData_s;
    
    -- MGT
    mgt_inst: mgtEmul_top
       port map(
            -- Reset
            rst_txRst_i                    => downlinkRst_i,
            rst_rxRst_i                    => uplinkRst_i,
            
            -- Clocks
            clk_mgtSerialClk_i             => clk_mgtSerialClk_i,
            
            clk_mgtTxUsrclk_o              => clk_mgtTxUsrclk_s,
            clk_mgtRxUsrclk_o              => clk_mgtRxUsrclk_s,
            
            -- PCS Data
            data_txword_i                  => downLinkFrame_to_mgt_s,
            data_rxword_o                  => upLinkFrame_from_mgt_s,
            
            -- Serial lane
            ser_tx_o                       => downlinkSerial_o,
            ser_rx_i                       => uplinkSerial_i,
            
            sta_mgtTxRdy_o                 => sta_mgtTxRdy_s,
            sta_mgtRxRdy_o                 => sta_mgtRxRdy_s,
        
            -- Control
            ctr_clkSlip_i                  => ctr_clkSlip_s,
            
            -- Config
            rxPMAInitVal_i                 => rxPMAInitVal_i
       ); 

    -- Pattern aligner
    mgt_framealigner_10g24_inst: mgt_framealigner
        GENERIC map (
            c_wordRatio                      => 8,
            c_headerPattern                  => "01",
            c_wordSize                       => 32,
            c_allowedFalseHeader             => 32,
            c_allowedFalseHeaderOverN        => 40,
            c_requiredTrueHeader             => 30,
            c_bitslip_mindly                 => 1   -- No need to wait for simulation
        )
        PORT map (     
            -- Clock(s)
            clk_pcsRx_i                      => clk_mgtRxUsrclk_s,
            clk_freeRunningClk_i             => '0',                  -- Not used: rst on even is not enabled
            
            -- Reset(s)
            rst_pattsearch_i                 => rst_patternsearch_s,
            rst_mgtctrler_i                  => '0',                  -- Not used: rst on even is not enabled
            rst_rstoneven_o                  => open,                 -- Not used: rst on even is not enabled
            
            -- Control
            cmd_bitslipCtrl_o                => ctr_clkSlip_10g24_s,
            cmd_rstonevenoroddsel_i          => '0',                  -- Not used: rst on even is not enabled
            
            -- Status
            sta_headerLocked_o               => sta_headeLocked_10g24_s,
            sta_headerFlag_o                 => sta_headerFlag_10g24_s,

            -- Data
            dat_word_i                       => dat_upLinkWord_toPattSrch_10g24_s
       );

    mgt_framealigner_5g12_inst: mgt_framealigner
        GENERIC map (
            c_wordRatio                      => 8,
            c_headerPattern                  => "0011",
            c_wordSize                       => 32,
            c_allowedFalseHeader             => 32,
            c_allowedFalseHeaderOverN        => 40,
            c_requiredTrueHeader             => 30,
            c_bitslip_mindly                 => 40   -- No need to wait for simulation
        )
        PORT map (     
            -- Clock(s)
            clk_pcsRx_i                      => clk_mgtRxUsrclk_s,
            clk_freeRunningClk_i             => '0',                  -- Not used: rst on even is not enabled
            
            -- Reset(s)
            rst_pattsearch_i                 => rst_patternsearch_s,
            rst_mgtctrler_i                  => '0',                  -- Not used: rst on even is not enabled
            rst_rstoneven_o                  => open,                 -- Not used: rst on even is not enabled
            
            -- Control
            cmd_bitslipCtrl_o                => ctr_clkSlip_5g12_s,
            cmd_rstonevenoroddsel_i          => '0',                  -- Not used: rst on even is not enabled
            
            -- Status
            sta_headerLocked_o               => sta_headeLocked_5g12_s,
            sta_headerFlag_o                 => sta_headerFlag_5g12_s,

            -- Data
            dat_word_i                       => dat_upLinkWord_toPattSrch_5g12_s
       );

    dat_upLinkWord_toPattSrch_10g24_s <= upLinkWord_from_errInj_s(1 downto 0);
    dat_upLinkWord_toPattSrch_5g12_s <= upLinkWord_from_errInj_s(3 downto 0);

    ctr_clkSlip_s <= ctr_clkSlip_10g24_s when uplinkSelectDataRate_i = '1' else
                     ctr_clkSlip_5g12_s;
                     
    sta_headeLocked_s <= sta_headeLocked_10g24_s when uplinkSelectDataRate_i = '1' else
                         sta_headeLocked_5g12_s;
                     
    sta_headerFlag_s  <= sta_headerFlag_10g24_s when uplinkSelectDataRate_i = '1' else
                         sta_headerFlag_5g12_s;
                         
    -- Serial bit flip injector (when c_enableErrInj <= '1')
    serialErrInj_en_gen: if c_enableErrInj = '1' generate
    
        downErrMaskSynch_proc: process(donwlinkClk_i, downlinkRst_i)
        begin        
            if downlinkRst_i = '1' then
                downlinkErrorMaskInject_synch_s <= (others => '0');
                
            elsif rising_edge(donwlinkClk_i) then
                if downlinkClkEn_i = '1' then
                    downlinkErrorMaskInject_synch_s <= downlinkErrorMaskInject_i;  
                end if;
            end if;            
        end process;
        
        upErrMaskSynch_proc: process(clk_mgtRxUsrclk_s, uplinkRst_i)
        begin        
            if uplinkRst_i = '1' then
                uplinkErrorMaskInject_synch_s   <= (others => '0');
            
            elsif rising_edge(clk_mgtRxUsrclk_s) then
                if uplinkClkEn_s = '1' then
                    uplinkErrorMaskInject_synch_s   <= uplinkErrorMaskInject_i;
                end if;
            end if;            
        end process;
        
        -- Downlink error injector (except header)
        downlinkErrInj_gen: for i in 0 to 56 generate    
            downlinkFrame_from_errInj_s(i)  <= not(downlinkFrame_from_datapath_s(i)) when downlinkErrorMaskInject_synch_s(i) = '1' else
                                               downlinkFrame_from_datapath_s(i);
        end generate;
        
        downlinkFrame_from_errInj_s(57)  <= not(downlinkFrame_from_datapath_s(57)) when downlink_forceHeaderErr_i = '1' or downlinkErrorMaskInject_synch_s(57) = '1'  else downlinkFrame_from_datapath_s(57);
        downlinkFrame_from_errInj_s(59)  <= not(downlinkFrame_from_datapath_s(59)) when downlink_forceHeaderErr_i = '1' or downlinkErrorMaskInject_synch_s(59) = '1'  else downlinkFrame_from_datapath_s(59);
        downlinkFrame_from_errInj_s(61)  <= not(downlinkFrame_from_datapath_s(61)) when downlink_forceHeaderErr_i = '1' or downlinkErrorMaskInject_synch_s(61) = '1'  else downlinkFrame_from_datapath_s(61);
        downlinkFrame_from_errInj_s(63)  <= not(downlinkFrame_from_datapath_s(63)) when downlink_forceHeaderErr_i = '1' or downlinkErrorMaskInject_synch_s(63) = '1'  else downlinkFrame_from_datapath_s(63);
        
        downlinkFrame_from_errInj_s(58)  <= not(downlinkFrame_from_datapath_s(58)) when downlinkErrorMaskInject_synch_s(58) = '1' else
                                               downlinkFrame_from_datapath_s(58);
        downlinkFrame_from_errInj_s(60)  <= not(downlinkFrame_from_datapath_s(60)) when downlinkErrorMaskInject_synch_s(60) = '1' else
                                               downlinkFrame_from_datapath_s(60);
        downlinkFrame_from_errInj_s(62)  <= not(downlinkFrame_from_datapath_s(62)) when downlinkErrorMaskInject_synch_s(62) = '1' else
                                               downlinkFrame_from_datapath_s(62);
                                               
        --downlinkFrameDiffChecker_s  <= downlinkFrame_from_datapath_s xor downlinkFrame_from_errInj_s;
        
        
        -- downlink skipcycle
        downlinkSkipCycle_proc : process(donwlinkClk_i, downlinkRst_i)
        	begin        	
            if downlinkRst_i = '1' then
                skipCycleCounter <= 0;
                
            elsif rising_edge(donwlinkClk_i) then
                if downlink_skipCycle(0) = '1' then
                    if downlink_skipCycle(1) = '1' then skipCycleCounter <= skipCycleCounter + 1;   end if;
                    if downlink_skipCycle(1) = '0' then skipCycleCounter <= skipCycleCounter - 1;   end if;                    
                end if;
            end if;         
        end process;
        
        
		downlinkFrame_from_errInj_2_s <= downlinkFrame_from_errInj_s(63 downto 0) 									when skipCycleCounter = 0 else
										 downlinkFrame_from_errInj_s(62 downto 0) & downlinkFrame_from_errInj_s(63) when skipCycleCounter = 1 else		
										 downlinkFrame_from_errInj_s(0) & downlinkFrame_from_errInj_s(63 downto 1) 	when skipCycleCounter = 62 else
										 downlinkFrame_from_errInj_s(62-skipCycleCounter downto 0) & downlinkFrame_from_errInj_s(63 downto 63-skipCycleCounter);										 
        
        -- Uplink error injector 
        uplinkErrInj_gen: for i in 0 to 255 generate        
            uplinkFrame_from_errInj_s(i)     <= not(uplinkFrame_from_rxgb_s(i)) when uplinkErrorMaskInject_synch_s(i) = '1' else
                                                uplinkFrame_from_rxgb_s(i);                                          
        end generate;
        
        -- Header has already been checked. Therefore, there is no way to fake it after the Rx gearbox.
        -- However, modifying bits 0 and 1 from the MGT can emulate a wrong header.
        upLinkWord_from_errInj_s(0)     <= upLinkFrame_from_mgt_s(0) when uplink_forceHeaderErr_i = '0' else
                                         '0';
        upLinkWord_from_errInj_s(1)     <= upLinkFrame_from_mgt_s(1) when uplink_forceHeaderErr_i = '0' else
                                         '0';
        upLinkWord_from_errInj_s(2)     <= upLinkFrame_from_mgt_s(2) when uplink_forceHeaderErr_i = '0' else
                                         '0';
        upLinkWord_from_errInj_s(3)     <= upLinkFrame_from_mgt_s(3) when uplink_forceHeaderErr_i = '0' else
                                         '0';
        
        upLinkWord_from_errInj_s(31 downto 4) <= upLinkFrame_from_mgt_s(31 downto 4);
        --uplinkFrameDiffChecker_s    <= uplinkFrame_from_rxgb_s xor uplinkFrame_from_errInj_s;
        
    end generate;

    serialErrInj_dis_gen: if c_enableErrInj = '0' generate
        uplinkFrame_from_errInj_s    <= uplinkFrame_from_rxgb_s;
        downlinkFrame_from_errInj_2_s  <= downlinkFrame_from_datapath_s;
        upLinkWord_from_errInj_s     <= upLinkFrame_from_mgt_s;
    end generate;
    
end behavioral;
--=================================================================================================--
--#################################################################################################--
--=================================================================================================--
