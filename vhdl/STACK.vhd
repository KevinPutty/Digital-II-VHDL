library ieee;
use ieee.std_logic_1164.all;
--use ieee.std_logic_unsigned.all;
use ieee.numeric_std.all;

entity STACK is
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;
        data_in      : in  std_logic_vector(12 downto 0);  -- Data input is 13 bits (PC), tos_in
        push         : in  std_logic;                    -- Push signal
        pop          : in  std_logic;                    -- Pop signal
        PC_in        : in  std_logic_vector(12 downto 0); -- Data input is 13 bits (PC), tos_in
        data_out     : out std_logic_vector(12 downto 0); -- Data output
        stack_enable : in  std_logic
    );
end STACK;

architecture rtl of STACK is
    type stack_array is array (0 to 7) of std_logic_vector(12 downto 0); -- Define the stack array of depth 8 and width 13
    signal stack_1 : stack_array; -- Stack signal
    signal sp    : integer range 0 to 7 := 0; -- Stack pointer
begin
    process(clk, reset)
        variable temp : std_logic_vector(12 downto 0) := (others => '0');
    begin
        if reset = '1' then
            sp <= 0; -- Reset the stack pointer
        elsif rising_edge(clk) then
            if push = '1' and sp < 7 and stack_enable = '1' then
                temp := data_in;
                stack_1(sp) <= data_in; -- Push data onto the stack
                sp <= sp + 1; -- Increment the stack pointer
            elsif pop = '1' and sp > 0 and stack_enable = '1' then
                sp <= sp - 1; -- Decrement the stack pointer
                data_out <= temp; -- Output the top of the stack
                temp := stack_1(sp);
            elsif pop = '1' and sp = 0 and stack_enable = '1' then
                data_out <= std_logic_vector(unsigned(PC_in) + 1);
            end if;
        end if;
    end process;
end rtl;

