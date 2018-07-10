-- IEEE VHDL standard library:
library ieee;
use ieee.std_logic_1164.all;

--=================================================================================================--
--#######################################   Entity   ##############################################--
--=================================================================================================--
entity clockemul_top is
   port (
        -- Clocks
        clk_40MHz_o                    : out std_logic;
        
        -- MGT
        clk_mgtSerial_o                : out std_logic
   );   
end clockemul_top;

--=================================================================================================--
--####################################   Architecture   ###########################################-- 
--=================================================================================================--

architecture behabioral of clockemul_top is
    
    signal clk_40MHz_s                    : std_logic := '1';
    signal clk_10240MHz_s                 : std_logic := '1';
    signal clk_mgtSerial_s                : std_logic := '1';
    
begin                 --========####   Architecture Body   ####========-- 
        
    clk_10240MHz_s  <= not(clk_10240MHz_s) after 48.828ps; -- Clock @ 10.24GHz
    
    clkSerialGen_proc: process(clk_10240MHz_s)
    begin
    
        if rising_edge(clk_10240MHz_s) then
            clk_mgtSerial_s <= not(clk_mgtSerial_s);
        end if;
        
    end process;
    
    clk40Gen_proc: process(clk_10240MHz_s)
        variable cnter      : integer := 0;
    begin
    
        if rising_edge(clk_10240MHz_s) then
        
            cnter := cnter + 1;
            if cnter >= 128 then
                cnter := 0;                
                clk_40MHz_s  <= not(clk_40MHz_s);
            end if;
            
        end if;
    end process;
    
    clk_40MHz_o          <= clk_40MHz_s;
    clk_mgtSerial_o      <= clk_mgtSerial_s;
    
end behabioral;
--=================================================================================================--
--#################################################################################################--
--=================================================================================================--