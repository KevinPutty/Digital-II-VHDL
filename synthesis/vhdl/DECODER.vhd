library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.alu_pkg.all;
use work.instruction_decoder_pkg.all;

entity DECODER is
  port(
    -- 输入信号
    clk          : in  std_logic;
    reset        : in  std_logic;
    instruction  : in  std_logic_vector(13 downto 0);
    mem_data_in  : in  std_logic_vector(7 downto 0);
    alu_result   : in  std_logic_vector(7 downto 0);
    status_in    : in  std_logic_vector(2 downto 0);
    pclath_in    : in  std_logic_vector(4 downto 0);
    stack_data_out : in  std_logic_vector(12 downto 0);  -- 从Stack获取的返回地址
    
    -- 输出信号
    pc_out       : out std_logic_vector(12 downto 0);
    mem_addr     : out std_logic_vector(7 downto 0);
    mem_data_out : out std_logic_vector(7 downto 0);
    mem_write    : out std_logic;
    mem_read     : out std_logic;
    --w_reg_out    : out std_logic_vector(7 downto 0);
    W_enable	 : out std_logic;  -- Write Enable Flag for W Register
    alu_opcode   : out std_logic_vector(4 downto 0);
    alu_input1   : out std_logic_vector(7 downto 0);
    --alu_input2   : out std_logic_vector(7 downto 0);
    alu_bit_sel  : out std_logic_vector(2 downto 0);
    current_state: out string(1 to 7);  -- 当前状态（用于仿真）

    -- MUX控制信号
    MUX_B        : out std_logic_vector(7 downto 0);    -- Instruction(7-0) to MUX
    MUX_S        : out std_logic;    -- S of MUX
    
    -- Stack控制信号
    stack_push   : out std_logic;  -- 堆栈压入信号
    stack_pop    : out std_logic;  -- 堆栈弹出信号
    stack_data_in: out std_logic_vector(12 downto 0);  -- 发送到Stack的数据
    stack_enable : out std_logic;   -- 堆栈使能信号

    -- INS_Reg控制信号
    INS_enable   : out std_logic
  );
end entity DECODER;

architecture rtl of DECODER is
  -- 内部信号
  signal state      : state_type := iFetch;
  signal w_reg      : std_logic_vector(7 downto 0) := (others => '0');
  signal pc_reg     : unsigned(12 downto 0) := (others => '0');
  signal d_bit      : std_logic := '0';
  signal skip_next  : boolean := false;
  signal op_code    : std_logic_vector(4 downto 0) := (others => '0');
  signal skip_check : boolean := false;
  signal inst_type  : instruction_type := BYTE_ORIENTED;
  
  -- 新增信号：存储当前处理的指令
  signal current_instruction : std_logic_vector(13 downto 0) := (others => '0');
  
  -- 增加状态内阶段控制
  signal execute_stage : integer range 0 to 1 := 0;
  --signal mwrite_stage : integer range 0 to 1 := 0;
  
