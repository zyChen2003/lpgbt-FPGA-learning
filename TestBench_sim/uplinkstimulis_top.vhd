---- IEEE VHDL standard library:
--library ieee;
--use ieee.std_logic_1164.all;
--use ieee.numeric_std.all;

----=================================================================================================--
----#######################################   Entity   ##############################################--
----=================================================================================================--
--entity uplinkstimulis_top is
--   port (
--        uplink_txrdy_i                   : in  std_logic;
--        uplink_rxrdy_i                   : in  std_logic;
        
--        uplink_txclock_i                 : in  std_logic;
--        uplink_txen_i                    : in  std_logic;
--        uplink_rxclock_i                 : in  std_logic;
--        uplink_rxen_i                    : in  std_logic;
        
--        uplinkSelectDataRate_i           : in  std_logic;      -- '0': 5.12Gbps / '1': 10.24Gbps
--        uplinkSelectFEC_i                : in  std_logic;      -- '0': FEC5 / '1': FEC12
        
--        upLinkData0                      : out std_logic_vector(31 downto 0);
--        upLinkData1                      : out std_logic_vector(31 downto 0);
--        upLinkData2                      : out std_logic_vector(31 downto 0);
--        upLinkData3                      : out std_logic_vector(31 downto 0);
--        upLinkData4                      : out std_logic_vector(31 downto 0);
--        upLinkData5                      : out std_logic_vector(31 downto 0);
--        upLinkData6                      : out std_logic_vector(31 downto 0);
        
--        upLinkData                       : in  std_logic_vector(229 downto 0);
        
--        uplink_error_o                   : out std_logic
--   );   
--end uplinkstimulis_top;

----=================================================================================================--
----####################################   Architecture   ###########################################-- 
----=================================================================================================--

--architecture behavioral of uplinkstimulis_top is    
    
--    signal check_prev_cnter_g0_s       : unsigned(31 downto 0);
    
--    signal checker_rdy_s  : std_logic;
    
--begin                 --========####   Architecture Body   ####========-- 

--    uplinkGen_proc: process(uplink_txrdy_i, uplink_txclock_i)
--        variable cnter_g0       : unsigned(31 downto 0);
--    begin
    
--        if uplink_txrdy_i = '0' then
--            cnter_g0   := x"a472bc9e";
            
--            upLinkData0     <= x"00000000";
--            upLinkData1     <= x"00000000";
--            upLinkData2     <= x"00000000";
--            upLinkData3     <= x"00000000";
--            upLinkData4     <= x"00000000";
--            upLinkData5     <= x"00000000";
--            upLinkData6     <= x"00000000";
            
--        elsif rising_edge(uplink_txclock_i) then
        
--            if uplink_txen_i = '1' then
            
--                upLinkData0     <= std_logic_vector(cnter_g0);
--                upLinkData1     <= std_logic_vector(cnter_g0);
--                upLinkData2     <= std_logic_vector(cnter_g0);
--                upLinkData3     <= std_logic_vector(cnter_g0);
--                upLinkData4     <= std_logic_vector(cnter_g0);
--                upLinkData5     <= std_logic_vector(cnter_g0);
--                upLinkData6     <= std_logic_vector(cnter_g0);
                
--                if cnter_g0 = x"FFFFFFFF" then
--                    cnter_g0    := x"00000000";
--                else
--                    cnter_g0    := cnter_g0 + 1;
--                end if;
                
--            end if;
--        end if;
        
--    end process;
    
--    uplinkCheck_proc: process(uplink_rxrdy_i, uplink_rxclock_i)    
--        variable check_expected_cnter_g0_s       : unsigned(31 downto 0); 
--    begin
    
--        if uplink_rxrdy_i = '0' then
--            checker_rdy_s <= '0';
--            uplink_error_o <= '0';
            
--        elsif rising_edge(uplink_rxclock_i) then
        
--            if uplink_rxen_i = '1' then
            
