-- IEEE VHDL standard library:
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

--=================================================================================================--
--#######################################   Entity   ##############################################--
--=================================================================================================--
entity downlinkstimulis_top is
   generic (
        flag_pattern_c                   : std_logic_vector(7 downto 0) := x"ff";
        init_data_c                      : std_logic_vector(31 downto 0) := x"e459b8a4"
   );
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
end downlinkstimulis_top;

--=================================================================================================--
--####################################   Architecture   ###########################################-- 
--=================================================================================================--

architecture behavioral of downlinkstimulis_top is    
    
    signal check_prev_cnter_g0_s       : unsigned(7 downto 0);
    signal check_prev_cnter_g1_s       : unsigned(7 downto 0);
    signal check_prev_cnter_g2_s       : unsigned(7 downto 0);
    signal check_prev_cnter_g3_s       : unsigned(7 downto 0);
    
    signal checker_rdy_s  : std_logic;
    
begin                 --========####   Architecture Body   ####========-- 

    downlinkGen_proc: process(downlink_txrdy_i, downlink_txclock_i)
        variable cnter_g0       : unsigned(7 downto 0);
        variable cnter_g1       : unsigned(7 downto 0);
        variable cnter_g2       : unsigned(7 downto 0);
        variable cnter_g3       : unsigned(7 downto 0);
    begin
    
        if downlink_txrdy_i = '0' then
            cnter_g0   := unsigned(init_data_c(7 downto 0)); --x"74";
            cnter_g1   := unsigned(init_data_c(15 downto 8)); --x"20";
            cnter_g2   := unsigned(init_data_c(23 downto 16)); --x"a6";
            cnter_g3   := unsigned(init_data_c(31 downto 24)); --x"18";
            
            downlinkData_o     <= x"00000000";
            
        elsif rising_edge(downlink_txclock_i) then
        
            if downlink_txen_i = '1' then
            
                -- Flag generator
                downlink_txFlag_o <= '0';
                if std_logic_vector(cnter_g0) = flag_pattern_c then
                    downlink_txFlag_o <= '1';
                end if;
                
                -- Data generator
                downlinkData_o  <= std_logic_vector(cnter_g3) & std_logic_vector(cnter_g2) & std_logic_vector(cnter_g1) & std_logic_vector(cnter_g0);
                
                if cnter_g0 = x"FF" then
                    cnter_g0    := x"00";
                else
                    cnter_g0    := cnter_g0 + 1;
                end if;
                
                if cnter_g1 = x"FF" then
                    cnter_g1    := x"00";
                else
                    cnter_g1    := cnter_g1 + 1;
                end if;
                
                if cnter_g2 = x"FF" then
                    cnter_g2    := x"00";
                else
                    cnter_g2    := cnter_g2 + 1;
                end if;
                
                if cnter_g3 = x"FF" then
                    cnter_g3    := x"00";
                else
                    cnter_g3    := cnter_g3 + 1;
                end if;
            end if;
        end if;
        
    end process;
    
    downlinkCheck_proc: process(downlink_rxrdy_i, downlink_rxclock_i)    
        variable check_expected_cnter_g0_s       : unsigned(7 downto 0);
        variable check_expected_cnter_g1_s       : unsigned(7 downto 0);
        variable check_expected_cnter_g2_s       : unsigned(7 downto 0);
        variable check_expected_cnter_g3_s       : unsigned(7 downto 0);      
    begin
    
        if downlink_rxrdy_i = '0' then
            checker_rdy_s <= '0';
            downlink_error_o <= '0';
            
        elsif rising_edge(downlink_rxclock_i) then
        
            if downlink_rxen_i = '1' then
            
                downlink_rxFlag_o <= '0';
                if downLinkData_i(7 downto 0) = flag_pattern_c then
                    downlink_rxFlag_o <= '1';
                end if;
                
                check_prev_cnter_g0_s  <= unsigned(downLinkData_i(7 downto 0));
                check_prev_cnter_g1_s  <= unsigned(downLinkData_i(15 downto 8));
                check_prev_cnter_g2_s  <= unsigned(downLinkData_i(23 downto 16));
                check_prev_cnter_g3_s  <= unsigned(downLinkData_i(31 downto 24));
                
                -- Check value
                if checker_rdy_s = '1' then
                
                    if check_prev_cnter_g0_s = x"FF" then
                        check_expected_cnter_g0_s  := x"00";
                    else
                        check_expected_cnter_g0_s  := check_prev_cnter_g0_s + 1;
                    end if;
                
                    if check_prev_cnter_g1_s = x"FF" then
                        check_expected_cnter_g1_s  := x"00";
                    else
                        check_expected_cnter_g1_s  := check_prev_cnter_g1_s + 1;
                    end if;
                
                    if check_prev_cnter_g2_s = x"FF" then
                        check_expected_cnter_g2_s  := x"00";
                    else
                        check_expected_cnter_g2_s  := check_prev_cnter_g2_s + 1;
                    end if;
                
                    if check_prev_cnter_g3_s = x"FF" then
                        check_expected_cnter_g3_s  := x"00";
                    else
                        check_expected_cnter_g3_s  := check_prev_cnter_g3_s + 1;
                    end if;
                    
                    if unsigned(downLinkData_i(7 downto 0)) /= check_expected_cnter_g0_s then
                        downlink_error_o <= '1';
                    end if;
                    
                    if unsigned(downLinkData_i(15 downto 8)) /= check_expected_cnter_g1_s then
                        downlink_error_o <= '1';                    
                    end if;
                    
                    if unsigned(downLinkData_i(23 downto 16)) /= check_expected_cnter_g2_s then
                        downlink_error_o <= '1';
                    end if;
                    
                    if unsigned(downLinkData_i(31 downto 24)) /= check_expected_cnter_g3_s then
                        downlink_error_o <= '1';
                    end if;
                    
                end if;
                
                checker_rdy_s <= '1';
                
            end if;    
        end if;
        
    end process;

end behavioral;
--=================================================================================================--
--#################################################################################################--
--=================================================================================================--