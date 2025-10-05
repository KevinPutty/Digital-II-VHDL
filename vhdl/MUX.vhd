library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

-- Entity definition
entity MUX is
    Port (
        A : in  std_logic_vector(7 downto 0);  -- 8-bit input vector A
        B : in  std_logic_vector(7 downto 0);  -- 8-bit input vector B
        S : in  std_logic;                     -- Selector signal
        Q : out std_logic_vector(7 downto 0)   -- 8-bit output vector
    );
end entity MUX;

-- Behavioral architecture
architecture behavioral of MUX is
begin
    -- Process implementing multiplexer functionality
    mux_process: process(A, B, S)
    begin
        if (S = '0') then
            Q <= B;  -- Select input B when S is 0
        else
            Q <= A;  -- Select input A when S is 1
        end if;
    end process mux_process;
end architecture behavioral;
