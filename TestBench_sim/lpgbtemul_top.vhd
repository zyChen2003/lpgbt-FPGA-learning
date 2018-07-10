-- IEEE VHDL standard library:
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.lpgbtfpga_package.all;
--=================================================================================================--
--#######################################   Entity   ##############################################--
--=================================================================================================--

entity lpgbtemul_top is
    port(    
        -- Clock
        clk_serial_i                     : in  std_logic;
        clk_40MHz_i                      : in  std_logic;
        
        rst_downlink_i                   : in  std_logic;
        rst_uplink_i                     : in  std_logic;
        
        -- DownLink
        downlinkClk_o                    : out std_logic;
        downlinkClkEn_o                  : out std_logic;
        
        dat_downLinkSerial_i             : in  std_logic;
        
        downLinkDataGroup0               : out std_logic_vector(15 downto 0);
        downLinkDataGroup1               : out std_logic_vector(15 downto 0);
        downLinkDataEc                   : out std_logic_vector(1 downto 0);
        downLinkDataIc                   : out std_logic_vector(1 downto 0);
        
        downLinkBypassDeinterleaver      : in  std_logic;
        downLinkBypassFECDecoder         : in  std_logic;
        downLinkBypassDescsrambler       : in  std_logic;
        
        enableFECErrCounter              : in  std_logic;
        fecCorrectionCount               : out std_logic_vector(15 downto 0);

        downlinkRdy_o                    : out std_logic;
        
        -- uplink data
        dat_upLinkSerial_o               : out std_logic;
        
        uplinkClk_o                      : out std_logic;
        
        upLinkData0                      : in  std_logic_vector(31 downto 0);
        upLinkData1                      : in  std_logic_vector(31 downto 0);
        upLinkData2                      : in  std_logic_vector(31 downto 0);
        upLinkData3                      : in  std_logic_vector(31 downto 0);
        upLinkData4                      : in  std_logic_vector(31 downto 0);
        upLinkData5                      : in  std_logic_vector(31 downto 0);
        upLinkData6                      : in  std_logic_vector(31 downto 0);
        upLinkDataIC                     : in  std_logic_vector(1 downto 0);
        upLinkDataEC                     : in  std_logic_vector(1 downto 0);

        uplinkRdy_o                      : out std_logic;

        -- Uplink controll signals
        upLinkScramblerBypass            : in  std_logic;
        upLinkScramblerReset             : in  std_logic;
        upLinkFecBypass                  : in  std_logic;
        upLinkInterleaverBypass          : in  std_logic;
        fecMode                          : in  std_logic;
        txDataRate                       : in  std_logic
    );
end lpgbtemul_top;

--=================================================================================================--
--####################################   Architecture   ###########################################-- 
--=================================================================================================--

