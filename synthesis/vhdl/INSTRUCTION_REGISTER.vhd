----INSTRCUTION_REGISTER-----
library ieee;
use ieee.numeric_std.all;
use ieee.std_logic_1164.all;

entity INSTRUCTION_REGISTER is
    port (
        clk : in std_logic; 
        reset  : in  std_logic;                                      
        INS_enable :  in std_logic; 
        INS_in: in std_logic_vector(13 downto 0);              
        INS_out: out std_logic_vector(13 downto 0)                
    );
end entity INSTRUCTION_REGISTER;

architecture rtl of INSTRUCTION_REGISTER is
 
begin
    process (clk, reset, INS_enable)
    begin
      if rising_edge(clk)then
	  INS_out <= INS_in;
      end if;
    end process;
end architecture;
