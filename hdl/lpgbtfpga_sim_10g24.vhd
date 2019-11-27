-------------------------------------------------------
--! @file
--! @author Julian Mendez <julian.mendez@cern.ch> (CERN - EP-ESE-BE)
--! @version 2.0
--! @brief Simulation Example design - Includes pattern gen/check.
-------------------------------------------------------

-- IEEE VHDL standard library:
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.bus_multiplexer_pkg.all;
use work.lpgbtfpga_package.all;

--=================================================================================================--
--#######################################   Entity   ##############################################--
--=================================================================================================--
entity lpgbtfpga_sim_10g24 is
    port (
        mgtRefClk_i                        : in  std_logic;
        mgtRx_i                            : in  std_logic;
        mgtTx_o                            : out std_logic;

        lpgbtfpga_downlinkrst_i            : in  std_logic;
        lpgbtfpga_uplinkrst_i              : in  std_logic
    );
end lpgbtfpga_sim_10g24;

--=================================================================================================--
--####################################   Architecture   ###########################################--
--=================================================================================================--

architecture behavioral of lpgbtfpga_sim_10g24 is

    -- Components declaration
    COMPONENT lpgbtFpga_10g24
       GENERIC (
            FEC                             : integer range 0 to 2 := FEC5           --! FEC selection can be: FEC5 or FEC12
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

            uplinkBypassInterleaver_i        : in  std_logic;                       --! Bypass uplink interleaver (test purpose only)
            uplinkBypassFECEncoder_i         : in  std_logic;                       --! Bypass uplink FEC (test purpose only)
            uplinkBypassScrambler_i          : in  std_logic;                       --! Bypass uplink scrambler (test purpose only)

            uplinkReady_o                    : out std_logic;                       --! Uplink ready status

            -- MGT
            clk_mgtSerialClk_i               : in  std_logic;                       --! Transceiver serial clock

            clk_mgtTxClk_o                   : out std_logic;
            clk_mgtRxClk_o                   : out std_logic;

            mgt_rx_i                         : in  std_logic;
            mgt_tx_o                         : out std_logic
       );
    END COMPONENT;

    COMPONENT lpgbtfpga_patterngen is
      port(
          clk320DnLink_i            : in  std_logic;
          clkEnDnLink_i             : in  std_logic;

          generator_rst_i           : in  std_logic;

          config_group0_i           : in  std_logic_vector(1 downto 0);
          config_group1_i           : in  std_logic_vector(1 downto 0);
          config_group2_i           : in  std_logic_vector(1 downto 0);
          config_group3_i           : in  std_logic_vector(1 downto 0);

          fixed_pattern_i           : in  std_logic_vector(31 downto 0);

          downlink_o                : out std_logic_vector(31 downto 0);

          eport_gen_rdy_o           : out std_logic_vector(15 downto 0)
      );
    END COMPONENT;

    COMPONENT lpgbtfpga_patternchecker
        port (
            reset_checker_i  : in  std_logic;
            ser320_clk_i     : in  std_logic;
            ser320_clkEn_i   : in  std_logic;

            data_rate_i      : in  std_logic;

            elink_config_i   : in  conf2b_array(27 downto 0);

            error_detected_o : out std_logic_vector(27 downto 0);

            userDataUpLink_i : in  std_logic_vector(229 downto 0)
        );
    END COMPONENT;

    -- Signals:

        -- Config
        signal uplinkSelectDataRate_s             : std_logic := '0';
        signal uplinkSelectFEC_s                  : std_logic := '0';

        signal downLinkBypassInterleaver_s        : std_logic := '0';
        signal downLinkBypassFECEncoder_s         : std_logic := '0';
        signal downLinkBypassScrambler_s          : std_logic := '0';

        signal upLinkScramblerBypass_s            : std_logic := '0';
        signal upLinkFecBypass_s                  : std_logic := '0';
        signal upLinkInterleaverBypass_s          : std_logic := '0';

        signal reset_lpgbtfpga_from_jtag          : std_logic := '0';

        -- Clocks:
        signal lpgbtfpga_mgttxclk_s               : std_logic;
        signal lpgbtfpga_mgtrxclk_s               : std_logic;

        signal lpgbtfgpa_txclken_s                : std_logic;

        -- LpGBT-FPGA
        signal lpgbtfpga_downlinkrst_s            : std_logic := '1';
        signal lpgbtfpga_downlinkrdy_s            : std_logic;
        signal lpgbtfpga_uplinkrst_s              : std_logic;
        signal lpgbtfpga_uplinkrdy_s              : std_logic;

        signal lpgbtfpga_downlinkUserData_s       : std_logic_vector(31 downto 0);
        signal lpgbtfpga_downlinkEcData_s         : std_logic_vector(1 downto 0);
        signal lpgbtfpga_downlinkIcData_s         : std_logic_vector(1 downto 0);

        signal lpgbtfpga_uplinkUserData_s         : std_logic_vector(229 downto 0);
        signal lpgbtfpga_uplinkEcData_s           : std_logic_vector(1 downto 0);
        signal lpgbtfpga_uplinkIcData_s           : std_logic_vector(1 downto 0);

        signal lpgbtfpga_uplinkclk_s              : std_logic;
        signal lpgbtfpga_uplinkclken_s            : std_logic;

        signal uplinkErrorMaskInject_s            : std_logic_vector(255 downto 0) := (others => '0');
        signal downlinkErrorMaskInject_s          : std_logic_vector(63 downto 0)  := (others => '0');
        signal downlink_forceHeaderErr_s          : std_logic := '0';
        signal uplink_forceHeaderErr_s            : std_logic := '0';

        signal lpgbtfpga_mgt_txaligned_s          : std_logic;
        signal lpgbtfpga_mgt_txpiphase_s          : std_logic_vector(6 downto 0);
        signal lpgbtfpga_mgt_txpicalib_s          : std_logic_vector(6 downto 0);
        signal lpgbtfpga_mgt_txcaliben_s          : std_logic;

        -- LpGBT-Emul
        signal lpgbtemul_uplinkrst_s              : std_logic := '1';
        signal lpgbtemul_uplinkrdy_s              : std_logic;
        signal lpgbtemul_downlinkrst_s            : std_logic;
        signal lpgbtemul_downlinkrdy_s            : std_logic;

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

        signal lpgbtemul_mgtRdy_s                 : std_logic;

        -- Serial
        signal downlinkSerial_s                   : std_logic;
        signal uplinkSerial_s                     : std_logic;

        -- Gen / Checker
        signal uplink_error_s                     : std_logic;
        signal downlink_error_s                   : std_logic;
        signal downlink_txFlag_s                  : std_logic;
        signal downlink_rxFlag_s                  : std_logic;
        signal upLinkDataSel_s                    : std_logic;



        signal generator_rst_s                    : std_logic;
        signal downconfig_g0_s                    : std_logic_vector(1 downto 0);
        signal downconfig_g1_s                    : std_logic_vector(1 downto 0);
        signal downconfig_g2_s                    : std_logic_vector(1 downto 0);
        signal downconfig_g3_s                    : std_logic_vector(1 downto 0);
        signal downlink_gen_rdy_s                 : std_logic_vector(15 downto 0);

        signal upelink_config_s                   : conf2b_array(27 downto 0);
        signal uperror_detected_s                 : std_logic_vector(27 downto 0);
        signal reset_upchecker_s                  : std_logic;

