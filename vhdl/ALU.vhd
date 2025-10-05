library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.alu_pkg.all;

entity ALU is
  port (
    input1     : in std_logic_vector(7 downto 0);
    input2     : in std_logic_vector(7 downto 0);
    opcode     : in std_logic_vector(4 downto 0);
    bit_select : in std_logic_vector(2 downto 0);
    status_in  : in std_logic_vector(2 downto 0);
    result     : out std_logic_vector(7 downto 0);
    status     : out std_logic_vector(2 downto 0)
  );
end ALU;

architecture rtl of ALU is
begin
  process(input1, input2, opcode, bit_select, status_in)
    variable operation : alu_operations;
    variable temp_result : std_logic_vector(8 downto 0);
    variable temp_status : std_logic_vector(2 downto 0);
  begin

    operation := decode_opcode(opcode);

    temp_result := execute_operation(operation, input1, input2, bit_select, status_in);

    temp_status := update_status(operation, temp_result, input1, input2, status_in);

    result <= temp_result(7 downto 0);
    status <= temp_status;
  end process;
end rtl;
