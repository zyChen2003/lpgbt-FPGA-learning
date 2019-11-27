-- IEEE VHDL standard library:
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all; --For unsigned numbers
use ieee.math_real.all;--For random number generation

--=================================================================================================--
--#######################################   Entity   ##############################################--
--=================================================================================================--
entity mgtEmul_top is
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
        rxPMAInitVal_i                 : in  std_logic_vector(7 downto 0) --in  integer range 0 to 256  -- Shall be random value set by a TCL script to make the startup time random
   );   
end mgtEmul_top;

--=================================================================================================--
--####################################   Architecture   ###########################################-- 
--=================================================================================================--

architecture behabioral of mgtEmul_top is
    signal txReg                  : std_logic_vector(31 downto 0);    
    signal clk_mgtTxUsrclk_s      : std_logic := '1';
    
    signal clk_mgtRxUsrclk_s      : std_logic := '1';    
    signal rxReg                  : std_logic_vector(31 downto 0);
    signal rxRdyStatus_s          : std_logic;
    
    signal ctr_clkSlip_s          : std_logic;
    
    signal debugcnter : integer;
    
begin                 --========####   Architecture Body   ####========-- 
    
    -- Tx Userclock generation
    txUsrClkGen_proc: process(clk_mgtSerialClk_i, rst_txRst_i)
        variable cnter      : integer := 0;
    begin        
        if rst_txRst_i = '1' then
            clk_mgtTxUsrclk_s  <= '1';
            sta_mgtTxRdy_o     <= '0';
            cnter              := 0;
            
        elsif rising_edge(clk_mgtSerialClk_i) then
            
            sta_mgtTxRdy_o   <= '1';
            
            cnter := cnter + 1;
            if cnter >= 8 then
                cnter := 0;                
                clk_mgtTxUsrclk_s  <= not(clk_mgtTxUsrclk_s);
            end if;
        end if;
    end process;
    
    clk_mgtTxUsrclk_o     <= clk_mgtTxUsrclk_s;

    -- Tx PCS emulator
    --txRegPCS_proc: process(clk_mgtTxUsrclk_s, rst_txRst_i)
    --begin
    --    if rst_txRst_i = '1' then
    --        txReg <= (others => '0');
    --        
    --    elsif rising_edge(clk_mgtTxUsrclk_s) then
    --        txReg <= data_txword_i;
    --    end if;        
    --end process;

    -- Tx PMA emulator
    txSerializerPMA_proc: process(clk_mgtSerialClk_i, rst_txRst_i)
        variable cnter    : integer range 0 to 32 := 0;
    begin
        if rst_txRst_i = '1' then
            cnter      := 0;
            ser_tx_o   <= '0';
            txReg      <= (others => '0');

        elsif rising_edge(clk_mgtSerialClk_i) then
            
            if cnter = 0 then
                txReg       <= data_txword_i;
                ser_tx_o    <= data_txword_i(0);
            else
                ser_tx_o   <= txReg(cnter);
            end if;
            
            cnter      := cnter + 1;
            if cnter >= 32 then
                cnter := 0;
            end if;
            
            debugcnter <= cnter;
            
        elsif falling_edge(clk_mgtSerialClk_i) then
            
            if cnter = 0 then
                txReg       <= data_txword_i;
                ser_tx_o    <= data_txword_i(0);
            else
                ser_tx_o   <= txReg(cnter);
            end if;
            
            cnter      := cnter + 1;
            if cnter >= 32 then
                cnter := 0;
            end if;
            
            debugcnter <= cnter;
            
        end if;        
    end process;
    
    -- RX PMA
    rxSerializerPMA_proc: process(clk_mgtSerialClk_i, rst_rxRst_i)        
        -- Counter
        variable startdelay    : integer range 0 to 256 := 0;
        variable clockcnter    : integer range 0 to 32 := 0;
        variable rxPMAInitVal_i_integer : integer range 0 to 256 := 0;
    begin
        if rst_rxRst_i = '1' then        
        	rxPMAInitVal_i_integer := to_integer(unsigned(rxPMAInitVal_i));
            clockcnter := 0;
            startdelay := 0;
            --wordcnter := 0;
            rxReg <= (others => '0');
        
        elsif rising_edge(clk_mgtSerialClk_i) then
        
            if startdelay >= rxPMAInitVal_i_integer then
                ctr_clkSlip_s   <= ctr_clkSlip_i;
                
                if ctr_clkSlip_s = '0' and ctr_clkSlip_i = '1' then
                    clockcnter          := clockcnter;
                    
                else              
                    clockcnter          := clockcnter + 1;
                    
                    if clockcnter >= 16 then
                        clk_mgtRxUsrclk_s  <= '0';
                    else
                        clk_mgtRxUsrclk_s  <= '1';
                    end if;
                                    
                    if clockcnter >= 32 then
                        clockcnter := 0;
                    end if;
                end if;
            else
                startdelay := startdelay + 1;
            end if;
            
            --rxReg(wordcnter)   <= ser_rx_i;
            --rxReg <= rxReg(30 downto 0) & ser_rx_i;
            rxReg <= ser_rx_i & rxReg(31 downto 1);
            --wordcnter          := wordcnter + 1;
            --if wordcnter >= 32 then
            --    wordcnter := 0;
            --end if;
            
        elsif falling_edge(clk_mgtSerialClk_i) then 
        
        
            if startdelay >= rxPMAInitVal_i_integer then
                ctr_clkSlip_s   <= ctr_clkSlip_i;   
            
                if ctr_clkSlip_s = '0' and ctr_clkSlip_i = '1' then  
                    clockcnter := clockcnter;
                    
                else
                    clockcnter          := clockcnter + 1;
                    
                    if clockcnter >= 16 then
                        clk_mgtRxUsrclk_s  <= '0';
                    else
                        clk_mgtRxUsrclk_s  <= '1';
                    end if;
                                    
                    if clockcnter >= 32 then
                        clockcnter := 0;
                    end if;
                end if;
            else
                startdelay := startdelay + 1;
            end if;
            
            --rxReg <= rxReg(30 downto 0) & ser_rx_i;
            rxReg <= ser_rx_i & rxReg(31 downto 1);
            --rxReg(wordcnter)   <= ser_rx_i;
            --wordcnter          := wordcnter + 1;
            --
            --if wordcnter >= 32 then
            --    wordcnter := 0;
            --end if;
            
        end if;        
    end process;
    
    -- Rx userclock
