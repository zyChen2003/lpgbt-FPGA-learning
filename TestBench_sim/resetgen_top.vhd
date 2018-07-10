-- IEEE VHDL standard library:
library ieee;
use ieee.std_logic_1164.all;

--=================================================================================================--
--#######################################   Entity   ##############################################--
--=================================================================================================--
entity resetgen_top is
   port (
        -- Clocks
        clk_mgtTxUsrclk_i              : in  std_logic;
        clk_txClkEn_i                  : in  std_logic;
        clk_mgtRxUsrclk_i              : in  std_logic;
        clk_rxClkEn_i                  : in  std_logic;
        
        -- Reset in
        rst_downlinkRst_i              : in  std_logic;
        rst_uplinkRst_i                : in  std_logic;
        
        -- Reset out
        rst_FPGAdownlinkRst_o          : out std_logic;
        rst_FPGAuplinkRst_o             : out std_logic;
        rst_ASICdownlinkEn_o          : out std_logic;
        rst_ASICuplinkEn_o             : out std_logic;
        
        -- Control
        rdy_downlinkRdy_i              : in  std_logic
   );   
end resetgen_top;

--=================================================================================================--
--####################################   Architecture   ###########################################-- 
--=================================================================================================--

architecture behabioral of resetgen_top is
    
begin                 --========####   Architecture Body   ####========-- 
    
    
    downRstSynchProc: process(clk_mgtTxUsrclk_i)
    begin
        if rst_downlinkRst_i = '1' then
            rst_FPGAdownlinkRst_o <= '1';
            
        elsif rising_edge(clk_mgtTxUsrclk_i) then
            if clk_txClkEn_i = '1' then
                rst_FPGAdownlinkRst_o <= '0';
            end if;
        end if;
        
    end process;
    
    upRstSynchProc: process(clk_mgtRxUsrclk_i)
    begin
        if rst_uplinkRst_i = '1' then
            rst_FPGAuplinkRst_o <= '1';
            rst_ASICuplinkEn_o  <= '0';
            
        elsif rising_edge(clk_mgtRxUsrclk_i) then
            if clk_rxClkEn_i = '1' then
                rst_FPGAuplinkRst_o   <= '0';
                rst_ASICuplinkEn_o    <= '1';
            end if;
        end if;
        
    end process;
    
    rst_ASICdownlinkEn_o         <= rdy_downlinkRdy_i;
    
end behabioral;
--=================================================================================================--
--#################################################################################################--
--=================================================================================================--