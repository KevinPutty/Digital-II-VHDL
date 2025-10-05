----W_REGISTER-----
library ieee;
use ieee.std_logic_1164.all;

entity W_REGISTER is
    port (
        clk : in std_logic; 
        reset  : in  std_logic;                                      
        W_enable :  in std_logic; 
        W_in: in std_logic_vector(7 downto 0);              
        W_out: out std_logic_vector(7 downto 0)                
    );
end entity W_REGISTER;

architecture rtl of W_REGISTER is
 
begin
    
    process (clk, reset,W_enable)
    begin
        if reset = '1' then
            W_out <= "00000000";
        elsif rising_edge(clk) then
	if (W_enable = '1') then
            W_out <= W_in;
end if;
        end if;
    end process;
    
end architecture;