--                -- Get Value
--                check_prev_cnter_g0_s  <= unsigned(x"0000" & upLinkData(15 downto 0));
                
--                -- Check value
--                if checker_rdy_s = '1' then
                
--                    if (uplinkSelectDataRate_i = '1' and check_prev_cnter_g0_s = x"FFFFFFFF") or (uplinkSelectDataRate_i = '0' and check_prev_cnter_g0_s = x"0000FFFF") then
--                        check_expected_cnter_g0_s  := x"00000000";
--                    else
--                        check_expected_cnter_g0_s  := check_prev_cnter_g0_s + 1;
--                    end if;
                    
--                    if uplinkSelectDataRate_i = '1' then
--                        if unsigned(upLinkData(31 downto 0)) /= check_expected_cnter_g0_s then
--                            uplink_error_o <= '1';
--                        end if;
                        
--                        if unsigned(upLinkData(63 downto 32)) /= check_expected_cnter_g0_s then
--                            uplink_error_o <= '1';                    
--                        end if;
                        
--                        if unsigned(upLinkData(95 downto 64)) /= check_expected_cnter_g0_s then
--                            uplink_error_o <= '1';
--                        end if;
                        
--                        if unsigned(upLinkData(127 downto 96)) /= check_expected_cnter_g0_s then
--                            uplink_error_o <= '1';
--                        end if;
                        
--                        if unsigned(upLinkData(159 downto 128)) /= check_expected_cnter_g0_s then
--                            uplink_error_o <= '1';
--                        end if;
                        
--                        if unsigned(upLinkData(191 downto 160)) /= check_expected_cnter_g0_s then
--                            uplink_error_o <= '1';
--                        end if;
                        
--                        if uplinkSelectFEC_i = '0' and unsigned(upLinkData(223 downto 192)) /= check_expected_cnter_g0_s then
--                            uplink_error_o <= '1';
--                        end if;
                    
--                    else
--                        if unsigned(upLinkData(15 downto 0)) /= check_expected_cnter_g0_s then
--                            uplink_error_o <= '1';
--                        end if;
                        
--                        if unsigned(upLinkData(31 downto 16)) /= check_expected_cnter_g0_s then
--                            uplink_error_o <= '1';                    
--                        end if;
                        
--                        if unsigned(upLinkData(47 downto 32)) /= check_expected_cnter_g0_s then
--                            uplink_error_o <= '1';
--                        end if;
                        
--                        if unsigned(upLinkData(63 downto 48)) /= check_expected_cnter_g0_s then
--                            uplink_error_o <= '1';
--                        end if;
                        
--                        if unsigned(upLinkData(79 downto 64)) /= check_expected_cnter_g0_s then
--                            uplink_error_o <= '1';
--                        end if;
                        
--                        if unsigned(upLinkData(95 downto 80)) /= check_expected_cnter_g0_s then
--                            uplink_error_o <= '1';
--                        end if;
                        
--                        if uplinkSelectFEC_i = '0' and unsigned(upLinkData(111 downto 96)) /= check_expected_cnter_g0_s then
--                            uplink_error_o <= '1';
--                        end if;
                        
--                    end if;
                    
--                end if;
                
--                checker_rdy_s <= '1';
                
--            end if;    
--        end if;
        
--    end process;

--end behavioral;
----=================================================================================================--
----#################################################################################################--
----=================================================================================================--


-- IEEE VHDL standard library:
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

--=================================================================================================--
--#######################################   Entity   ##############################################--
--=================================================================================================--
entity uplinkstimulis_top is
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
end uplinkstimulis_top;

--=================================================================================================--
--####################################   Architecture   ###########################################-- 
--=================================================================================================--

architecture behavioral of uplinkstimulis_top is    
    
    signal check_prev_cnter_g0_s       : unsigned(31 downto 0);
    signal check_prev_cnter_g1_s       : unsigned(31 downto 0);
    signal check_prev_cnter_g2_s       : unsigned(31 downto 0);
    signal check_prev_cnter_g3_s       : unsigned(31 downto 0);
    signal check_prev_cnter_g4_s       : unsigned(31 downto 0);
    signal check_prev_cnter_g5_s       : unsigned(31 downto 0);
    signal check_prev_cnter_g6_s       : unsigned(31 downto 0);
    
    signal checker_rdy_s  : std_logic;
    
