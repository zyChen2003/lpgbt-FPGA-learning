-- IEEE VHDL standard library:
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.lpgbtfpga_package.all;
--=================================================================================================--
--#######################################   Entity   ##############################################--
--=================================================================================================--

entity top_tb is   
end top_tb;

--=================================================================================================--
--####################################   Architecture   ###########################################-- 
--=================================================================================================--

architecture behabioral of top_tb is

    -- Components declaration
    COMPONENT lpgbtFpga_top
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
            
            clk_mgtTxClk_o                   : out std_logic;
            clk_mgtRxClk_o                   : out std_logic;

            downlinkSerial_o                 : out std_logic;                       --! Tx serial lane
            uplinkSerial_i                   : in  std_logic;                       --! Rx serial lane
            
            rxPMAInitVal_i                   : in  std_logic_vector(7 downto 0); --in  integer range 0 to 256;          --! Start-up time emulation (random value set by the TCL script)

            -- Test feature
			downlink_skipCycle				 : in  std_logic_vector(1 downto 0);
            downlink_forceHeaderErr_i        : in  std_logic;                       --! Force wrong header (downlink)
            downlinkErrorMaskInject_i        : in  std_logic_vector(63 downto 0);   --! Force bit flip (downlink - serial)
            uplink_forceHeaderErr_i          : in  std_logic;                       --! Force wrong header (uplink)
            uplinkErrorMaskInject_i          : in  std_logic_vector(255 downto 0)   --! Force bit flip (uplink - serial)
            
        ); 
    END COMPONENT;
    
    COMPONENT lpgbtemul_top
        port(    
            -- Resets
            rst_downlink_i                   : in  std_logic;
            rst_uplink_i                     : in  std_logic;
            
            -- DownLink
            downlinkClk_o                    : out std_logic;
            downlinkClkEn_o                  : out std_logic;
                    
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
            uplinkClk_o                      : out std_logic;
            uplinkClkEn_i                    : in  std_logic;
            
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
            
            -- MGT
            clk_serial_i                     : in  std_logic;
            
            dat_downLinkSerial_i             : in  std_logic;
            dat_upLinkSerial_o               : out std_logic;

            mgt_rdy_o                        : out std_logic;
            
            -- Uplink controll signals
            upLinkScramblerBypass            : in  std_logic;
            upLinkScramblerReset             : in  std_logic;
            upLinkFecBypass                  : in  std_logic;
            upLinkInterleaverBypass          : in  std_logic;
            fecMode                          : in  std_logic;
            txDataRate                       : in  std_logic
        );
    END COMPONENT;
    
    COMPONENT clockemul_top
       PORT (
            -- Clocks
            clk_40MHz_o                      : out std_logic;

            -- MGT                           
            clk_mgtSerial_o                  : out std_logic
       );   
    END COMPONENT;
    
    COMPONENT datarouter_top
       port (        
            uplinkSelectDataRate_i           : in  std_logic;      -- '0': 5.12Gbps / '1': 10.24Gbps
            uplinkSelectFEC_i                : in  std_logic;      -- '0': FEC5 / '1': FEC12
            
            upLinkData0                      : in  std_logic_vector(31 downto 0);
            upLinkData1                      : in  std_logic_vector(31 downto 0);
            upLinkData2                      : in  std_logic_vector(31 downto 0);
            upLinkData3                      : in  std_logic_vector(31 downto 0);
            upLinkData4                      : in  std_logic_vector(31 downto 0);
            upLinkData5                      : in  std_logic_vector(31 downto 0);
            upLinkData6                      : in  std_logic_vector(31 downto 0);
            
            upLinkData                       : out std_logic_vector(229 downto 0)
       );
    END COMPONENT;
    
    COMPONENT uplinkstimulis_top
       port (
            uplink_txrdy_i                   : in  std_logic;
            uplink_rxrdy_i                   : in  std_logic;
            
            uplink_txclock_i                 : in  std_logic;
            uplink_txen_i                    : in  std_logic;
            uplink_rxclock_i                 : in  std_logic;
            uplink_rxen_i                    : in  std_logic;
            
            uplinkSelectDataRate_i           : in  std_logic;      -- '0': 5.12Gbps / '1': 10.24Gbps
            uplinkSelectFEC_i                : in  std_logic;      -- '0': FEC5 / '1': FEC12
            upLinkDataSel_i                  : in  std_logic;
            
            upLinkData0                      : out std_logic_vector(31 downto 0);
            upLinkData1                      : out std_logic_vector(31 downto 0);
            upLinkData2                      : out std_logic_vector(31 downto 0);
            upLinkData3                      : out std_logic_vector(31 downto 0);
            upLinkData4                      : out std_logic_vector(31 downto 0);
            upLinkData5                      : out std_logic_vector(31 downto 0);
            upLinkData6                      : out std_logic_vector(31 downto 0);
            
            upLinkData                       : in  std_logic_vector(229 downto 0);
        
            uplink_error_o                   : out std_logic
       );   
    END COMPONENT;
    
    COMPONENT downlinkstimulis_top
       port (
            downlink_txrdy_i                 : in  std_logic;
            downlink_rxrdy_i                 : in  std_logic;
            
            downlink_txclock_i               : in  std_logic;
            downlink_txen_i                  : in  std_logic;
            downlink_rxclock_i               : in  std_logic;
            downlink_rxen_i                  : in  std_logic;
            
            downlinkData_o                   : out std_logic_vector(31 downto 0);
            downlinkData_i                   : in  std_logic_vector(31 downto 0);
            
            downlink_txFlag_o                : out std_logic;
            downlink_rxFlag_o                : out std_logic;
            
            downlink_error_o                 : out std_logic
       );   
    END COMPONENT;
    
    -- Signals:
    
        -- Config
        signal uplinkSelectDataRate_s             : std_logic := '0';
        signal uplinkSelectFEC_s                  : std_logic := '0';
        
        -- Clocks:
        signal clk_40MHz_s                        : std_logic;
        signal clk_mgtSerial_s                    : std_logic;

        -- LpGBT-FPGA                             
        signal lpgbtfpga_downlinkrst_s            : std_logic := '1';
        signal lpgbtfpga_downlinkrdy_s            : std_logic;
        signal lpgbtfpga_uplinkrst_s              : std_logic;
        signal lpgbtfpga_uplinkrdy_s              : std_logic;

        signal rxPMAInitVal_s                     : std_logic_vector(7 downto 0);
        
        signal lpgbtfpga_downlinkUserData_s       : std_logic_vector(31 downto 0);
        signal lpgbtfpga_downlinkEcData_s         : std_logic_vector(1 downto 0);
        signal lpgbtfpga_downlinkIcData_s         : std_logic_vector(1 downto 0);
        
        signal lpgbtfpga_uplinkUserData_s         : std_logic_vector(229 downto 0);
        signal lpgbtfpga_uplinkEcData_s           : std_logic_vector(1 downto 0);
        signal lpgbtfpga_uplinkIcData_s           : std_logic_vector(1 downto 0);
        
        signal lpgbtfpga_mgttxclk_s               : std_logic;
        signal lpgbtfgpa_txclken_s                : std_logic;
        
        signal lpgbtfpga_uplinkclk_s              : std_logic;
        signal lpgbtfpga_uplinkclken_s            : std_logic;
        
        signal uplinkErrorMaskInject_s            : std_logic_vector(255 downto 0) := (others => '0');
        signal downlinkErrorMaskInject_s          : std_logic_vector(63 downto 0)  := (others => '0');
        signal downlink_forceHeaderErr_s          : std_logic := '0';
        signal uplink_forceHeaderErr_s            : std_logic := '0';
        
        -- LpGBT-Emul
        signal lpgbtemul_uplinkrst_s              : std_logic := '1';
        signal lpgbtemul_uplinkrdy_s              : std_logic;
        signal lpgbtemul_downlinkrst_s            : std_logic;
        signal lpgbtemul_downlinkrdy_s            : std_logic;
        signal lpgbtemul_mgtRdy_s                 : std_logic;
        
        signal lpgbtemul_downlinkUserData_s       : std_logic_vector(31 downto 0);
        signal lpgbtemul_downlinkUserData_g0_s    : std_logic_vector(15 downto 0);
        signal lpgbtemul_downlinkUserData_g1_s    : std_logic_vector(15 downto 0);
        signal lpgbtemul_downlinkEcData_s         : std_logic_vector(1 downto 0);
        signal lpgbtemul_downlinkIcData_s         : std_logic_vector(1 downto 0);

        signal lpgbtemul_downlinkclk_s            : std_logic;
        signal lpgbtemul_downlinkclken_s          : std_logic;
        signal lpgbtemul_uplinkclk_s              : std_logic;
        signal lpgbtemul_uplinkClkEn_s            : std_logic;
        
        signal lpgbtemul_uplinkUserData_s         : std_logic_vector(229 downto 0);
        signal lpgbtemul_uplinkUserData_g0_s      : std_logic_vector(31 downto 0);
        signal lpgbtemul_uplinkUserData_g1_s      : std_logic_vector(31 downto 0);
        signal lpgbtemul_uplinkUserData_g2_s      : std_logic_vector(31 downto 0);
        signal lpgbtemul_uplinkUserData_g3_s      : std_logic_vector(31 downto 0);
        signal lpgbtemul_uplinkUserData_g4_s      : std_logic_vector(31 downto 0);
        signal lpgbtemul_uplinkUserData_g5_s      : std_logic_vector(31 downto 0);
        signal lpgbtemul_uplinkUserData_g6_s      : std_logic_vector(31 downto 0);
        signal lpgbtemul_uplinkIcData_s           : std_logic_vector(1 downto 0);
        signal lpgbtemul_uplinkEcData_s           : std_logic_vector(1 downto 0);
            
        -- Serial                                 
        signal downlinkSerial_s                   : std_logic;
        signal uplinkSerial_s                     : std_logic;
        
        -- Gen / Checker
        signal uplink_error_s                     : std_logic;
        signal downlink_error_s                   : std_logic;
    
