-- IEEE VHDL standard library:
library ieee;
use ieee.std_logic_1164.all;

--=================================================================================================--
--#######################################   Entity   ##############################################--
--=================================================================================================--
entity datarouter_top is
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
end datarouter_top;

--=================================================================================================--
--####################################   Architecture   ###########################################-- 
--=================================================================================================--

architecture behavioral of datarouter_top is    

    signal upLinkData_00_s          : std_logic_vector(229 downto 0);
    signal upLinkData_01_s          : std_logic_vector(229 downto 0);
    signal upLinkData_10_s          : std_logic_vector(229 downto 0);
    signal upLinkData_11_s          : std_logic_vector(229 downto 0);
    
begin                 --========####   Architecture Body   ####========-- 

    upLinkData_00_s(229 downto 112)  <= (others => '0');
    upLinkData_00_s(111 downto 0)    <= upLinkData6(15 downto 0) &
                                        upLinkData5(15 downto 0) &
                                        upLinkData4(15 downto 0) &
                                        upLinkData3(15 downto 0) &
                                        upLinkData2(15 downto 0) &
                                        upLinkData1(15 downto 0) &
                                        upLinkData0(15 downto 0);
    
    upLinkData_01_s(229 downto 96)   <= (others => '0');
    upLinkData_01_s(95 downto 0)     <= upLinkData5(15 downto 0) &
                                        upLinkData4(15 downto 0) &
                                        upLinkData3(15 downto 0) &
                                        upLinkData2(15 downto 0) &
                                        upLinkData1(15 downto 0) &
                                        upLinkData0(15 downto 0);
    
    upLinkData_10_s(229 downto 224)   <= (others => '0');
    upLinkData_10_s(223 downto 0)     <= upLinkData6 &
                                         upLinkData5 &
                                         upLinkData4 &
                                         upLinkData3 &
                                         upLinkData2 &
                                         upLinkData1 &
                                         upLinkData0;
    
    upLinkData_11_s(229 downto 192)  <= (others => '0');
    upLinkData_11_s(191 downto 0)    <= upLinkData5 &
                                        upLinkData4 &
                                        upLinkData3 &
                                        upLinkData2 &
                                        upLinkData1 &
                                        upLinkData0;

    upLinkData  <=  upLinkData_00_s  when uplinkSelectDataRate_i = '0' and uplinkSelectFEC_i = '0' else
                    upLinkData_01_s  when uplinkSelectDataRate_i = '0' and uplinkSelectFEC_i = '1' else
                    upLinkData_10_s  when uplinkSelectDataRate_i = '1' and uplinkSelectFEC_i = '0' else
                    upLinkData_11_s  when uplinkSelectDataRate_i = '1' and uplinkSelectFEC_i = '1';

end behavioral;
--=================================================================================================--
--#################################################################################################--
--=================================================================================================--