begin                 --========####   Architecture Body   ####========-- 

    uplinkGen_proc: process(uplink_txrdy_i, uplink_txclock_i)
        variable cnter_g0       : unsigned(31 downto 0);
        variable cnter_g1       : unsigned(31 downto 0);
        variable cnter_g2       : unsigned(31 downto 0);
        variable cnter_g3       : unsigned(31 downto 0);
        variable cnter_g4       : unsigned(31 downto 0);
        variable cnter_g5       : unsigned(31 downto 0);
        variable cnter_g6       : unsigned(31 downto 0);
    begin
    
        if uplink_txrdy_i = '0' then
            cnter_g0   := x"000a0000";
            cnter_g1   := x"00000000";
            cnter_g2   := x"00000b00";
            cnter_g3   := x"00005000";
            cnter_g4   := x"03000000";
            cnter_g5   := x"00000006";
            cnter_g6   := x"00c00000";
            
            upLinkData0     <= x"00000000";
            upLinkData1     <= x"00000000";
            upLinkData2     <= x"00000000";
            upLinkData3     <= x"00000000";
            upLinkData4     <= x"00000000";
            upLinkData5     <= x"00000000";
            upLinkData6     <= x"00000000";
            
        elsif rising_edge(uplink_txclock_i) then
        
            if uplink_txen_i = '1' then
            
                if upLinkDataSel_i = '1' then
                    upLinkData0     <= std_logic_vector(cnter_g0);
                    upLinkData1     <= std_logic_vector(cnter_g1);
                    upLinkData2     <= std_logic_vector(cnter_g2);
                    upLinkData3     <= std_logic_vector(cnter_g3);
                    upLinkData4     <= std_logic_vector(cnter_g4);
                    upLinkData5     <= std_logic_vector(cnter_g5);
                    upLinkData6     <= std_logic_vector(cnter_g6);
                    
                else
                    upLinkData0     <= x"a739be8d";
                    upLinkData1     <= x"db98acbd";
                    upLinkData2     <= x"f24ade56";
                    upLinkData3     <= x"5a250fbc";
                    upLinkData4     <= x"82bca94d";
                    upLinkData5     <= x"baba548d";
                    upLinkData6     <= x"0986fac3";
                end if;    
                
                if cnter_g0 = x"FFFFFFFF" then
                    cnter_g0    := x"00000000";
                else
                    cnter_g0    := cnter_g0 + 1;
                end if;
                
                if cnter_g1 = x"FFFFFFFF" then
                    cnter_g1    := x"00000000";
                else
                    cnter_g1    := cnter_g1 + 1;
                end if;
                
                if cnter_g2 = x"FFFFFFFF" then
                    cnter_g2    := x"00000000";
                else
                    cnter_g2    := cnter_g2 + 1;
                end if;
                
                if cnter_g3 = x"FFFFFFFF" then
                    cnter_g3    := x"00000000";
                else
                    cnter_g3    := cnter_g3 + 1;
                end if;
                
                if cnter_g4 = x"FFFFFFFF" then
                    cnter_g4    := x"00000000";
                else
                    cnter_g4    := cnter_g4 + 1;
                end if;
                
                if cnter_g5 = x"FFFFFFFF" then
                    cnter_g5    := x"00000000";
                else
                    cnter_g5    := cnter_g5 + 1;
                end if;
                
                if cnter_g0 = x"FFFFFFFF" then
                    cnter_g6    := x"00000000";
                else
                    cnter_g6    := cnter_g6 + 1;
                end if;
                
            end if;
        end if;
        
    end process;
    
    uplinkCheck_proc: process(uplink_rxrdy_i, uplink_rxclock_i)    
        variable check_expected_cnter_g0_s       : unsigned(31 downto 0);
        variable check_expected_cnter_g1_s       : unsigned(31 downto 0);
        variable check_expected_cnter_g2_s       : unsigned(31 downto 0);
        variable check_expected_cnter_g3_s       : unsigned(31 downto 0);
        variable check_expected_cnter_g4_s       : unsigned(31 downto 0);
        variable check_expected_cnter_g5_s       : unsigned(31 downto 0);
        variable check_expected_cnter_g6_s       : unsigned(31 downto 0);        
    begin
    
        if uplink_rxrdy_i = '0' then
            checker_rdy_s <= '0';
            uplink_error_o <= '0';
            
        elsif rising_edge(uplink_rxclock_i) then
        
            if uplink_rxen_i = '1' then
            
                -- Get Value
                if uplinkSelectDataRate_i = '1' then
                    check_prev_cnter_g0_s  <= unsigned(upLinkData(31 downto 0));
                    check_prev_cnter_g1_s  <= unsigned(upLinkData(63 downto 32));
                    check_prev_cnter_g2_s  <= unsigned(upLinkData(95 downto 64));
                    check_prev_cnter_g3_s  <= unsigned(upLinkData(127 downto 96));
                    check_prev_cnter_g4_s  <= unsigned(upLinkData(159 downto 128));
                    check_prev_cnter_g5_s  <= unsigned(upLinkData(191 downto 160));
                    
                    if uplinkSelectFEC_i = '0' then
                        check_prev_cnter_g6_s  <= unsigned(upLinkData(223 downto 192));
                    else
                        check_prev_cnter_g6_s  <= x"00000000";
                    end if;
                
                else
                    check_prev_cnter_g0_s  <= unsigned(x"0000" & upLinkData(15 downto 0));
                    check_prev_cnter_g1_s  <= unsigned(x"0000" & upLinkData(31 downto 16));
                    check_prev_cnter_g2_s  <= unsigned(x"0000" & upLinkData(47 downto 32));
                    check_prev_cnter_g3_s  <= unsigned(x"0000" & upLinkData(63 downto 48));
                    check_prev_cnter_g4_s  <= unsigned(x"0000" & upLinkData(79 downto 64));
                    check_prev_cnter_g5_s  <= unsigned(x"0000" & upLinkData(95 downto 80));
                    
                    if uplinkSelectFEC_i = '0' then
                        check_prev_cnter_g6_s  <= unsigned(x"0000" & upLinkData(111 downto 96));
                    else
                        check_prev_cnter_g6_s  <= x"00000000";
                    end if;

                end if;
                
                -- Check value
                if checker_rdy_s = '1' then
                
                    if (uplinkSelectDataRate_i = '1' and check_prev_cnter_g0_s = x"FFFFFFFF") or (uplinkSelectDataRate_i = '0' and check_prev_cnter_g0_s = x"0000FFFF") then
                        check_expected_cnter_g0_s  := x"00000000";
                    else
                        check_expected_cnter_g0_s  := check_prev_cnter_g0_s + 1;
                    end if;
                
                    if (uplinkSelectDataRate_i = '1' and check_prev_cnter_g1_s = x"FFFFFFFF") or (uplinkSelectDataRate_i = '0' and check_prev_cnter_g1_s = x"0000FFFF") then
                        check_expected_cnter_g1_s  := x"00000000";
                    else
                        check_expected_cnter_g1_s  := check_prev_cnter_g1_s + 1;
                    end if;
                
                    if (uplinkSelectDataRate_i = '1' and check_prev_cnter_g2_s = x"FFFFFFFF") or (uplinkSelectDataRate_i = '0' and check_prev_cnter_g2_s = x"0000FFFF") then
                        check_expected_cnter_g2_s  := x"00000000";
                    else
                        check_expected_cnter_g2_s  := check_prev_cnter_g2_s + 1;
                    end if;
                
                    if (uplinkSelectDataRate_i = '1' and check_prev_cnter_g3_s = x"FFFFFFFF") or (uplinkSelectDataRate_i = '0' and check_prev_cnter_g3_s = x"0000FFFF") then
                        check_expected_cnter_g3_s  := x"00000000";
                    else
                        check_expected_cnter_g3_s  := check_prev_cnter_g3_s + 1;
                    end if;
                
                    if (uplinkSelectDataRate_i = '1' and check_prev_cnter_g4_s = x"FFFFFFFF") or (uplinkSelectDataRate_i = '0' and check_prev_cnter_g4_s = x"0000FFFF") then
                        check_expected_cnter_g4_s  := x"00000000";
                    else
                        check_expected_cnter_g4_s  := check_prev_cnter_g4_s + 1;
                    end if;
                
                    if (uplinkSelectDataRate_i = '1' and check_prev_cnter_g5_s = x"FFFFFFFF") or (uplinkSelectDataRate_i = '0' and check_prev_cnter_g5_s = x"0000FFFF") then
                        check_expected_cnter_g5_s  := x"00000000";
                    else
                        check_expected_cnter_g5_s  := check_prev_cnter_g5_s + 1;
                    end if;
                
                    if (uplinkSelectDataRate_i = '1' and check_prev_cnter_g6_s = x"FFFFFFFF") or (uplinkSelectDataRate_i = '0' and check_prev_cnter_g6_s = x"0000FFFF") then
                        check_expected_cnter_g6_s  := x"00000000";
                    else
                        check_expected_cnter_g6_s  := check_prev_cnter_g6_s + 1;
                    end if;
                    
                    if uplinkSelectDataRate_i = '1' then
                        if unsigned(upLinkData(31 downto 0)) /= check_expected_cnter_g0_s then
                            uplink_error_o <= '1';
                        end if;
                        
                        if unsigned(upLinkData(63 downto 32)) /= check_expected_cnter_g1_s then
                            uplink_error_o <= '1';                    
                        end if;
                        
                        if unsigned(upLinkData(95 downto 64)) /= check_expected_cnter_g2_s then
                            uplink_error_o <= '1';
                        end if;
                        
                        if unsigned(upLinkData(127 downto 96)) /= check_expected_cnter_g3_s then
                            uplink_error_o <= '1';
                        end if;
                        
                        if unsigned(upLinkData(159 downto 128)) /= check_expected_cnter_g4_s then
                            uplink_error_o <= '1';
                        end if;
                        
                        if unsigned(upLinkData(191 downto 160)) /= check_expected_cnter_g5_s then
                            uplink_error_o <= '1';
                        end if;
                        
                        if uplinkSelectFEC_i = '0' and unsigned(upLinkData(223 downto 192)) /= check_expected_cnter_g6_s then
                            uplink_error_o <= '1';
                        end if;
                    
                    else
                        if unsigned(upLinkData(15 downto 0)) /= check_expected_cnter_g0_s then
                            uplink_error_o <= '1';
                        end if;
                        
                        if unsigned(upLinkData(31 downto 16)) /= check_expected_cnter_g1_s then
                            uplink_error_o <= '1';                    
                        end if;
                        
                        if unsigned(upLinkData(47 downto 32)) /= check_expected_cnter_g2_s then
                            uplink_error_o <= '1';
                        end if;
                        
                        if unsigned(upLinkData(63 downto 48)) /= check_expected_cnter_g3_s then
                            uplink_error_o <= '1';
                        end if;
                        
                        if unsigned(upLinkData(79 downto 64)) /= check_expected_cnter_g4_s then
                            uplink_error_o <= '1';
                        end if;
                        
                        if unsigned(upLinkData(95 downto 80)) /= check_expected_cnter_g5_s then
                            uplink_error_o <= '1';
                        end if;
                        
                        if uplinkSelectFEC_i = '0' and unsigned(upLinkData(111 downto 96)) /= check_expected_cnter_g6_s then
                            uplink_error_o <= '1';
                        end if;
                        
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