begin                 --========####   Architecture Body   ####========-- 

    -- Reset controll
    lpgbtfpga_downlinkrst_s  <= '0' after 50ns;
    lpgbtemul_downlinkrst_s  <= not(lpgbtfpga_downlinkrdy_s);
    
    lpgbtemul_uplinkrst_s    <= '0' after 50ns;
    lpgbtfpga_uplinkrst_s    <= not(lpgbtemul_uplinkrdy_s);
    
    -- Clock enable generators
    txClkEn_proc: process(lpgbtfpga_downlinkrst_s, lpgbtfpga_mgttxclk_s)
        variable cnter : integer range 0 to 8;
    begin
        if lpgbtfpga_downlinkrst_s = '1' then
            cnter := 0;
            lpgbtfgpa_txclken_s   <= '0';
        
        elsif rising_edge(lpgbtfpga_mgttxclk_s) then
            cnter := cnter + 1;
            
            if cnter = 8 then
                cnter := 0;                              
            end if;
                        
            lpgbtfgpa_txclken_s   <= '0';
            if cnter = 0 then
                lpgbtfgpa_txclken_s   <= '1';  
            end if;
        
        end if;
        
    end process;
    
    uplink_txClkEn_proc: process(lpgbtemul_mgtRdy_s, lpgbtemul_uplinkclk_s)
        variable cnter : integer range 0 to 8;
    begin
        if lpgbtemul_mgtRdy_s = '0' then
            cnter := 0;
            lpgbtemul_uplinkClkEn_s   <= '0';
        
        elsif rising_edge(lpgbtemul_uplinkclk_s) then
            cnter := cnter + 1;
            
            if cnter = 8 then
                cnter := 0;                              
            end if;
                        
            lpgbtemul_uplinkClkEn_s   <= '0';
            if cnter = 0 then
                lpgbtemul_uplinkClkEn_s   <= '1';  
            end if;
        
        end if;
        
    end process;
    
    -- Data stimulis
    lpgbtfpga_downlinkEcData_s     <= (others => '1');
    lpgbtfpga_downlinkIcData_s     <= (others => '1');

    uplinkstimulis_top_inst: uplinkstimulis_top
       port map(
            uplink_txrdy_i                   => lpgbtemul_uplinkrdy_s,
            uplink_rxrdy_i                   => lpgbtfpga_uplinkrdy_s,

            uplink_txclock_i                 => lpgbtemul_uplinkclk_s,
            uplink_txen_i                    => lpgbtemul_uplinkClkEn_s,
            uplink_rxclock_i                 => lpgbtfpga_uplinkclk_s,
            uplink_rxen_i                    => lpgbtfpga_uplinkclken_s,

            uplinkSelectDataRate_i           => uplinkSelectDataRate_s,
            uplinkSelectFEC_i                => uplinkSelectFEC_s,
            upLinkDataSel_i                  => '1',

            upLinkData0                      => lpgbtemul_uplinkUserData_g0_s,
            upLinkData1                      => lpgbtemul_uplinkUserData_g1_s,
            upLinkData2                      => lpgbtemul_uplinkUserData_g2_s,
            upLinkData3                      => lpgbtemul_uplinkUserData_g3_s,
            upLinkData4                      => lpgbtemul_uplinkUserData_g4_s,
            upLinkData5                      => lpgbtemul_uplinkUserData_g5_s,
            upLinkData6                      => lpgbtemul_uplinkUserData_g6_s,

            upLinkData                       => lpgbtfpga_uplinkUserData_s,
            
            uplink_error_o                   => uplink_error_s
       );  

    downlinkstimulis_top_inst: downlinkstimulis_top
       port map(
            downlink_txrdy_i                 => lpgbtfpga_downlinkrdy_s,
            downlink_rxrdy_i                 => lpgbtemul_downlinkrdy_s,
            
            downlink_txclock_i               => lpgbtfpga_mgttxclk_s,
            downlink_txen_i                  => lpgbtfgpa_txclken_s,
            downlink_rxclock_i               => lpgbtemul_downlinkclk_s,
            downlink_rxen_i                  => lpgbtemul_downlinkclken_s,
            
            downlinkData_o                   => lpgbtfpga_downlinkUserData_s,
            downlinkData_i                   => lpgbtemul_downlinkUserData_s,
            
            downlink_txFlag_o                => open,
            downlink_rxFlag_o                => open,
            
            downlink_error_o                 => downlink_error_s
       );   
        
    lpgbtemul_uplinkIcData_s       <= (others => '1');
    lpgbtemul_uplinkEcData_s       <= (others => '1');
            
    -- Clock
    clockgen_inst: clockemul_top
       port map(
            -- Clocks
            clk_40MHz_o                    => clk_40MHz_s,

            -- MGT
            clk_mgtSerial_o                => clk_mgtSerial_s
       );

       
    -- LpGBT FPGA
    lpgbtFpga_top_inst: lpgbtFpga_top 
        generic map(
            c_enableErrInj                   => '1'
        )
        port map (
            -- Clocks
            donwlinkClk_i                    => lpgbtfpga_mgttxclk_s,
            downlinkClkEn_i                  => lpgbtfgpa_txclken_s,

            uplinkClk_o                      => lpgbtfpga_uplinkclk_s,
            uplinkClkEn_o                    => lpgbtfpga_uplinkclken_s,

            downlinkRst_i                    => lpgbtfpga_downlinkrst_s,
            uplinkRst_i                      => lpgbtfpga_uplinkrst_s,

            -- Down link
            downlinkUserData_i               => lpgbtfpga_downlinkUserData_s,
            downlinkEcData_i                 => lpgbtfpga_downlinkEcData_s,
            downlinkIcData_i                 => lpgbtfpga_downlinkIcData_s,

            downlinkSerial_o                 => downlinkSerial_s,

            downLinkBypassInterleaver_i      => '0',
            downLinkBypassFECEncoder_i       => '0',
            downLinkBypassScrambler_i        => '0',

            downlinkReady_o                  => lpgbtfpga_downlinkrdy_s,

            -- Up link
            uplinkUserData_o                 => lpgbtfpga_uplinkUserData_s,
            uplinkEcData_o                   => lpgbtfpga_uplinkEcData_s,
            uplinkIcData_o                   => lpgbtfpga_uplinkIcData_s,

            uplinkSerial_i                   => uplinkSerial_s,

            uplinkSelectDataRate_i           => uplinkSelectDataRate_s,
            uplinkSelectFEC_i                => uplinkSelectFEC_s,
            uplinkBypassInterleaver_i        => '0',
            uplinkBypassFECEncoder_i         => '0',
            uplinkBypassScrambler_i          => '0',

            uplinkReady_o                    => lpgbtfpga_uplinkrdy_s,

            -- MGT
            clk_mgtSerialClk_i               => clk_mgtSerial_s,
            rxPMAInitVal_i                   => rxPMAInitVal_s,
            
            clk_mgtTxClk_o                   => lpgbtfpga_mgttxclk_s,
            clk_mgtRxClk_o                   => open,
            
            -- Test feature
			downlink_skipCycle				 => "00",
            downlink_forceHeaderErr_i        => downlink_forceHeaderErr_s,
            downlinkErrorMaskInject_i        => downlinkErrorMaskInject_s,
            uplink_forceHeaderErr_i          => uplink_forceHeaderErr_s,
            uplinkErrorMaskInject_i          => uplinkErrorMaskInject_s
       );


    lpgbtemul_downlinkUserData_s            <= lpgbtemul_downlinkUserData_g1_s & lpgbtemul_downlinkUserData_g0_s;
    
    datarouter_top_inst: datarouter_top
       port map (        
            uplinkSelectDataRate_i           => uplinkSelectDataRate_s,
            uplinkSelectFEC_i                => uplinkSelectFEC_s,
            
            upLinkData0                      => lpgbtemul_uplinkUserData_g0_s,
            upLinkData1                      => lpgbtemul_uplinkUserData_g1_s,
            upLinkData2                      => lpgbtemul_uplinkUserData_g2_s,
            upLinkData3                      => lpgbtemul_uplinkUserData_g3_s,
            upLinkData4                      => lpgbtemul_uplinkUserData_g4_s,
            upLinkData5                      => lpgbtemul_uplinkUserData_g5_s,
            upLinkData6                      => lpgbtemul_uplinkUserData_g6_s,
            
            upLinkData                       => lpgbtemul_uplinkUserData_s
       );
       
    -- LpGBT Model
    lpgbtemul_top_inst: lpgbtemul_top
        port map(    
            -- Reset
            rst_downlink_i                   => lpgbtemul_downlinkrst_s,
            rst_uplink_i                     => lpgbtemul_uplinkrst_s,

            -- DownLink
            downlinkClk_o                    => lpgbtemul_downlinkclk_s,
            downlinkClkEn_o                  => lpgbtemul_downlinkclken_s,            
            
            downLinkDataGroup0               => lpgbtemul_downlinkUserData_g0_s,
            downLinkDataGroup1               => lpgbtemul_downlinkUserData_g1_s,
            downLinkDataEc                   => lpgbtemul_downlinkEcData_s,
            downLinkDataIc                   => lpgbtemul_downlinkIcData_s,

            downLinkBypassDeinterleaver      => '0',
            downLinkBypassFECDecoder         => '0',
            downLinkBypassDescsrambler       => '0',

            enableFECErrCounter              => '0',
            fecCorrectionCount               => open,

            downlinkRdy_o                    => lpgbtemul_downlinkrdy_s,
            
            -- uplink data
            uplinkClk_o                      => lpgbtemul_uplinkclk_s,
            uplinkClkEn_i                    => lpgbtemul_uplinkClkEn_s,
            
            upLinkData0                      => lpgbtemul_uplinkUserData_g0_s,
            upLinkData1                      => lpgbtemul_uplinkUserData_g1_s,
            upLinkData2                      => lpgbtemul_uplinkUserData_g2_s,
            upLinkData3                      => lpgbtemul_uplinkUserData_g3_s,
            upLinkData4                      => lpgbtemul_uplinkUserData_g4_s,
            upLinkData5                      => lpgbtemul_uplinkUserData_g5_s,
            upLinkData6                      => lpgbtemul_uplinkUserData_g6_s,
            upLinkDataIC                     => lpgbtemul_uplinkIcData_s,
            upLinkDataEC                     => lpgbtemul_uplinkEcData_s,

            uplinkRdy_o                      => lpgbtemul_uplinkrdy_s,

            -- MGT
            clk_serial_i                     => clk_mgtSerial_s,
            
            dat_downLinkSerial_i             => downlinkSerial_s,
            dat_upLinkSerial_o               => uplinkSerial_s,
            
            mgt_rdy_o                        => lpgbtemul_mgtRdy_s,
            
            -- Uplink control signals
            upLinkScramblerBypass            => '0',
            upLinkScramblerReset             => '0',
            upLinkFecBypass                  => '0',
            upLinkInterleaverBypass          => '0',
            fecMode                          => uplinkSelectFEC_s,
            txDataRate                       => uplinkSelectDataRate_s
        );
        
end behabioral;
--=================================================================================================--
--#################################################################################################--
--=================================================================================================--