begin
  -- W寄存器输出
  --w_reg_out <= w_reg;
  
  -- 更新当前状态字符串（用于仿真）
  process(state, execute_stage)
  begin
    case state is
      when iFetch  => current_state <= "iFetch ";
      when Mread   => current_state <= "Mread  ";
      when Execute => 
        if execute_stage = 0 then
          current_state <= "Exec-0 ";
        else
          current_state <= "Exec-1 ";
        end if;
      when Mwrite  => current_state <= "Mwrite ";
        --if mwrite_stage = 0 then
          --current_state <= "Mwrit-0";
        --else
          --current_state <= "Mwrit-1";
        --end if;
    end case;
  end process;
  
  -- 状态机进程
  process(clk, reset)
    variable bank_bit : std_logic := '0';
    variable next_state : state_type;
    variable op_code_var : std_logic_vector(4 downto 0);
    variable d_bit_var : std_logic;
    variable skip_check_var : boolean;
    variable inst_type_var : instruction_type;
    variable alu_in1_temp, alu_in2_temp : std_logic_vector(7 downto 0);
    variable pc_temp : unsigned(12 downto 0);
    variable skip_temp : boolean;
    variable pclath_var : std_logic_vector(4 downto 0);
  begin
    if reset = '1' then
      -- 复位状态
      state <= iFetch;
      execute_stage <= 0;
      --mwrite_stage <= 0;
      pc_reg <= (others => '0');
      mem_write <= '0';
      mem_read <= '0';
      skip_next <= false;
      pc_out <= (others => '0');
      current_instruction <= (others => '0');

      -- 复位W寄存器控制信号
      MUX_B <= (others => '0');
      MUX_S <= '0';

      -- 复位W寄存器控制信号
      W_enable <= '0';--w_reg <= (others => '0');
      
      -- 复位Stack控制信号
      stack_push <= '0';
      stack_pop <= '0';
      stack_data_in <= (others => '0');
      stack_enable <= '0';

      -- 复位INS_Reg控制信号
      INS_enable <= '0';
      
    elsif rising_edge(clk) then
      -- 默认情况下，关闭控制信号
      stack_push <= '0';
      stack_pop <= '0';
      stack_enable <= '0';
      
      -- 状态机
      case state is
        -- iFetch状态：获取并解码指令
        when iFetch =>
          -- 复位控制信号
          mem_write <= '0';
          mem_read <= '0';
          execute_stage <= 0;
          --mwrite_stage <= 0;
	  W_enable <= '0';
          INS_enable <= '0';
          
          -- 存储当前指令
          current_instruction <= instruction;
          
          -- 将bank选择位从状态寄存器提取
          bank_bit := status_in(2); -- 假设RP0位于status_in(2)
          
          -- 使用包中的decode_instruction过程
          decode_instruction(instruction, op_code_var, d_bit_var, next_state, skip_check_var, inst_type_var);
          
          -- 立即更新所有控制信号
          op_code <= op_code_var;
          d_bit <= d_bit_var;
          skip_check <= skip_check_var;
          inst_type <= inst_type_var;
          
          -- 关键点：立即设置ALU操作码
          alu_opcode <= op_code_var;  -- 直接使用解码得到的操作码
          
          -- 根据指令类型处理地址和操作数
          case inst_type_var is  -- 使用变量而不是信号
            when BYTE_ORIENTED =>
              mem_addr <= get_file_address(instruction, bank_bit);
              
            when BIT_ORIENTED =>
              mem_addr <= get_file_address(instruction, bank_bit);
              alu_bit_sel <= get_bit_select(instruction);
              
            when LLITERAL =>
              --alu_input1 <= get_literal(instruction);
	      -- It seems that the mux should be switched one cycle ahead, otherwise the literal cannot be read to alu_input1.
              MUX_S <= '0';
              MUX_B <= instruction(7 downto 0);
              
            when CONTROL =>
              -- 控制指令处理（空）
              null;
          end case;
          
          -- 更新状态
          state <= next_state;
          





        -- Mread状态：从内存读取操作数
        when Mread =>
          -- 激活内存读取
          mem_read <= '1';

          case inst_type is
            when BYTE_ORIENTED =>
              MUX_S <= '0';
              MUX_B <= instruction(7 downto 0);
            when BIT_ORIENTED =>
              MUX_S <= '0';
              MUX_B <= instruction(7 downto 0);
            when LLITERAL =>
              MUX_S <= '0';
              MUX_B <= instruction(7 downto 0);    
            when CONTROL =>
              MUX_S <= '0';
              MUX_B <= instruction(7 downto 0);
            end case;

          state <= Execute;




          -- 根据指令类型和d_bit设置MUX_S
          --if inst_type = BYTE_ORIENTED or inst_type = BIT_ORIENTED then
            -- 对于字节操作和位操作指令，根据d_bit设置MUX_S
            --if d_bit = '1' then
              -- 结果写入文件寄存器
              --MUX_S <= '1';  -- 选择MUX_A(RIGHT)输入
            --else
              -- 结果写入W寄存器
              --MUX_S <= '0';  -- 选择默认输入(LEFT)
            --end if;
          --elsif inst_type = LLITERAL or 
                --(inst_type = CONTROL and (op_code = "10011" or op_code = "11000" or op_code = "11010")) then
            -- 对于字面值操作和特定控制指令，选择MUX_A
            --MUX_S <= '1';
          --else
            -- 其他情况
            --MUX_S <= '0';
          --end if;

          






        -- Execute状态：执行操作
        when Execute =>
          -- 第一阶段：初始化处理
          if execute_stage = 0 then
            -- 关闭内存读取
            mem_read <= '0';
            
            -- 根据指令类型设置ALU输入，使用包中的处理函数
            -- 注意：这里使用current_instruction而不是instruction
            case inst_type is
              when BYTE_ORIENTED =>
                handle_byte_operation(op_code, mem_data_in, MUX_S, alu_in1_temp, alu_in2_temp);
              when BIT_ORIENTED =>
                handle_bit_operation(op_code, current_instruction, mem_data_in, skip_check, MUX_S, alu_in1_temp, alu_in2_temp, skip_temp);
                skip_next <= skip_temp;
              when LLITERAL =>
                handle_literal_operation(alu_input1, MUX_S, alu_in1_temp, alu_in2_temp);

                
              when CONTROL =>
                -- 针对CALL指令，准备堆栈数据
                if op_code = "11000" then -- CALL
                  -- 将PC+1保存到堆栈，作为返回地址
                  stack_data_in <= std_logic_vector(pc_reg + 1);
                  stack_enable <= '1';
                  stack_push <= '1';
                  -- 直接进入下一状态
                  execute_stage <= 0;
                  state <= Mwrite;
                elsif op_code = "11001" or op_code = "11010" then -- RETURN or RETLW
                  -- 从堆栈弹出返回地址
                  stack_enable <= '1';
                  stack_pop <= '1';
                  -- 进入第二阶段等待stack_data_out更新
                  execute_stage <= 1;
                  -- 不进入下一个状态
                else
                  -- 其他控制指令
                  --handle_control_operation(op_code, current_instruction, MUX_S, alu_in1_temp, alu_in2_temp);
                  --alu_input1 <= alu_in1_temp;
                  --alu_input2 <= alu_in2_temp;
                  -- 直接进入下一状态
                  execute_stage <= 0;
                  state <= Mwrite;
                end if;
            end case;
            
            -- 非控制指令直接进入下一状态
            if execute_stage = 1 or (inst_type /= CONTROL or (op_code /= "11001" and op_code /= "11010")) then
    	      --ram_status_in <= ram_status_out(7 downto 3) & alu_status;
              execute_stage <= 0;
              state <= Mwrite;
            end if;
          else
            -- 第二阶段：完成堆栈操作
            -- 关闭堆栈控制信号
            stack_enable <= '0';
            stack_pop <= '0';
            
            -- 进入Mwrite状态
            execute_stage <= 0;
            state <= Mwrite;
          end if;
          





        -- Mwrite状态：写入结果并更新程序计数器
        when Mwrite =>

          INS_enable <= '1';

          -- 根据指令类型处理结果写入
          case inst_type is
            when BYTE_ORIENTED =>
              if d_bit = '0' then
                MUX_S <= '0';
                W_enable <= '1';
                mem_data_out <= alu_result;
                mem_write <= '1';
	      else
		MUX_S <= '1';
		W_enable <= '1';
                mem_data_out <= alu_result;
                mem_write <= '1';
              end if;
            when BIT_ORIENTED =>
                MUX_S <= '1';
                W_enable <= '0';
                mem_data_out <= alu_result;
                mem_write <= '1';
            when CONTROL =>
              -- 控制指令处理
              if op_code = "11010" then -- RETLW
                -- RETLW将立即数加载到W寄存器
                W_enable <= '1';--w_reg <= alu_result;
              end if;          
            when others =>
              -- 非控制指令处理
              if d_bit = '0' then
                -- 结果写入W寄存器
                W_enable <= '1';
              else
                -- 结果写入文件寄存器
                mem_data_out <= alu_result;
                mem_write <= '1';
              end if;           
              -- 检查STATUS寄存器写入
              check_status_write(d_bit, mem_addr);
          end case;
          
          -- 将pclath_in端口值赋给本地变量
          pclath_var := pclath_in;
          
          -- 更新程序计数器
          if op_code = "11001" or op_code = "11010" then -- RETURN or RETLW
            -- 从堆栈获取返回地址
            pc_reg <= unsigned(stack_data_out);
          else
            -- 正常更新PC
            update_program_counter(inst_type, op_code, current_instruction, skip_next, pc_reg, pclath_var, pc_temp, skip_temp);
            pc_reg <= pc_temp;
            skip_next <= skip_temp;
          end if;
          
          -- 输出PC值
          pc_out <= std_logic_vector(pc_reg);
          
          state <= iFetch;
      end case;
    end if;
  end process;
  
end architecture rtl;
