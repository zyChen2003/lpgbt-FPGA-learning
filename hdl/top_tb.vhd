-------------------------------------------------------
--! @file
--! @author Julian Mendez <julian.mendez@cern.ch> (CERN - EP-ESE-BE)
--! @version 2.0
--! @brief Simulation Example design top - Includes lpgbt-fpga and lpgbt-model
-------------------------------------------------------

-- IEEE VHDL standard library:
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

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
    COMPONENT lpgbtfpga_sim_10g24
        PORT (
            mgtRefClk_i                        : in  std_logic;
            mgtRx_i                            : in  std_logic;
            mgtTx_o                            : out std_logic;
            lpgbtfpga_downlinkrst_i            : in  std_logic;
            lpgbtfpga_uplinkrst_i              : in  std_logic
        );
    END COMPONENT;

    COMPONENT lpgbt_model_wrapper
        PORT (
            -- Clocks
            clk_refclk_i            : in  std_logic;

            -- Reset
            rst_lpgbtrstn_i         : in  std_logic;

            -- Config
            FEC_sel_i               : in  std_logic;
            DataRate_sel_i          : in  std_logic;

            -- Status
            stat_lpgbtrdy_o         : out std_logic;

            -- MGT
            dat_downLinkSerial_i    : in  std_logic;
            dat_upLinkSerial_o      : out std_logic;

            -- eClocks
            clk_eport0_o            : out std_logic;
            clk_eport1_o            : out std_logic;
            clk_eport2_o            : out std_logic;
            clk_eport3_o            : out std_logic;
            clk_eport4_o            : out std_logic;
            clk_eport5_o            : out std_logic;
            clk_eport6_o            : out std_logic;
            clk_eport7_o            : out std_logic;
            clk_eport8_o            : out std_logic;
            clk_eport9_o            : out std_logic;
            clk_eport10_o           : out std_logic;
            clk_eport11_o           : out std_logic;
            clk_eport12_o           : out std_logic;
            clk_eport13_o           : out std_logic;
            clk_eport14_o           : out std_logic;
            clk_eport15_o           : out std_logic;
            clk_eport16_o           : out std_logic;
            clk_eport17_o           : out std_logic;
            clk_eport18_o           : out std_logic;
            clk_eport19_o           : out std_logic;
            clk_eport20_o           : out std_logic;
            clk_eport21_o           : out std_logic;
            clk_eport22_o           : out std_logic;
            clk_eport23_o           : out std_logic;
            clk_eport24_o           : out std_logic;
            clk_eport25_o           : out std_logic;
            clk_eport26_o           : out std_logic;
            clk_eport27_o           : out std_logic;
            clk_eport28_o           : out std_logic;

            -- Downstream ePorts
            dat_eport0_o            : out std_logic;
            dat_eport1_o            : out std_logic;
            dat_eport2_o            : out std_logic;
            dat_eport3_o            : out std_logic;
            dat_eport10_o           : out std_logic;
            dat_eport11_o           : out std_logic;
            dat_eport12_o           : out std_logic;
            dat_eport13_o           : out std_logic;
            dat_eport20_o           : out std_logic;
            dat_eport21_o           : out std_logic;
            dat_eport22_o           : out std_logic;
            dat_eport23_o           : out std_logic;
            dat_eport30_o           : out std_logic;
            dat_eport31_o           : out std_logic;
            dat_eport32_o           : out std_logic;
            dat_eport33_o           : out std_logic;

            -- Upstream ePorts
            dat_eport0_i            : in  std_logic;
            dat_eport1_i            : in  std_logic;
            dat_eport2_i            : in  std_logic;
            dat_eport3_i            : in  std_logic;

            dat_eport10_i           : in  std_logic;
            dat_eport11_i           : in  std_logic;
            dat_eport12_i           : in  std_logic;
            dat_eport13_i           : in  std_logic;

            dat_eport20_i           : in  std_logic;
            dat_eport21_i           : in  std_logic;
            dat_eport22_i           : in  std_logic;
            dat_eport23_i           : in  std_logic;

            dat_eport30_i           : in  std_logic;
            dat_eport31_i           : in  std_logic;
            dat_eport32_i           : in  std_logic;
            dat_eport33_i           : in  std_logic;

            dat_eport40_i           : in  std_logic;
            dat_eport41_i           : in  std_logic;
            dat_eport42_i           : in  std_logic;
            dat_eport43_i           : in  std_logic;

            dat_eport50_i           : in  std_logic;
            dat_eport51_i           : in  std_logic;
            dat_eport52_i           : in  std_logic;
            dat_eport53_i           : in  std_logic;

            dat_eport60_i           : in  std_logic;
            dat_eport61_i           : in  std_logic;
            dat_eport62_i           : in  std_logic;
            dat_eport63_i           : in  std_logic;

            -- EC ePort
            dat_ec_o                : out std_logic;
            dat_ec_i                : in  std_logic;

            -- Phase shifted clocks
            clk_psclk0_o            : out std_logic;
            clk_psclk1_o            : out std_logic;
            clk_psclk2_o            : out std_logic;
            clk_psclk3_o            : out std_logic;

            -- Slow control interfaces (IC)
            dat_i2cm0_sda           : inout std_logic;
            clk_i2cm0_scl           : inout std_logic;

            dat_i2cm1_sda           : inout std_logic;
            clk_i2cm1_scl           : inout std_logic;

            dat_i2cm2_sda           : inout std_logic;
            clk_i2cm2_scl           : inout std_logic;

            dat_gpio0_io            : inout std_logic;
            dat_gpio1_io            : inout std_logic;
            dat_gpio2_io            : inout std_logic;
            dat_gpio3_io            : inout std_logic;
            dat_gpio4_io            : inout std_logic;
            dat_gpio5_io            : inout std_logic;
            dat_gpio6_io            : inout std_logic;
            dat_gpio7_io            : inout std_logic;
            dat_gpio8_io            : inout std_logic;
            dat_gpio9_io            : inout std_logic;
            dat_gpio10_io           : inout std_logic;
            dat_gpio11_io           : inout std_logic;
            dat_gpio12_io           : inout std_logic;
            dat_gpio13_io           : inout std_logic;
            dat_gpio14_io           : inout std_logic;
            dat_gpio15_io           : inout std_logic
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



    -- Signals:

        -- Config
        signal uplinkSelectDataRate_s             : std_logic := '0';
        signal uplinkSelectFEC_s                  : std_logic := '0';

        -- Clocks:
        signal clk_mgtSerial_s                    : std_logic;
        signal clk_lpgbtRefClk_s                  : std_logic := '0';

        -- LpGBT-FPGA
        signal lpgbtfpga_downlinkrst_s            : std_logic := '1';
        signal lpgbtfpga_downlinkrdy_s            : std_logic;
        signal lpgbtfpga_uplinkrst_s              : std_logic := '1';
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
        signal lpgbt_rstn_s                       : std_logic := '0';
        signal lpgbt_rdy_s                        : std_logic;

        signal dat_eport0_uplink_s                  : std_logic := '1';
        signal dat_eport1_uplink_s                  : std_logic := '1';
        signal dat_eport2_uplink_s                  : std_logic := '1';
        signal dat_eport3_uplink_s                  : std_logic := '1';
        signal dat_eport10_uplink_s                 : std_logic := '1';
        signal dat_eport11_uplink_s                 : std_logic := '1';
        signal dat_eport12_uplink_s                 : std_logic := '1';
        signal dat_eport13_uplink_s                 : std_logic := '1';
        signal dat_eport20_uplink_s                 : std_logic := '1';
        signal dat_eport21_uplink_s                 : std_logic := '1';
        signal dat_eport22_uplink_s                 : std_logic := '1';
        signal dat_eport23_uplink_s                 : std_logic := '1';
        signal dat_eport30_uplink_s                 : std_logic := '1';
        signal dat_eport31_uplink_s                 : std_logic := '1';
        signal dat_eport32_uplink_s                 : std_logic := '1';
        signal dat_eport33_uplink_s                 : std_logic := '1';
        signal dat_eport40_uplink_s                 : std_logic := '1';
        signal dat_eport41_uplink_s                 : std_logic := '1';
        signal dat_eport42_uplink_s                 : std_logic := '1';
        signal dat_eport43_uplink_s                 : std_logic := '1';
        signal dat_eport50_uplink_s                 : std_logic := '1';
        signal dat_eport51_uplink_s                 : std_logic := '1';
        signal dat_eport52_uplink_s                 : std_logic := '1';
        signal dat_eport53_uplink_s                 : std_logic := '1';
        signal dat_eport60_uplink_s                 : std_logic := '1';
        signal dat_eport61_uplink_s                 : std_logic := '1';
        signal dat_eport62_uplink_s                 : std_logic := '1';
        signal dat_eport63_uplink_s                 : std_logic := '1';

        signal dat_eport0_downlink_s                : std_logic;
        signal dat_eport1_downlink_s                : std_logic;
        signal dat_eport2_downlink_s                : std_logic;
        signal dat_eport3_downlink_s                : std_logic;
        signal dat_eport10_downlink_s               : std_logic;
        signal dat_eport11_downlink_s               : std_logic;
        signal dat_eport12_downlink_s               : std_logic;
        signal dat_eport13_downlink_s               : std_logic;
        signal dat_eport20_downlink_s               : std_logic;
        signal dat_eport21_downlink_s               : std_logic;
        signal dat_eport22_downlink_s               : std_logic;
        signal dat_eport23_downlink_s               : std_logic;
        signal dat_eport30_downlink_s               : std_logic;
        signal dat_eport31_downlink_s               : std_logic;
        signal dat_eport32_downlink_s               : std_logic;
        signal dat_eport33_downlink_s               : std_logic;

        -- Serial
        signal downlinkSerial_s                   : std_logic;
        signal uplinkSerial_s                     : std_logic;

        -- Internal Control
        signal icInternalRegister             : std_logic_vector(15 downto 0);
        signal icNbToBeRead                   : std_logic_vector(15 downto 0);
        signal icWriteInFifo                  : std_logic;
        signal icDataToFifo                   : std_logic_vector(7 downto 0);
        signal icRdFromFifo                   : std_logic;
        signal icDataFromFifo                 : std_logic_vector(7 downto 0);
        signal icStartWrite                   : std_logic;
        signal icStartRead                    : std_logic;
        signal icReady                        : std_logic;
        signal icRxEmpty                      : std_logic;
        signal icRdGbtxAddr                   : std_logic_vector(7 downto 0);
        signal icRdInternalRegister           : std_logic_vector(15 downto 0);
        signal icRdWordCount                  : std_logic_vector(15 downto 0);

        -- External Control
        signal ecSendRstCmd                   : std_logic;
        signal ecSendConnectCmd               : std_logic;
        signal ecSendCmd                      : std_logic;
        signal ecTransactionId                : std_logic_vector(7 downto 0);
        signal ecChannel                      : std_logic_vector(7 downto 0);
        signal ecLen                          : std_logic_vector(7 downto 0);
        signal ecCmd                          : std_logic_vector(7 downto 0);
        signal ecData                         : std_logic_vector(31 downto 0);
        signal ecRecFlag                      : std_logic;
        signal ecRecAddr                      : std_logic_vector(7 downto 0);
        signal ecRecCtrl                      : std_logic_vector(7 downto 0);
        signal ecRecTrID                      : std_logic_vector(7 downto 0);
        signal ecRecChannel                   : std_logic_vector(7 downto 0);
        signal ecRecLen                       : std_logic_vector(7 downto 0);
        signal ecRecError                     : std_logic_vector(7 downto 0);
        signal ecRecData                      : std_logic_vector(31 downto 0);

        signal ecReset                        : std_logic := '1';

begin                 --========####   Architecture Body   ####========--

    -- Reset controll
    lpgbtfpga_downlinkrst_s  <= '0' after 50ns;
    lpgbt_rstn_s             <= '1' after 50ns;
    lpgbtfpga_uplinkrst_s    <= '0' after 50ns;

    ecReset                  <= not(lpgbtfpga_uplinkrdy_s);

    -- Clocks
    clockgen_inst: clockemul_top
       port map(
            -- Clocks
            clk_40MHz_o                    => clk_lpgbtRefClk_s,

            -- MGT
            clk_mgtSerial_o                => clk_mgtSerial_s
       );

    -- lpgbt-fpga
    lpgbtfpga_sim_10g24_inst: lpgbtfpga_sim_10g24
        port map (
            mgtRefClk_i                   => clk_mgtSerial_s,
            mgtRx_i                       => uplinkSerial_s,
            mgtTx_o                       => downlinkSerial_s,

            lpgbtfpga_downlinkrst_i       => lpgbtfpga_downlinkrst_s,
            lpgbtfpga_uplinkrst_i         => lpgbtfpga_uplinkrst_s
        );


    -- LpGBT Model
    lpgbt_model_wrapper_inst: lpgbt_model_wrapper
        port map(
            -- Clocks
            clk_refclk_i            => '0',-- In transceiver mode, the lpGBT does not need a reference clock
                                           -- Timing will be recovered from the serial stream
            -- Reset
            rst_lpgbtrstn_i         => lpgbt_rstn_s,

            -- Config
            FEC_sel_i               => uplinkSelectFEC_s,
            DataRate_sel_i          => uplinkSelectDataRate_s,

            -- Status
            stat_lpgbtrdy_o         => lpgbt_rdy_s,

            -- MGT
            dat_downLinkSerial_i    => downlinkSerial_s,
            dat_upLinkSerial_o      => uplinkSerial_s,

            -- eClocks
            clk_eport0_o            => open,
            clk_eport1_o            => open,
            clk_eport2_o            => open,
            clk_eport3_o            => open,
            clk_eport4_o            => open,
            clk_eport5_o            => open,
            clk_eport6_o            => open,
            clk_eport7_o            => open,
            clk_eport8_o            => open,
            clk_eport9_o            => open,
            clk_eport10_o           => open,
            clk_eport11_o           => open,
            clk_eport12_o           => open,
            clk_eport13_o           => open,
            clk_eport14_o           => open,
            clk_eport15_o           => open,
            clk_eport16_o           => open,
            clk_eport17_o           => open,
            clk_eport18_o           => open,
            clk_eport19_o           => open,
            clk_eport20_o           => open,
            clk_eport21_o           => open,
            clk_eport22_o           => open,
            clk_eport23_o           => open,
            clk_eport24_o           => open,
            clk_eport25_o           => open,
            clk_eport26_o           => open,
            clk_eport27_o           => open,
            clk_eport28_o           => open,

            -- Downstream ePorts
            dat_eport0_o            => dat_eport0_downlink_s,
            dat_eport1_o            => dat_eport1_downlink_s,
            dat_eport2_o            => dat_eport2_downlink_s,
            dat_eport3_o            => dat_eport3_downlink_s,
            dat_eport10_o           => dat_eport10_downlink_s,
            dat_eport11_o           => dat_eport11_downlink_s,
            dat_eport12_o           => dat_eport12_downlink_s,
            dat_eport13_o           => dat_eport13_downlink_s,
            dat_eport20_o           => dat_eport20_downlink_s,
            dat_eport21_o           => dat_eport21_downlink_s,
            dat_eport22_o           => dat_eport22_downlink_s,
            dat_eport23_o           => dat_eport23_downlink_s,
            dat_eport30_o           => dat_eport30_downlink_s,
            dat_eport31_o           => dat_eport31_downlink_s,
            dat_eport32_o           => dat_eport32_downlink_s,
            dat_eport33_o           => dat_eport33_downlink_s,

            -- Upstream ePorts
            dat_eport0_i            => dat_eport0_uplink_s,
            dat_eport1_i            => dat_eport1_uplink_s,
            dat_eport2_i            => dat_eport2_uplink_s,
            dat_eport3_i            => dat_eport3_uplink_s,

            dat_eport10_i           => dat_eport10_uplink_s,
            dat_eport11_i           => dat_eport11_uplink_s,
            dat_eport12_i           => dat_eport12_uplink_s,
            dat_eport13_i           => dat_eport13_uplink_s,

            dat_eport20_i           => dat_eport20_uplink_s,
            dat_eport21_i           => dat_eport21_uplink_s,
            dat_eport22_i           => dat_eport22_uplink_s,
            dat_eport23_i           => dat_eport23_uplink_s,

            dat_eport30_i           => dat_eport30_uplink_s,
            dat_eport31_i           => dat_eport31_uplink_s,
            dat_eport32_i           => dat_eport32_uplink_s,
            dat_eport33_i           => dat_eport33_uplink_s,

            dat_eport40_i           => dat_eport40_uplink_s,
            dat_eport41_i           => dat_eport41_uplink_s,
            dat_eport42_i           => dat_eport42_uplink_s,
            dat_eport43_i           => dat_eport43_uplink_s,

            dat_eport50_i           => dat_eport50_uplink_s,
            dat_eport51_i           => dat_eport51_uplink_s,
            dat_eport52_i           => dat_eport52_uplink_s,
            dat_eport53_i           => dat_eport53_uplink_s,

            dat_eport60_i           => dat_eport60_uplink_s,
            dat_eport61_i           => dat_eport61_uplink_s,
            dat_eport62_i           => dat_eport62_uplink_s,
            dat_eport63_i           => dat_eport63_uplink_s,

            -- EC ePort
            dat_ec_o                => open,
            dat_ec_i                => '1',

            -- Phase shifted clocks
            clk_psclk0_o            => open,
            clk_psclk1_o            => open,
            clk_psclk2_o            => open,
            clk_psclk3_o            => open,

            -- Slow control interfaces (IC)
            dat_i2cm0_sda           => open,
            clk_i2cm0_scl           => open,

            dat_i2cm1_sda           => open,
            clk_i2cm1_scl           => open,

            dat_i2cm2_sda           => open,
            clk_i2cm2_scl           => open,

            dat_gpio0_io            => open,
            dat_gpio1_io            => open,
            dat_gpio2_io            => open,
            dat_gpio3_io            => open,
            dat_gpio4_io            => open,
            dat_gpio5_io            => open,
            dat_gpio6_io            => open,
            dat_gpio7_io            => open,
            dat_gpio8_io            => open,
            dat_gpio9_io            => open,
            dat_gpio10_io           => open,
            dat_gpio11_io           => open,
            dat_gpio12_io           => open,
            dat_gpio13_io           => open,
            dat_gpio14_io           => open,
            dat_gpio15_io           => open
        );

end behabioral;
--=================================================================================================--
--#################################################################################################--
--=================================================================================================--
