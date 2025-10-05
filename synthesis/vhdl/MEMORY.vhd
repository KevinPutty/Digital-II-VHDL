library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MEMORY is
    port (
        ram_address    : in  std_logic_vector(7 downto 0);  -- Read address
        ram_input      : in  std_logic_vector(7 downto 0);  -- Data input
        ram_status_in  : in  std_logic_vector(2 downto 0);
        pin_A_input    : in  std_logic_vector(4 downto 0);
        pin_B_input    : in  std_logic_vector(7 downto 0);
        clk            : in  std_logic;
        reset          : in  std_logic;
        rd             : in  std_logic;  -- Read
        wr             : in  std_logic;  -- Write
        PC             : in  std_logic_vector(12 downto 0);  -- Input PC word
        pin_A_output   : out std_logic_vector(4 downto 0);
        pin_B_output   : out std_logic_vector(7 downto 0);
        ram_output     : out std_logic_vector(7 downto 0);
        ram_status_out : out std_logic_vector(7 downto 0);
        PCLATH         : out std_logic_vector(4 downto 0)
    );
end entity MEMORY;

architecture rtl of MEMORY is
    constant status_03h : integer := 3;
    constant status_83h : integer := 131;
    type mem_array is array (0 to 255) of std_logic_vector(7 downto 0);  -- Memory bank, 256 in total
    signal memory : mem_array;
    signal TEMP : std_logic_vector(7 downto 0);
begin

    process (clk, reset) is
        variable tempstatus : integer;
    begin
        if reset = '1' then
            -- Reset all to zero
            memory <= (others => (others => '0'));
            -- Status initial
            ram_status_out <= "00000000";
            -- Initial value for read bus
            ram_output <= (others => '0');
            TEMP <= "00000000";
            pin_B_output <= (others => '0');
            pin_A_output <= (others => '0');
        elsif rising_edge(clk) then
            if rd = '1' then
                -- Read from memory
                ram_output <= memory(to_integer(unsigned(ram_address)));
                TEMP <= memory(status_03h)(7 downto 0);
                ram_status_out <= TEMP;

-----------------------------------------------------------
                for i in 0 to 4 loop
                    if memory(133)(i) = '0' then
                        -- If TRISA bit is 0, set PORTA bit
                        pin_A_output(i) <= memory(5)(i);
                    end if;
                end loop;
                for j in 0 to 7 loop
                    if memory(134)(j) = '0' then
                        -- If TRISA bit is 0, set PORTA bit
                        pin_B_output(j) <= memory(6)(j);
                    elsif memory(134)(j) = '1' then
                        -- Else, update PORTB input value
                        memory(6)(j) <= pin_B_input(j);
                    end if;
                end loop;
-------------------------------------------------------------

            elsif wr = '1' then
                memory(to_integer(unsigned(ram_address))) <= ram_input;
                tempstatus := to_integer(unsigned(ram_address));

--------------------------------------------------------------
                for i in 0 to 4 loop
                    if memory(133)(i) = '1' then
                        -- Else, don't change PORTA bit
                        memory(5)(i) <= pin_A_input(i);
                    end if;
                end loop;
---------------------------------------------------------------

                if (tempstatus = status_03h or tempstatus = status_83h) then
                    -- Special cases for updating STATUS register
                    TEMP <= ram_input;
                    memory(3)(7 downto 0) <= TEMP;
                    memory(131)(7 downto 0) <= TEMP;
                    ram_status_out <= ram_input;
                end if;
                if memory(3)(4) = '0' then
                    -- Lower PC bits writable, higher PCLATH not directly writable and readable
                    memory(2) <= PC(7 downto 0);
                    memory(10)(4 downto 0) <= PC(12 downto 8);
                    PCLATH <= PC(12 downto 8);
                else
                    -- Lower PC bits writable, higher PCLATH not directly writable and readable
                    memory(130) <= PC(7 downto 0);
                    memory(138)(4 downto 0) <= PC(12 downto 8);
                    PCLATH <= PC(12 downto 8);
                end if;
                for j in 0 to 7 loop
                    if memory(134)(j) = '1' then
                        -- Update PORTB input value
                        memory(6)(j) <= pin_B_input(j);
                    end if;
                end loop;
            end if;
        end if;
    end process;

end architecture;