architecture behabioral of lpgbtemul_top is
    
    signal dat_downLinkWord_fromMgt_s        : std_logic_vector(31 downto 0);
    signal sta_mgtRxRdy_s                    : std_logic;
    
    signal rst_pattsearch_s                  : std_logic;
    signal ctr_clkSlip_s                     : std_logic;
    signal sta_headeLocked_s                 : std_logic;
    signal sta_headerFlag_s                  : std_logic;
    
    signal sta_rxgbxRdy_s                    : std_logic;
    
    signal rstn_datapath_s                   : std_logic;
    signal rst_datapath_s                    : std_logic;
    
    signal dat_downLinkWord_fromGb_s         : std_logic_vector(255 downto 0);
    signal dat_downLinkWord_fromGbInv_s      : std_logic_vector(63 downto 0);
    signal dat_downLinkWord_toPattSrch_s     : std_logic_vector(15 downto 0);
    
    signal clk_mgtTxUsrclk_s                 : std_logic;
    signal clk_mgtRxUsrclk_s                 : std_logic;
    
    signal downlinkRdy_s0                    : std_logic;
    signal sta_mgtTxRdy_s                    : std_logic;
    
    signal sta_txGbRdy_s                     : std_logic;
    
    signal dat_upLinkWord_fromLpGBT_s        : std_logic_vector(255 downto 0);
    signal dat_upLinkWord_toGb_s             : std_logic_vector(255 downto 0);
    signal dat_upLinkWord_fromGb_s           : std_logic_vector(31 downto 0);
    
    signal rst_uplinkGb_s                    : std_logic;
    signal rst_uplinkMgt_s                   : std_logic;
    
    COMPONENT LpGBT_Model_dataPath
       PORT (
            -- Clock
            clk40M                           : in  std_logic;
            downLinkDataPathEnable           : in  std_logic;
            upLinkDataPathEnable             : in  std_logic;
            
            -- DownLink           
            downLinkFrame                    : in  std_logic_vector(63 downto 0);
            
            downLinkDataGroup0               : out std_logic_vector(15 downto 0);
            downLinkDataGroup1               : out std_logic_vector(15 downto 0);
            downLinkDataEc                   : out std_logic_vector(1 downto 0);
            downLinkDataIc                   : out std_logic_vector(1 downto 0);
            downLinkHeader                   : out std_logic_vector(3 downto 0);
            
            downLinkBypassDeinterleaver      : in  std_logic;
            downLinkBypassFECDecoder         : in  std_logic;
            downLinkBypassDescsrambler       : in  std_logic;
            
            enableFECErrCounter              : in  std_logic;
            fecCorrectionCount               : out std_logic_vector(15 downto 0);
            
            -- uplink data
            upLinkData0                      : in  std_logic_vector(31 downto 0);
            upLinkData1                      : in  std_logic_vector(31 downto 0);
            upLinkData2                      : in  std_logic_vector(31 downto 0);
            upLinkData3                      : in  std_logic_vector(31 downto 0);
            upLinkData4                      : in  std_logic_vector(31 downto 0);
            upLinkData5                      : in  std_logic_vector(31 downto 0);
            upLinkData6                      : in  std_logic_vector(31 downto 0);
            upLinkDataIC                     : in  std_logic_vector(1 downto 0);
            upLinkDataEC                     : in  std_logic_vector(1 downto 0);

            -- Uplink controll signals
            upLinkScramblerBypass            : in  std_logic;
            upLinkScramblerReset             : in  std_logic;
            upLinkFecBypass                  : in  std_logic;
            upLinkInterleaverBypass          : in  std_logic;
            fecMode                          : in  std_logic;
            txDataRate                       : in  std_logic;

            -- Uplink output data
            upLinkFrame                      : out std_logic_vector(255 downto 0)
       );   
    END COMPONENT;
    
    COMPONENT mgtEmul_top
       port (
            -- Reset
            rst_txRst_i                    : in  std_logic;
            rst_rxRst_i                    : in  std_logic;
            
            -- Clocks
            clk_mgtSerialClk_i             : in  std_logic;  -- 5.12GHz
            clk_mgtTxUsrclk_o              : out std_logic;  -- 320MHz
            clk_mgtRxUsrclk_o              : out std_logic;  -- 320MHz
            
            -- PCS Data
            data_txword_i                  : in  std_logic_vector(31 downto 0);
            data_rxword_o                  : out std_logic_vector(31 downto 0);
            
            -- Serial lane
            ser_tx_o                       : out std_logic;
            ser_rx_i                       : in  std_logic;
            
            -- Status
            sta_mgtTxRdy_o                 : out std_logic;
            sta_mgtRxRdy_o                 : out std_logic;
            
            -- Control
            ctr_clkSlip_i                  : in  std_logic;
            
            -- Config
            rxPMAInitVal_i                 : in  integer range 0 to 256  -- Shall be random value set by a TCL script to make the startup time random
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
            c_outputWidth                 : integer
        );
        port (
            -- Clock and reset
            clk_inClk_i                   : in  std_logic;
            clk_clkEn_i                   : in  std_logic;
            
            rst_gearbox_i                 : in  std_logic;

            -- Data
            dat_inFrame_i                 : in  std_logic_vector((c_inputWidth-1) downto 0);
            dat_outFrame_o                : out std_logic_vector((c_inputWidth*c_clockRatio)-1 downto 0);
            
            -- Status
            sta_gbRdy_o                   : out std_logic    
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
begin                 --========####   Architecture Body   ####========-- 

    rst_pattsearch_s            <= not(sta_mgtRxRdy_s);
    rstn_datapath_s             <= sta_rxgbxRdy_s;
    rst_datapath_s              <= not(sta_headeLocked_s);
    
    rst_uplinkGb_s              <= rst_uplink_i or not(sta_mgtTxRdy_s);
    rst_uplinkMgt_s             <= not(sta_headeLocked_s);
    
    uplinkRdy_o                 <= sta_mgtTxRdy_s;
    
    --Rdy process (delay from 1 clock)
    process(rstn_datapath_s, clk_mgtRxUsrclk_s)
    begin
        if rstn_datapath_s = '0' then
            downlinkRdy_o <= '0';
            downlinkRdy_s0 <= '0';
        elsif rising_edge(clk_mgtRxUsrclk_s) then
            if sta_headerFlag_s = '1' then
                downlinkRdy_s0 <= '1';
                downlinkRdy_o  <= downlinkRdy_s0;
            end if;
        end if;    
    end process;
    
    -- MGT
    mgt_inst: mgtEmul_top
       port map(
            -- Reset
            rst_txRst_i                    => rst_uplinkMgt_s,
            rst_rxRst_i                    => rst_downlink_i,
            
            -- Clocks
            clk_mgtSerialClk_i             => clk_serial_i,
            
            clk_mgtTxUsrclk_o              => clk_mgtTxUsrclk_s,
            clk_mgtRxUsrclk_o              => clk_mgtRxUsrclk_s,
            
            -- PCS Data
            data_txword_i                  => dat_upLinkWord_fromGb_s,
            data_rxword_o                  => dat_downLinkWord_fromMgt_s,
            
            -- Serial lane
            ser_tx_o                       => dat_upLinkSerial_o,
            ser_rx_i                       => dat_downLinkSerial_i,
            
            sta_mgtTxRdy_o                 => sta_mgtTxRdy_s,
            sta_mgtRxRdy_o                 => sta_mgtRxRdy_s,
        
            -- Control
            ctr_clkSlip_i                  => ctr_clkSlip_s,
            
            -- Config
            rxPMAInitVal_i                 => 0
       );
    
    -- Pattern aligner
    mgt_framealigner_inst: mgt_framealigner
        GENERIC map (
            c_wordRatio                      => 8,
            c_headerPattern                  => x"F00F",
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
            rst_pattsearch_i                 => rst_pattsearch_s,
            rst_mgtctrler_i                  => '0',                  -- Not used: rst on even is not enabled
            rst_rstoneven_o                  => open,                 -- Not used: rst on even is not enabled
            
            -- Control
            cmd_bitslipCtrl_o                => ctr_clkSlip_s,
            cmd_rstonevenoroddsel_i          => '0',                  -- Not used: rst on even is not enabled
            
            -- Status
            sta_headerLocked_o               => sta_headeLocked_s,
            sta_headerFlag_o                 => sta_headerFlag_s,

            -- Data
            dat_word_i                       => dat_downLinkWord_toPattSrch_s
       );
       
            
    dat_downLinkWord_toPattSrch_s <= dat_downLinkWord_fromMgt_s(24) & dat_downLinkWord_fromMgt_s(25) & dat_downLinkWord_fromMgt_s(26) & dat_downLinkWord_fromMgt_s(27) & 
                                     dat_downLinkWord_fromMgt_s(16) & dat_downLinkWord_fromMgt_s(17) & dat_downLinkWord_fromMgt_s(18) & dat_downLinkWord_fromMgt_s(19) & 
                                     dat_downLinkWord_fromMgt_s(8) & dat_downLinkWord_fromMgt_s(9) & dat_downLinkWord_fromMgt_s(10) & dat_downLinkWord_fromMgt_s(11) & 
                                     dat_downLinkWord_fromMgt_s(3) & dat_downLinkWord_fromMgt_s(2) & dat_downLinkWord_fromMgt_s(1) & dat_downLinkWord_fromMgt_s(0);
    
    -- Downlink gearbox
    rxGearbox_inst: rxGearbox
        generic map(
            c_clockRatio                  => 8,
            c_inputWidth                  => 32,
            c_outputWidth                 => 64
        )
        port map(
            -- Clock and reset
            clk_inClk_i                   => clk_mgtRxUsrclk_s,
            clk_clkEn_i                   => sta_headerFlag_s,
            
            rst_gearbox_i                 => rst_datapath_s,

            -- Data
            dat_inFrame_i                 => dat_downLinkWord_fromMgt_s,
            dat_outFrame_o                => dat_downLinkWord_fromGb_s,
            
            -- Status
            sta_gbRdy_o                   => sta_rxgbxRdy_s
        );
    
    -- Uplink gearbox
    txGearbox_inst: txGearbox
        generic map (
            c_clockRatio                  => 8,
            c_inputWidth                  => 256,
            c_outputWidth                 => 32
        )
        port map (
            -- Clock and reset
            clk_inClk_i                   => sta_headerFlag_s,
            clk_clkEn_i                   => '1',
            clk_outClk_i                  => clk_mgtTxUsrclk_s,
            
            rst_gearbox_i                 => rst_uplinkGb_s,

            -- Data
            dat_inFrame_i                 => dat_upLinkWord_toGb_s,
            dat_outFrame_o                => dat_upLinkWord_fromGb_s,
            
            -- Status
            sta_gbRdy_o                   => sta_txGbRdy_s
        );
    
    uplinkClk_o     <= sta_headerFlag_s;
    downlinkClk_o   <= clk_mgtRxUsrclk_s;
    downlinkClkEn_o <= sta_headerFlag_s;
    
    -- LpGBT Model
    LpGBT_Model_dataPath_inst: LpGBT_Model_dataPath
        port map (
            -- Clock
            clk40M                          => sta_headerFlag_s,--clk_40MHz_i,
            downLinkDataPathEnable          => rstn_datapath_s,
            upLinkDataPathEnable            => sta_txGbRdy_s,
            
            -- DownLink
            downLinkFrame                   => dat_downLinkWord_fromGb_s(63 downto 0),
            
            downLinkDataGroup0              => downLinkDataGroup0,
            downLinkDataGroup1              => downLinkDataGroup1,
            downLinkDataEc                  => downLinkDataEc,
            downLinkDataIc                  => downLinkDataIc,
            downLinkHeader                  => open,
            
            downLinkBypassDeinterleaver     => downLinkBypassDeinterleaver,
            downLinkBypassFECDecoder        => downLinkBypassFECDecoder,
            downLinkBypassDescsrambler      => downLinkBypassDescsrambler,
            
            enableFECErrCounter             => enableFECErrCounter,
            fecCorrectionCount              => fecCorrectionCount,
            
            upLinkData0                     => upLinkData0,
            upLinkData1                     => upLinkData1,
            upLinkData2                     => upLinkData2,
            upLinkData3                     => upLinkData3,
            upLinkData4                     => upLinkData4,
            upLinkData5                     => upLinkData5,
            upLinkData6                     => upLinkData6,
            upLinkDataIC                    => upLinkDataIC,
            upLinkDataEC                    => upLinkDataEC,

            -- Uplink controll signals
            upLinkScramblerBypass           => upLinkScramblerBypass,
            upLinkScramblerReset            => rst_datapath_s,
            upLinkFecBypass                 => upLinkFecBypass,
            upLinkInterleaverBypass         => upLinkInterleaverBypass,
            fecMode                         => fecMode,
            txDataRate                      => txDataRate,

            -- Uplink output data
            upLinkFrame                     => dat_upLinkWord_fromLpGBT_s
        );
    
    -- Uplink oversampler
    oversampler_gen: for i in 0 to 127 generate
        oversampler_ph_gen: for j in 0 to 1 generate
            dat_upLinkWord_toGb_s((i*2)+j)  <= dat_upLinkWord_fromLpGBT_s(i) when txDataRate = '0' else
                                               dat_upLinkWord_fromLpGBT_s((i*2)+j);
        end generate;
    end generate;
    
end behabioral;
--=================================================================================================--
--#################################################################################################--
--=================================================================================================--