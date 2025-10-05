library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package alu_pkg is
  type alu_operations is (NOP, ADDWF, ANDWF, CLRF, CLRW, COMF, DECF, INCF, IORWF, MOVF, 
                          MOVWF, RLF, RRF, SUBWF, SWAPF, XORWF, BCF, BSF, ADDLW, ANDLW, 
                          GOTO, IORLW, MOVLW, SUBLW, XORLW, CALL, RETURNN, RETLW);
                          
  -- decode the operation codes
  function decode_opcode(opcode: std_logic_vector(4 downto 0)) return alu_operations;
                          
  -- update status register
  function update_status(
    operation    : in alu_operations;
    result       : in std_logic_vector(8 downto 0);  -- 9位结果，包含进位
    input1       : in std_logic_vector(7 downto 0);
    input2       : in std_logic_vector(7 downto 0);
    status_in    : in std_logic_vector(2 downto 0)
  ) return std_logic_vector;
  
  -- ALU operation
  function execute_operation(
    operation    : in alu_operations;
    input1       : in std_logic_vector(7 downto 0);
    input2       : in std_logic_vector(7 downto 0);
    bit_select   : in std_logic_vector(2 downto 0);
    status_in    : in std_logic_vector(2 downto 0)
  ) return std_logic_vector;
end package alu_pkg;

package body alu_pkg is
  function decode_opcode(opcode: std_logic_vector(4 downto 0)) return alu_operations is
  begin
    case opcode is
      when "00000" => return ADDWF;
      when "00001" => return ANDWF;
      when "00010" => return CLRF;
      when "00011" => return CLRW;
      when "00100" => return COMF;
      when "00101" => return DECF;
      when "00110" => return INCF;
      when "00111" => return IORWF;
      when "01000" => return MOVF;
      when "01001" => return MOVWF;
      when "01010" => return RLF;
      when "01011" => return RRF;
      when "01100" => return SUBWF;
      when "01101" => return SWAPF;
      when "01110" => return XORWF;
      when "01111" => return BCF;
      when "10000" => return BSF;
      when "10001" => return ADDLW;
      when "10010" => return ANDLW;
      when "10011" => return GOTO;
      when "10100" => return IORLW;
      when "10101" => return MOVLW;
      when "10110" => return SUBLW;
      when "10111" => return XORLW;
      when "11000" => return CALL;     -- 新增CALL操作码
      when "11001" => return RETURNN;  -- 新增RETURN操作码
      when "11010" => return RETLW;    -- 新增RETLW操作码
      when others => return NOP;
    end case;
  end function;

  function execute_operation(
    operation    : in alu_operations;
    input1       : in std_logic_vector(7 downto 0);
    input2       : in std_logic_vector(7 downto 0);
    bit_select   : in std_logic_vector(2 downto 0);
    status_in    : in std_logic_vector(2 downto 0)
  ) return std_logic_vector is
    variable result : std_logic_vector(8 downto 0); -- 9位，包含进位
    variable bit_pos : integer;
    variable unsigned_input1 : unsigned(8 downto 0);
    variable unsigned_input2 : unsigned(8 downto 0);
    variable add_result, sub_result : unsigned(8 downto 0);
  begin
    unsigned_input1 := '0' & unsigned(input1);
    unsigned_input2 := '0' & unsigned(input2);
    
    case operation is
      when ADDWF | ADDLW =>
        add_result := unsigned_input1 + unsigned_input2;
        result := std_logic_vector(add_result);
      
      when ANDWF | ANDLW =>
        result := '0' & (input1 and input2);
      
      when CLRF | CLRW =>
        result := "000000000";
      
      when COMF =>
        result := '0' & (not input1);
      
      when DECF =>
        if unsigned(input1) = 0 then
          result := '0' & x"FF"; -- to 255
        else
          result := '0' & std_logic_vector(unsigned(input1) - 1);
        end if;
      
      when INCF =>
        if unsigned(input1) = 255 then
          result := "000000000"; -- to 0
        else
          result := '0' & std_logic_vector(unsigned(input1) + 1);
        end if;
      
      when IORWF | IORLW =>
        result := '0' & (input1 or input2);
      
      when MOVF =>
        result := '0' & input1;

      when MOVWF =>
        result := '0' & input2;
      
      when GOTO | MOVLW | CALL | RETURNN =>
        result := '0' & input1;
        
      when RETLW =>
        -- RETLW将立即数加载到W寄存器
        result := '0' & input1;
      
      when RLF =>
        result(8) := input1(7);
        result(7 downto 1) := input1(6 downto 0);
        result(0) := status_in(0);
      
      when RRF =>
        result(8) := input1(0);
        result(7) := status_in(0);
        result(6 downto 0) := input1(7 downto 1);
      
      when SUBWF | SUBLW =>
        sub_result := unsigned_input1 - unsigned_input2;
        result := std_logic_vector(sub_result);
      
      when SWAPF =>
        result := '0' & input1(3 downto 0) & input1(7 downto 4);
      
      when XORWF | XORLW =>
        result := '0' & (input1 xor input2);
      
      when BCF =>
        bit_pos := to_integer(unsigned(bit_select));
        result := '0' & input1;
        result(bit_pos) := '0';
      
      when BSF =>
        bit_pos := to_integer(unsigned(bit_select));
        result := '0' & input1;
        result(bit_pos) := '1';
      
      when NOP =>
        result := '0' & input1;
      
      when others =>
        result := (others => '0');
    end case;
    
    return result;
  end function;

  function update_status(
    operation    : in alu_operations;
    result       : in std_logic_vector(8 downto 0);
    input1       : in std_logic_vector(7 downto 0);
    input2       : in std_logic_vector(7 downto 0);
    status_in    : in std_logic_vector(2 downto 0)
  ) return std_logic_vector is
    variable status_out : std_logic_vector(2 downto 0);
  begin
    
    status_out := status_in;
    
    -- Zero
    case operation is
      when ADDWF | ANDWF | CLRF | CLRW | COMF | DECF | INCF | IORWF | MOVF |
           SUBWF | XORWF | ADDLW | ANDLW | IORLW | SUBLW | XORLW | RETLW =>
        -- bit 2 (Z): if result is 0, set to 1
        if result(7 downto 0) = "00000000" then
          status_out(2) := '1';
        else
          status_out(2) := '0';
        end if;
      
      when others =>
        null;
    end case;
    
    -- Digit Carry/Borrow
    case operation is
      when ADDWF | ADDLW =>
        if (input1(3) = '1' and input2(3) = '1') or
           (input1(3) = '1' and result(4) = '0') or
           (input2(3) = '1' and result(4) = '0') then
          status_out(1) := '1';
        else
          status_out(1) := '0';
        end if;

      when SUBWF | SUBLW =>
        if (input1(3) = '0' and input2(3) = '1') or
           (input1(3) = '0' and result(4) = '0') or
           (input2(3) = '1' and result(4) = '0') then
          status_out(1) := '1';
        else
          status_out(1) := '0';
        end if;

      when others =>
        null;
    end case;
    
    -- Carry/Borrow
    case operation is
      when ADDWF | ADDLW =>
        status_out(0) := result(8);

      when SUBWF | SUBLW =>
        status_out(0) := not result(8);
      
      when RLF =>
        status_out(0) := input1(7);
      
      when RRF =>
        status_out(0) := input1(0);
      
      when others =>
        null;
    end case;
    
    return status_out;
  end function;
end package body;