begin                 --========####   Architecture Body   ####========--

    lpgbtfpga_downlinkrst_s <= lpgbtfpga_downlinkrst_i;
    lpgbtfpga_uplinkrst_s   <= lpgbtfpga_uplinkrst_i;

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

    -- Data stimulis
    lpgbtfpga_downlinkEcData_s     <= (others => '1');
    lpgbtfpga_downlinkIcData_s     <= (others => '1');

    -- LpGBT FPGA
    lpgbtFpga_top_inst: lpgbtFpga_10g24
       generic map (
            FEC                             => FEC5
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

            downLinkBypassInterleaver_i      => downLinkBypassInterleaver_s,
            downLinkBypassFECEncoder_i       => downLinkBypassFECEncoder_s,
            downLinkBypassScrambler_i        => downLinkBypassScrambler_s,

            downlinkReady_o                  => lpgbtfpga_downlinkrdy_s,

            -- Up link
            uplinkUserData_o                 => lpgbtfpga_uplinkUserData_s,
            uplinkEcData_o                   => lpgbtfpga_uplinkEcData_s,
            uplinkIcData_o                   => lpgbtfpga_uplinkIcData_s,

            uplinkBypassInterleaver_i        => upLinkInterleaverBypass_s,
            uplinkBypassFECEncoder_i         => upLinkFecBypass_s,
            uplinkBypassScrambler_i          => upLinkScramblerBypass_s,

            uplinkReady_o                    => lpgbtfpga_uplinkrdy_s,

            -- MGT
            clk_mgtSerialClk_i               => mgtRefClk_i,

            clk_mgtTxClk_o                   => lpgbtfpga_mgttxclk_s,
            clk_mgtRxClk_o                   => lpgbtfpga_mgtrxclk_s,

            mgt_rx_i                         => mgtRx_i,
            mgt_tx_o                         => mgtTx_o
       );

    -- Data pattern generator / checker (PRBS7)
    lpgbtfpga_patterngen_inst: lpgbtfpga_patterngen
        port map(
            --clk40Mhz_Tx_i      : in  std_logic;
            clk320DnLink_i            => lpgbtfpga_mgttxclk_s,
            clkEnDnLink_i             => lpgbtfgpa_txclken_s,

            generator_rst_i           => generator_rst_s,

            -- Group configurations:
            --    "11": 320Mbps
            --    "10": 160Mbps
            --    "01": 80Mbps
            --    "00": Fixed pattern
            config_group0_i           => downconfig_g0_s,
            config_group1_i           => downconfig_g1_s,
            config_group2_i           => downconfig_g2_s,
            config_group3_i           => downconfig_g3_s,

            downlink_o                => lpgbtfpga_downlinkUserData_s,

            fixed_pattern_i           => x"12345678",

            eport_gen_rdy_o           => downlink_gen_rdy_s
        );

    lpgbtfpga_patternchecker_inst: lpgbtfpga_patternchecker
        port map(
            reset_checker_i  => reset_upchecker_s,
            ser320_clk_i     => lpgbtfpga_uplinkclk_s,
            ser320_clkEn_i   => lpgbtfpga_uplinkclken_s,

            data_rate_i      => uplinkSelectDataRate_s,

            elink_config_i   => upelink_config_s,

            error_detected_o => uperror_detected_s,

            userDataUpLink_i => lpgbtfpga_uplinkUserData_s
        );

end behavioral;
--=================================================================================================--
--#################################################################################################--
--=================================================================================================--