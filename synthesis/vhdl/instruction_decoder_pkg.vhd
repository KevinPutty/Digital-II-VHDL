library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.alu_pkg.all;

package instruction_decoder_pkg is
  -- 状态定义
  type state_type is (iFetch, Mread, Execute, Mwrite);
  
  -- 指令类型分类
  type instruction_type is (BYTE_ORIENTED, BIT_ORIENTED, LLITERAL, CONTROL);
  
  -- 从14位指令提取ALU操作码和其他控制信息
  procedure decode_instruction(
    instruction : in  std_logic_vector(13 downto 0);
    op_code     : out std_logic_vector(4 downto 0);
    d_bit       : out std_logic;
    next_state  : out state_type;
    skip_check  : out boolean;
    inst_type   : out instruction_type
  );
  
  -- 从14位指令获取文件寄存器地址
  function get_file_address(
    instruction : std_logic_vector(13 downto 0);
    bank_bit    : std_logic
  ) return std_logic_vector;
  
  -- 从14位指令获取位选择位
  function get_bit_select(
    instruction : std_logic_vector(13 downto 0)
  ) return std_logic_vector;
  
  -- 从14位指令获取立即数值
  function get_literal(
    instruction : std_logic_vector(13 downto 0)
  ) return std_logic_vector;
  
  -- 获取目标地址（用于GOTO和CALL）
  function get_target_address(
    instruction : std_logic_vector(13 downto 0)
  ) return std_logic_vector;
  
  -- 处理字节操作指令的ALU输入设置
  procedure handle_byte_operation(
    op_code     : in  std_logic_vector(4 downto 0);
    mem_data_in : in  std_logic_vector(7 downto 0);
    --w_reg       : in  std_logic_vector(7 downto 0);
    MUX_S       : in  std_logic;
    alu_input1  : out std_logic_vector(7 downto 0);
    alu_input2  : out std_logic_vector(7 downto 0)
  );
  
  -- 处理位操作指令的ALU输入和跳过条件检查
  procedure handle_bit_operation(
    op_code      : in  std_logic_vector(4 downto 0);
    instruction  : in  std_logic_vector(13 downto 0);
    mem_data_in  : in  std_logic_vector(7 downto 0);
    skip_check   : in  boolean;
    MUX_S        : in  std_logic;
    alu_input1   : out std_logic_vector(7 downto 0);
    alu_input2   : out std_logic_vector(7 downto 0);
    skip_next    : out boolean
  );
  
  -- 处理字面值操作指令的ALU输入
  procedure handle_literal_operation(
    alu_input1_in : in  std_logic_vector(7 downto 0);
    --w_reg         : in  std_logic_vector(7 downto 0);
    MUX_S         : in  std_logic;
    alu_input1    : out std_logic_vector(7 downto 0);
    alu_input2    : out std_logic_vector(7 downto 0)
  );
  
  -- 处理控制指令的ALU输入和PC更新
  procedure handle_control_operation(
    op_code       : in  std_logic_vector(4 downto 0);
    instruction   : in  std_logic_vector(13 downto 0);
    MUX_S         : in  std_logic;
    alu_input1    : out std_logic_vector(7 downto 0);
    alu_input2    : out std_logic_vector(7 downto 0)
  );
  
  -- 根据指令类型和条件更新程序计数器
  procedure update_program_counter(
    inst_type      : in  instruction_type;
    op_code        : in  std_logic_vector(4 downto 0);
    instruction    : in  std_logic_vector(13 downto 0);
    skip_next      : in  boolean;
    pc_reg         : in  unsigned(12 downto 0);
    pclath         : in  std_logic_vector(4 downto 0);
    pc_new         : out unsigned(12 downto 0);
    skip_next_new  : out boolean
  );
  
  -- 检查是否写入STATUS寄存器并使用assert
  procedure check_status_write(
    d_bit     : in  std_logic;
    mem_addr  : in  std_logic_vector(7 downto 0)
  );
  
end package instruction_decoder_pkg;