--    rxUsrClkGen_proc: process(clk_mgtSerialClk_i, rst_rxRst_i)        
--        -- Counter
--        variable cnter      : integer := 0;
--    begin
--        if rst_rxRst_i = '1' then        
--            cnter               := rxPCSInitVal_i;
--            clk_mgtRxUsrclk_s   <= '1';
--            
--        elsif rising_edge(clk_mgtSerialClk_i) then              
--            cnter := cnter + 1;
--            if cnter >= 8 then
--                cnter := 0;                
--                
--            end if;
--        end if;
--    end process;
    
    clk_mgtRxUsrclk_o     <= clk_mgtRxUsrclk_s;
    
    -- RX PCS
    rxPCS_proc: process(clk_mgtRxUsrclk_s, rst_rxRst_i)       
    begin
        if rst_rxRst_i = '1' then        
            data_rxword_o <= (others => '0');
            rxRdyStatus_s <= '0';
            sta_mgtRxRdy_o <= '0';
            
        elsif rising_edge(clk_mgtRxUsrclk_s) then
            data_rxword_o  <= rxReg;
            rxRdyStatus_s  <= '1';
            sta_mgtRxRdy_o <= rxRdyStatus_s;
            
        end if;        
    end process;
    
end behabioral;
--=================================================================================================--
--#################################################################################################--
--=================================================================================================--
