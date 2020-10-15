-------------------------------------------------------
--! @file
--! @author Julian Mendez <julian.mendez@cern.ch> (CERN - EP-ESE-BE)
--! @version 2.0
--! @brief LpGBT-FPGA Top
-------------------------------------------------------

--! Include the IEEE VHDL standard library
library ieee;
use ieee.std_logic_1164.all;

--! Include the LpGBT-FPGA specific package
use work.lpgbtfpga_package.all;

entity lpgbtFpga_10g24 is
   GENERIC (
        FEC                             : integer range 0 to 2                   --! FEC selection can be: FEC5 or FEC12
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
end lpgbtFpga_10g24;

--=================================================================================================--
--####################################   Architecture   ###########################################--
--=================================================================================================--

architecture behavioral of lpgbtFpga_10g24 is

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

    component lpgbtfpga_downlink IS
       GENERIC(
            -- Expert parameters
            c_multicyleDelay              : integer RANGE 0 to 7 := 3;                          --! Multicycle delay: Used to relax the timing constraints
            c_clockRatio                  : integer := 8;                                       --! Clock ratio is clock_out / 40 (shall be an integer - E.g.: 320/40 = 8)
            c_outputWidth                 : integer                                             --! Transceiver's word size (Typically 32 bits)
       );
       PORT (
            -- Clocks
            clk_i                         : in  std_logic;                                      --! Downlink datapath clock (Transceiver Tx User clock, typically 320MHz)
            clkEn_i                       : in  std_logic;                                      --! Clock enable (1 pulse over 8 clock cycles when encoding runs @ 320Mhz)
            rst_n_i                       : in  std_logic;                                      --! Downlink reset SIGNAL (Tx ready from the transceiver)
    
            -- Down link
            userData_i                    : in  std_logic_vector(31 downto 0);                  --! Downlink data (User)
            ECData_i                      : in  std_logic_vector(1 downto 0);                   --! Downlink EC field
            ICData_i                      : in  std_logic_vector(1 downto 0);                   --! Downlink IC field
    
            -- Output
            mgt_word_o                    : out std_logic_vector((c_outputWidth-1) downto 0);   --! Downlink encoded frame (IC + EC + User Data + FEC)
    
            -- Configuration
            interleaverBypass_i           : in  std_logic;                                      --! Bypass downlink interleaver (test purpose only)
            encoderBypass_i               : in  std_logic;                                      --! Bypass downlink FEC (test purpose only)
            scramblerBypass_i             : in  std_logic;                                      --! Bypass downlink scrambler (test purpose only)
    
            -- Status
            rdy_o                         : out std_logic                                       --! Downlink ready status
       );
    END component lpgbtfpga_downlink;

    component lpgbtfpga_uplink IS
       GENERIC(
            -- General configuration
            DATARATE                        : integer RANGE 0 to 2;                               --! Datarate selection can be: DATARATE_10G24 or DATARATE_5G12
            FEC                             : integer RANGE 0 to 2;                               --! FEC selection can be: FEC5 or FEC12
    
            -- Expert parameters
            c_multicyleDelay                : integer RANGE 0 to 7 := 3;                          --! Multicycle delay: Used to relax the timing constraints
            c_clockRatio                    : integer;                                            --! Clock ratio is mgt_Userclk / 40 (shall be an integer)
            c_mgtWordWidth                  : integer;                                            --! Bus size of the input word (typically 32 bits)
            c_allowedFalseHeader            : integer;                                            --! Number of false header allowed (among c_allowedFalseHeaderOverN) to avoid unlock on frame error
            c_allowedFalseHeaderOverN       : integer;                                            --! Number of header checked to know wether the lock is lost or not
            c_requiredTrueHeader            : integer;                                            --! Number of consecutive correct header required to go in locked state
            c_bitslip_mindly                : integer := 1;                                       --! Number of clock cycle required when asserting the bitslip signal
            c_bitslip_waitdly               : integer := 40                                       --! Number of clock cycle required before being back in a stable state
       );
       PORT (
            -- Clock and reset
            uplinkClk_i                     : in  std_logic;                                      --! Uplink datapath clock (Transceiver Rx User clock, typically 320MHz)
            uplinkClkOutEn_o                : out std_logic;                                      --! Clock enable indicating a new data is valid
            uplinkRst_n_i                   : in  std_logic;                                      --! Uplink reset signal (Rx ready from the transceiver)
    
            -- Input
            mgt_word_i                      : in  std_logic_vector((c_mgtWordWidth-1) downto 0);  --! Input frame coming from the MGT
    
            -- Data
            userData_o                      : out std_logic_vector(229 downto 0);                 --! User output (decoded data). The payload size varies depending on the
                                                                                                  --! datarate/FEC configuration:
                                                                                                  --!     * *FEC5 / 5.12 Gbps*: 112bit
                                                                                                  --!     * *FEC12 / 5.12 Gbps*: 98bit
                                                                                                  --!     * *FEC5 / 10.24 Gbps*: 230bit
                                                                                                  --!     * *FEC12 / 10.24 Gbps*: 202bit
            EcData_o                        : out std_logic_vector(1 downto 0);                   --! EC field value received from the LpGBT
            IcData_o                        : out std_logic_vector(1 downto 0);                   --! IC field value received from the LpGBT
    
            -- Control
            bypassInterleaver_i             : in  std_logic;                                      --! Bypass uplink interleaver (test purpose only)
            bypassFECEncoder_i              : in  std_logic;                                      --! Bypass uplink FEC (test purpose only)
            bypassScrambler_i               : in  std_logic;                                      --! Bypass uplink scrambler (test purpose only)
    
            -- Transceiver control
            mgt_bitslipCtrl_o               : out std_logic;                                      --! Control the Bitslip/RxSlide port of the Mgt
    
            -- Status
            dataCorrected_o                 : out std_logic_vector(229 downto 0);                 --! Flag allowing to know which bit(s) were toggled by the FEC
            IcCorrected_o                   : out std_logic_vector(1 downto 0);                   --! Flag allowing to know which bit(s) of the IC field were toggled by the FEC
            EcCorrected_o                   : out std_logic_vector(1 downto 0);                   --! Flag allowing to know which bit(s) of the EC field  were toggled by the FEC
            rdy_o                           : out std_logic;                                      --! Ready SIGNAL from the uplink decoder
            frameAlignerEven_o              : out std_logic                                       --! Number of bit slip is even (required only for advanced applications)
    
       );
    END component lpgbtfpga_uplink;

    signal downlink_mgtword_s               : std_logic_vector(31 downto 0);
    signal uplink_mgtword_s                 : std_logic_vector(31 downto 0);
    signal mgt_rxslide_s                    : std_logic;
    signal mgt_txrdy_s                      : std_logic;
    signal mgt_rxrdy_s                      : std_logic;
    signal clk_mgtRxClk_s                   : std_logic;

begin                 --========####   Architecture Body   ####========--

    downlink_inst: lpgbtfpga_downlink
       GENERIC MAP(
            -- Expert parameters
            c_multicyleDelay              => 3,
            c_clockRatio                  => 8,
            c_outputWidth                 => 32
       )
       PORT MAP(
            -- Clocks
            clk_i                 => donwlinkClk_i,
            clkEn_i               => downlinkClkEn_i,
            rst_n_i               => mgt_txrdy_s,

            -- Down link
            userData_i            => downlinkUserData_i,
            ECData_i              => downlinkEcData_i,
            ICData_i              => downlinkIcData_i,

            -- Output
            mgt_word_o            => downlink_mgtword_s,

            -- Configuration
            interleaverBypass_i   => downLinkBypassInterleaver_i,
            encoderBypass_i       => downLinkBypassFECEncoder_i,
            scramblerBypass_i     => downLinkBypassScrambler_i,

            -- Status
            rdy_o                 => downlinkReady_o
       );

    mgt_inst: mgtEmul_top
       port map(
            -- Reset
            rst_txRst_i                    => downlinkRst_i,
            rst_rxRst_i                    => uplinkRst_i,

            -- Clocks
            clk_mgtSerialClk_i             => clk_mgtSerialClk_i,

            clk_mgtTxUsrclk_o              => clk_mgtTxClk_o,
            clk_mgtRxUsrclk_o              => clk_mgtRxClk_s,

            -- PCS Data
            data_txword_i                  => downlink_mgtword_s,
            data_rxword_o                  => uplink_mgtword_s,

            -- Serial lane
            ser_tx_o                       => mgt_tx_o,
            ser_rx_i                       => mgt_rx_i,

            sta_mgtTxRdy_o                 => mgt_txrdy_s,
            sta_mgtRxRdy_o                 => mgt_rxrdy_s,

            -- Control
            ctr_clkSlip_i                  => mgt_rxslide_s,

            -- Config
            rxPMAInitVal_i                 => (others => '0')
       );

    uplinkClk_o <= clk_mgtRxClk_s;
    clk_mgtRxClk_o <= clk_mgtRxClk_s;

    uplink_inst: lpgbtfpga_uplink
       GENERIC MAP(
            -- General configuration
            DATARATE                        => DATARATE_10G24,
            FEC                             => FEC,

            -- Expert parameters
            c_multicyleDelay                => 3,
            c_clockRatio                    => 8,
            c_mgtWordWidth                  => 32,
            c_allowedFalseHeader            => 5,
            c_allowedFalseHeaderOverN       => 64,
            c_requiredTrueHeader            => 30,
            c_bitslip_mindly                => 1,
            c_bitslip_waitdly               => 40
       )
       PORT MAP(
            -- Clock and reset
            uplinkClk_i                     => clk_mgtRxClk_s,
            uplinkClkOutEn_o                => uplinkClkEn_o,
            uplinkRst_n_i                   => mgt_rxrdy_s,

            -- Input
            mgt_word_i                      => uplink_mgtword_s,

            -- Data
            userData_o                      => uplinkUserData_o,
            EcData_o                        => uplinkEcData_o,
            IcData_o                        => uplinkIcData_o,

            -- Control
            bypassInterleaver_i             => uplinkBypassInterleaver_i,
            bypassFECEncoder_i              => uplinkBypassFECEncoder_i,
            bypassScrambler_i               => uplinkBypassScrambler_i,

            -- Transceiver control
            mgt_bitslipCtrl_o               => mgt_rxslide_s,

            -- Status
            dataCorrected_o                 => open,
            IcCorrected_o                   => open,
            EcCorrected_o                   => open,
            rdy_o                           => uplinkReady_o,
            frameAlignerEven_o              => open
       );
end behavioral;
--=================================================================================================--
--#################################################################################################--
--=================================================================================================--