package body instruction_decoder_pkg is
  
  procedure decode_instruction(
    instruction : in  std_logic_vector(13 downto 0);
    op_code     : out std_logic_vector(4 downto 0);
    d_bit       : out std_logic;
    next_state  : out state_type;
    skip_check  : out boolean;
    inst_type   : out instruction_type
  ) is
  begin
    -- 初始化输出
    op_code    := "11111";  -- 默认NOP
    d_bit      := '0';
    next_state := Execute;
    skip_check := false;
    inst_type  := BYTE_ORIENTED;
    
    -- 根据指令类型进行解码
    if instruction(13 downto 12) = "00" then
      -- 字节操作指令
      inst_type := BYTE_ORIENTED;
      -- 检查是否为RETURN指令 (00 0000 0000 1000)
      if instruction = "00000000001000" then
        op_code := "11001"; -- RETURN
        inst_type := CONTROL;
        next_state := Execute;
      else
        d_bit := instruction(7);

        case instruction(11 downto 8) is
        when "0111" => -- ADDWF
          op_code := "00000"; 
          next_state := Mread;
        
        when "0101" => -- ANDWF
          op_code := "00001";
          next_state := Mread;
        
        when "0001" => -- CLRF/CLRW
          if instruction(7) = '1' then
            op_code := "00010"; -- CLRF
          else
            op_code := "00011"; -- CLRW
          end if;
          next_state := Execute;
        
        when "1001" => -- COMF
          op_code := "00100";
          next_state := Mread;
        
        when "0011" => -- DECF
          op_code := "00101";
          next_state := Mread;
        
        when "1010" => -- INCF
          op_code := "00110";
          next_state := Mread;
        
        when "0100" => -- IORWF
          op_code := "00111";
          next_state := Mread;
        
        when "1000" => -- MOVF
          op_code := "01000";
          next_state := Mread;
        
        when "0000" => -- MOVWF/NOP
          if instruction(7) = '1' then
            op_code := "01001"; -- MOVWF
          else
            op_code := "11111"; -- NOP
          end if;
          next_state := Execute;
        
        when "1101" => -- RLF
          op_code := "01010";
          next_state := Mread;
        
        when "1100" => -- RRF
          op_code := "01011";
          next_state := Mread;
        
        when "0010" => -- SUBWF
          op_code := "01100";
          next_state := Mread;
        
        when "1110" => -- SWAPF
          op_code := "01101";
          next_state := Mread;
        
        when "0110" => -- XORWF
          op_code := "01110";
          next_state := Mread;

        when others =>
          op_code := "11111"; -- NOP
          next_state := Execute;
      end case;
	end if;
    
    elsif instruction(13 downto 12) = "01" then
      -- 位操作指令
      inst_type := BIT_ORIENTED;
      d_bit := '1'; -- 位操作总是写回文件寄存器
      next_state := Mread;
      
      case instruction(11 downto 10) is
        when "00" => -- BCF
          op_code := "01111";
        
        when "01" => -- BSF
          op_code := "10000";
        
        when "10" => -- BTFSC
          op_code := "01111"; -- 使用BCF操作
          skip_check := true;
        
        when "11" => -- BTFSS
          op_code := "10000"; -- 使用BSF操作
          skip_check := true;
        
        when others =>
          op_code := "11111"; -- NOP
      end case;
    
    elsif instruction(13 downto 12) = "11" then
      -- 字面值操作指令
      inst_type := LLITERAL;
      d_bit := '0'; -- 字面值操作结果总是写入W
      next_state := Execute;
      -- 检查是否为RETLW (11 01kk kkkk kkkk)
      if instruction(11 downto 10) = "01" then
        op_code := "11010"; -- RETLW
        inst_type := CONTROL;
      else
        case instruction(11 downto 8) is
          when "1110" => -- ADDLW
            op_code := "10001";
        
          when "1001" => -- ANDLW
            op_code := "10010";
        
          when "1000" => -- IORLW
            op_code := "10100";
        
          when "0000" => -- MOVLW
            op_code := "10101";
        
          when "1100" => -- SUBLW
            op_code := "10110";
        
          when "1010" => -- XORLW
            op_code := "10111";
        
          when "0001" => -- RETLW
            op_code := "11010"; -- RETLW
            inst_type := CONTROL;

          when others =>
            op_code := "11111"; -- NOP
        end case;
      end if;
    
    elsif instruction(13 downto 12) = "10" then
      -- 控制指令
      inst_type := CONTROL;
      next_state := Execute;
      
      if instruction(11) = '1' then
        -- GOTO
        op_code := "10011";
      elsif instruction(11) = '0' then
        -- CALL (10 0k kkkk kkkk kkkk)
        op_code := "11000";
      else
        op_code := "11111"; -- NOP
      end if;
    end if;
  end procedure decode_instruction;
  
  function get_file_address(
    instruction : std_logic_vector(13 downto 0);
    bank_bit    : std_logic
  ) return std_logic_vector is
  begin
    -- 文件寄存器地址在位6-0
    return bank_bit & instruction(6 downto 0);
  end function get_file_address;
  
  function get_bit_select(
    instruction : std_logic_vector(13 downto 0)
  ) return std_logic_vector is
  begin
    -- 位选择位在位9-7
    return instruction(9 downto 7);
  end function get_bit_select;
  
  function get_literal(
    instruction : std_logic_vector(13 downto 0)
  ) return std_logic_vector is
  begin
    -- 字面值在位7-0
    return instruction(7 downto 0);
  end function get_literal;
  
  function get_target_address(
    instruction : std_logic_vector(13 downto 0)
    ) return std_logic_vector is
    variable result : std_logic_vector(12 downto 0);
  begin
    -- GOTO/CALL目标地址在位10-0，PC<10:0> = k
    -- 注意：实际PC<12:11>应从PCLATH<4:3>加载，但这里我们返回11位地址
    -- PC<12:11>的设置将在DECODER实体中处理
    if instruction(13 downto 11) = "101" then -- GOTO
      result(10 downto 0) := instruction(10 downto 0);
      result(12 downto 11) := "00"; -- 这里暂时设为0
      return result;
    elsif instruction(13 downto 11) = "100" then -- CALL
      result(10 downto 0) := instruction(10 downto 0);
      result(12 downto 11) := "00"; -- 这里暂时设为0
      return result;
    end if;
  end function get_target_address;


  
  procedure handle_byte_operation(
    op_code     : in  std_logic_vector(4 downto 0);
    mem_data_in : in  std_logic_vector(7 downto 0);
    --w_reg       : in  std_logic_vector(7 downto 0);
    MUX_S       : in  std_logic;
    alu_input1  : out std_logic_vector(7 downto 0);
    alu_input2  : out std_logic_vector(7 downto 0)
  ) is
    variable operation : alu_operations;
  begin
    -- 获取操作类型
    operation := decode_opcode(op_code);
    --MUX_S ;
    
    -- 设置第一个输入
    --if op_code = "01001" then -- MOVWF
      --alu_input2 := w_reg;
    --else
      --alu_input2 := mem_data_in;
    --end if;
    
    -- 设置第二个输入
    --case operation is
      --when ADDWF | ANDWF | IORWF | SUBWF | XORWF =>
        --alu_input2 := w_reg;
      --when others =>
        --alu_input2 := (others => '0');
    --end case;
  end procedure handle_byte_operation;


  
  procedure handle_bit_operation(
    op_code      : in  std_logic_vector(4 downto 0);
    instruction  : in  std_logic_vector(13 downto 0);
    mem_data_in  : in  std_logic_vector(7 downto 0);
    skip_check   : in  boolean;
    MUX_S        : in  std_logic;
    alu_input1   : out std_logic_vector(7 downto 0);
    alu_input2   : out std_logic_vector(7 downto 0);
    skip_next    : out boolean
  ) is
    variable bit_pos : integer;
  begin
    skip_next := false;
    -- 获取位位置
    bit_pos := to_integer(unsigned(get_bit_select(instruction)));
    -- 检查跳过条件
    if skip_check then
      if (op_code = "01111" and mem_data_in(bit_pos) = '0') or -- BTFSC
         (op_code = "10000" and mem_data_in(bit_pos) = '1') then -- BTFSS
        skip_next := true;
      end if;
    end if;
  end procedure handle_bit_operation;


  
  procedure handle_literal_operation(
    alu_input1_in : in  std_logic_vector(7 downto 0);
    --w_reg         : in  std_logic_vector(7 downto 0);
    MUX_S         : in  std_logic;
    alu_input1    : out std_logic_vector(7 downto 0);
    alu_input2    : out std_logic_vector(7 downto 0)
  ) is
  begin
    --MUX_S := '0';
    -- 字面值操作，第一个输入已在iFetch阶段设置
    --alu_input1 := alu_input1_in;
    --alu_input2 := w_reg;
  end procedure handle_literal_operation;


  
  procedure handle_control_operation(
    op_code       : in  std_logic_vector(4 downto 0);
    instruction   : in  std_logic_vector(13 downto 0);
    MUX_S         : in  std_logic;
    alu_input1    : out std_logic_vector(7 downto 0);
    alu_input2    : out std_logic_vector(7 downto 0)
  ) is
    variable target_addr : std_logic_vector(12 downto 0);
  begin
    -- 控制指令处理
    if op_code = "10011" then -- GOTO
      target_addr := get_target_address(instruction);
      --alu_input1 := target_addr(7 downto 0);
      --alu_input2 := (others => '0');
    elsif op_code = "11000" then -- CALL
      target_addr := get_target_address(instruction);
      --alu_input1 := target_addr(7 downto 0);
      --alu_input2 := (others => '0');
    elsif op_code = "11001" then -- RETURN
      -- RETURN不需要特殊的ALU输入，Stack会提供返回地址
      --alu_input1 := (others => '0');
      --alu_input2 := (others => '0');
    elsif op_code = "11010" then -- RETLW
      -- RETLW将立即数加载到W寄存器
      --alu_input1 := get_literal(instruction);
      --alu_input2 := (others => '0');
    else
      -- 其他控制指令
      --alu_input1 := (others => '0');
      --alu_input2 := (others => '0');
    end if;
  end procedure handle_control_operation;


  
  procedure update_program_counter(
    inst_type      : in  instruction_type;
    op_code        : in  std_logic_vector(4 downto 0);
    instruction    : in  std_logic_vector(13 downto 0);
    skip_next      : in  boolean;
    pc_reg         : in  unsigned(12 downto 0);
    pclath         : in  std_logic_vector(4 downto 0);
    pc_new         : out unsigned(12 downto 0);
    skip_next_new  : out boolean
  ) is
    variable target_addr : std_logic_vector(12 downto 0);
  begin
    -- 初始化
    skip_next_new := false;
    
    -- 更新程序计数器
    if inst_type = CONTROL then
      if instruction(13 downto 11) = "101" then -- GOTO
        -- GOTO指令处理
        -- 设置PC<10:0> = k
        target_addr(10 downto 0) := instruction(10 downto 0);
        -- 设置PC<12:11> = PCLATH<4:3>
        target_addr(12 downto 11) := pclath(4 downto 3);
        pc_new := unsigned(target_addr);
      elsif instruction(13 downto 11) = "100" then -- CALL
        -- CALL指令处理 - PC将由Stack模块处理
        -- 此处仅设置目标地址
        target_addr(10 downto 0) := instruction(10 downto 0);
        target_addr(12 downto 11) := pclath(4 downto 3);
        pc_new := unsigned(target_addr);
        
      elsif op_code = "11001" or op_code = "11010" then -- RETURN or RETLW
        -- RETURN/RETLW指令处理 - PC将由Stack模块处理
        -- 这里设置为当前PC+1作为默认值
        pc_new := pc_reg + 1;
      else
        -- 其他控制指令
        pc_new := pc_reg + 1;
      end if;
    else
      -- 正常指令或跳过
      if skip_next then
        pc_new := pc_reg + 2;
      else
        pc_new := pc_reg + 1;
      end if;
    end if;
  end procedure update_program_counter;
  
  procedure check_status_write(
    d_bit     : in  std_logic;
    mem_addr  : in  std_logic_vector(7 downto 0)
  ) is
  begin
    -- 检查是否写入STATUS寄存器
    if d_bit = '1' and mem_addr(7 downto 0) = x"03" then
      assert false
        report "Writing to STATUS register - normal status update is overridden"
        severity note;
    end if;
  end procedure check_status_write;
  
end package body instruction_decoder_pkg;
