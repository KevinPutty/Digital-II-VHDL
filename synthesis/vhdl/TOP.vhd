-- Import necessary libraries
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.alu_pkg.all;
use work.instruction_decoder_pkg.all;

-- Top-level entity declaration
entity TOP is
    port (
        -- INPUTS
        reset          : in std_logic;                     -- Reset signal
        clk            : in std_logic;                     -- Clock signal
        instruction    : in std_logic_vector(13 downto 0); -- Instruction word
        pin_A_input    : in std_logic_vector(4 downto 0);  -- Port A input pins
        pin_B_input    : in std_logic_vector(7 downto 0);  -- Port B input pins
        
        -- OUTPUTS
        -- Essential outputs
        PC_OUT         : out std_logic_vector(12 downto 0); -- Program counter output
        pin_A_output   : out std_logic_vector(4 downto 0);  -- Port A output pins
        pin_B_output   : out std_logic_vector(7 downto 0);  -- Port B output pins
        
        -- Debug outputs - ALU related
        alu_opcode     : out std_logic_vector(4 downto 0);   -- ALU operation code
        alu_input1     : out std_logic_vector(7 downto 0);   -- ALU input 1
        alu_bit_sel    : out std_logic_vector(2 downto 0);   -- ALU bit select
        alu_result     : out std_logic_vector(7 downto 0);   -- ALU result
        alu_status     : out std_logic_vector(2 downto 0);   -- ALU status
        
        -- Debug outputs - W register related
        W_enable       : out std_logic;                      -- W register write enable
        W_out          : out std_logic_vector(7 downto 0);   -- W register output
        
        -- Debug outputs - Memory related
        mem_addr       : out std_logic_vector(7 downto 0);   -- Memory address
        ram_output     : out std_logic_vector(7 downto 0);   -- Memory data out
        ram_input      : out std_logic_vector(7 downto 0);   -- Memory data in
        mem_write      : out std_logic;                      -- Memory write signal
        mem_read       : out std_logic;                      -- Memory read signal
        pclath         : out std_logic_vector(4 downto 0);   -- PCLATH register
        
        -- Debug outputs - Status related
        -- ram_status_in  : out std_logic_vector(7 downto 0);   -- Status register in
        ram_status_out : out std_logic_vector(7 downto 0);   -- Status register out
        
        -- Debug outputs - Stack related
        stack_push     : out std_logic;                      -- Stack push signal
        stack_pop      : out std_logic;                      -- Stack pop signal
        stack_data_in  : out std_logic_vector(12 downto 0);  -- Stack data in
        stack_data_out : out std_logic_vector(12 downto 0);  -- Stack data out
        stack_enable   : out std_logic;                      -- Stack enable
        
        -- Debug outputs - Instruction related
        INS_enable     : out std_logic;                      -- Instruction register enable
        INS_out        : out std_logic_vector(13 downto 0);  -- Instruction register output
        
        -- Debug outputs - MUX related
        B              : out std_logic_vector(7 downto 0);   -- MUX B input
        S              : out std_logic;                      -- MUX select signal
        
        -- Debug outputs - Other
        current_state  : out string(1 to 7)                  -- Current state
    );
end entity TOP;

architecture arch of TOP is
begin
    -- Instantiate ALU with direct port connections
    u_alu: entity work.ALU
    port map (
        input1     => alu_input1,
        input2     => W_out,
        opcode     => alu_opcode,
        bit_select => alu_bit_sel,
        status_in  => ram_status_out(2 downto 0),
        result     => alu_result,
        status     => alu_status
    );
  
    -- Instantiate INSTRUCTION_REGISTER with direct port connections
    u_instruction_register: entity work.INSTRUCTION_REGISTER
    port map (
        clk        => clk,
        reset      => reset,
        INS_enable => INS_enable,
        INS_in     => instruction,
        INS_out    => INS_out
    );
  
    -- Instantiate MUX with direct port connections
    u_mux: entity work.MUX
    port map (
        A => ram_output,
        B => B,
        S => S,
        Q => alu_input1
    );
  
    -- Instantiate STACK with direct port connections
    u_stack: entity work.STACK
    port map (
        clk          => clk,
        reset        => reset,
        data_in      => stack_data_in,
        push         => stack_push,
        pop          => stack_pop,
        PC_in        => pc_out,
        data_out     => stack_data_out,
        stack_enable => stack_enable
    );
  
    -- Instantiate W_REGISTER with direct port connections
    u_w_register: entity work.W_REGISTER
    port map (
        clk      => clk,
        reset    => reset,
        W_enable => W_enable,
        W_in     => alu_result,
        W_out    => W_out
    );
  
    -- Instantiate DECODER_3 with direct port connections
    u_decoder: entity work.DECODER
    port map (
        clk            => clk,
        reset          => reset,
        instruction    => INS_out,
        mem_data_in    => ram_output,
        alu_result     => alu_result,
        status_in      => ram_status_out(2 downto 0),
        pclath_in      => pclath,
        stack_data_out => stack_data_out,
        pc_out         => pc_out,
        mem_addr       => mem_addr,
        mem_data_out   => ram_input,
        mem_write      => mem_write,
        mem_read       => mem_read,
        W_enable       => W_enable,
        alu_opcode     => alu_opcode,
        alu_input1     => alu_input1,
        alu_bit_sel    => alu_bit_sel,
        current_state  => current_state,
        MUX_B          => B,
        MUX_S          => S,
        stack_push     => stack_push,
        stack_pop      => stack_pop,
        stack_data_in  => stack_data_in,
        stack_enable   => stack_enable,
        INS_enable     => INS_enable
    );
  
    -- Instantiate MEM with direct port connections
    u_mem: entity work.MEMORY
    port map (
        ram_address    => mem_addr,
        ram_input      => ram_input,
        -- ram_status_in  => ram_status_in,
        ram_status_in  => alu_status,
        pin_A_input    => pin_A_input,
        pin_B_input    => pin_B_input,
        clk            => clk,
        reset          => reset,
        rd             => mem_read,
        wr             => mem_write,
        PC             => pc_out,
        pin_A_output   => pin_A_output,
        pin_B_output   => pin_B_output,
        ram_output     => ram_output,
        ram_status_out => ram_status_out,
        PCLATH         => pclath
    );
  -- This should be fixed in decoder or something
  -- Connect status signals
  -- ram_status_in <= ram_status_out(7 downto 3) & alu_status;
end architecture arch;
