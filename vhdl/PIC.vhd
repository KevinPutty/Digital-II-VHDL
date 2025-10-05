library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;
use STD.TEXTIO.ALL;

entity PIC is
  -- Empty entity for testbench
end entity PIC;

architecture behavioral of PIC is
    -- Constants
    constant CLK_PERIOD : time := 10 ns;
    
    -- Test signals - inputs
    signal clk            : std_logic := '0';
    signal reset          : std_logic := '1';
    signal instruction    : std_logic_vector(13 downto 0) := (others => '0');
    signal pin_A_input    : std_logic_vector(4 downto 0) := (others => '0');
    signal pin_B_input    : std_logic_vector(7 downto 0) := (others => '0');
    
    -- Test signals - essential outputs
    signal PC_OUT         : std_logic_vector(12 downto 0);
    signal pin_A_output   : std_logic_vector(4 downto 0);
    signal pin_B_output   : std_logic_vector(7 downto 0);
    
    -- Test signals - ALU related
    signal alu_opcode     : std_logic_vector(4 downto 0);
    signal alu_input1     : std_logic_vector(7 downto 0);
    signal alu_bit_sel    : std_logic_vector(2 downto 0);
    signal alu_result     : std_logic_vector(7 downto 0);
    signal alu_status     : std_logic_vector(2 downto 0);
    
    -- Test signals - W register related
    signal W_enable       : std_logic;
    signal W_out          : std_logic_vector(7 downto 0);
    
    -- Test signals - Memory related
    signal mem_addr       : std_logic_vector(7 downto 0);
    signal ram_output     : std_logic_vector(7 downto 0);
    signal ram_input      : std_logic_vector(7 downto 0);
    signal mem_write      : std_logic;
    signal mem_read       : std_logic;
    signal pclath         : std_logic_vector(4 downto 0);
    
    -- Test signals - Status related
    -- signal ram_status_in  : std_logic_vector(7 downto 0);
    signal ram_status_out : std_logic_vector(7 downto 0);
    
    -- Test signals - Stack related
    signal stack_push     : std_logic;
    signal stack_pop      : std_logic;
    signal stack_data_in  : std_logic_vector(12 downto 0);
    signal stack_data_out : std_logic_vector(12 downto 0);
    signal stack_enable   : std_logic;
    
    -- Test signals - Instruction related
    signal INS_enable     : std_logic;
    signal INS_out        : std_logic_vector(13 downto 0);
    
    -- Test signals - MUX related
    signal B              : std_logic_vector(7 downto 0);
    signal S              : std_logic;
    
    -- Test signals - Other
    signal current_state  : string(1 to 7);
    
    -- Simulation control
    signal sim_end : boolean := false;
    signal cycle_count : integer := 0;
    constant MAX_CYCLES : integer := 500; -- Maximum simulation cycles

    -- Helper procedure to print processor state
    procedure print_state is
        variable l : line;
    begin
        write(l, string'("Time: "));
        write(l, now);
        write(l, string'(", PC: 0x"));
        hwrite(l, PC_OUT);
        write(l, string'(", Instruction: 0b"));
        write(l, instruction);
        write(l, string'(", W: 0x"));
        hwrite(l, W_out);
        write(l, string'(", Status: 0b"));
        write(l, ram_status_out);
        write(l, string'(", State: "));
        write(l, current_state);
        writeline(output, l);
    end procedure;

    -- Define a procedure to execute an instruction with monitoring
    procedure execute_instruction(
        instruction_value : in std_logic_vector(13 downto 0);
        instruction_desc : in string;
        signal instr : out std_logic_vector(13 downto 0)
    ) is
    begin
        report "Executing: " & instruction_desc severity note;
        instr <= instruction_value;
        wait for CLK_PERIOD * 4; -- Wait 4 clock cycles for instruction to complete
    end procedure;

begin
    -- Instantiate the Unit Under Test (UUT) directly from the entity
    uut: entity work.TOP
        port map (
            clk            => clk,
            reset          => reset,
            instruction    => instruction,
            pin_A_input    => pin_A_input,
            pin_B_input    => pin_B_input,
            PC_OUT         => PC_OUT,
            pin_A_output   => pin_A_output,
            pin_B_output   => pin_B_output,
            alu_opcode     => alu_opcode,
            alu_input1     => alu_input1,
            alu_bit_sel    => alu_bit_sel,
            alu_result     => alu_result,
            alu_status     => alu_status,
            W_enable       => W_enable,
            W_out          => W_out,
            mem_addr       => mem_addr,
            ram_output     => ram_output,
            ram_input      => ram_input,
            mem_write      => mem_write,
            mem_read       => mem_read,
            pclath         => pclath,
            -- ram_status_in  => ram_status_in,
            ram_status_out => ram_status_out,
            stack_push     => stack_push,
            stack_pop      => stack_pop,
            stack_data_in  => stack_data_in,
            stack_data_out => stack_data_out,
            stack_enable   => stack_enable,
            INS_enable     => INS_enable,
            INS_out        => INS_out,
            B              => B,
            S              => S,
            current_state  => current_state
        );

    -- Clock generation process
    clk_process: process
    begin
        while not sim_end and cycle_count < MAX_CYCLES loop
            clk <= '0';
            wait for CLK_PERIOD/2;
            clk <= '1';
            wait for CLK_PERIOD/2;
            cycle_count <= cycle_count + 1;
        end loop;
        
        if cycle_count >= MAX_CYCLES then
            report "Simulation reached maximum cycle count - possible infinite loop" severity note;
        end if;
        wait;
    end process;

    -- Main stimulus process - feed instructions one by one
    stimulus_proc: process
    begin
        -- Initialize inputs
        pin_A_input <= "10101";
        pin_B_input <= "10101010";
        
        -- Apply reset
        reset <= '1';
        wait for CLK_PERIOD * 5;
        
        -- Release reset and start processing
        reset <= '0';
        
        -- Report start of simulation
        report "Starting PIC16F84A sequential instruction testing" severity note;
        
        -- Execute each instruction sequentially with description

	execute_instruction("11000001010101", "MOVLW 0x55    ; Load W with value 0x55", instruction);
        execute_instruction("00000010100000", "MOVWF 0x20    ; Store W to file register 0x20", instruction);
        execute_instruction("11000000100001", "MOVLW 0x21    ; Load W with address 0x21", instruction);
        execute_instruction("00000010000100", "MOVWF 0x04    ; Store W to FSR (0x04)", instruction);
        execute_instruction("00101010100000", "INCF 0x20, F  ; Increment file register 0x20, store back to file", instruction);
        execute_instruction("00001110100000", "DECF 0x20, F  ; Decrement file register 0x20, store back to file", instruction);
        execute_instruction("00011100100000", "ADDWF 0x20, W ; Add W and file register 0x20, store in W", instruction);
        execute_instruction("01010110000011", "BSF 0x03, 5   ; Set bit 5 (RP0) in STATUS to switch to Bank 1", instruction);
        execute_instruction("11000000000000", "MOVLW 0x00    ; Load W with 0 (all outputs)", instruction);
        execute_instruction("00000010000101", "MOVWF 0x85    ; Configure TRISA (0x85) as all outputs", instruction);
        execute_instruction("00000010000110", "MOVWF 0x86    ; Configure TRISB (0x86) as all outputs", instruction);
        execute_instruction("01000110000011", "BCF 0x03, 5   ; Clear bit 5 (RP0) in STATUS to switch to Bank 0", instruction);
        execute_instruction("11000000001111", "MOVLW 0x0F    ; Load W with pattern 0x0F", instruction);
        execute_instruction("00000010000101", "MOVWF 0x05    ; Write to PORTA (0x05)", instruction);
        execute_instruction("11000010101010", "MOVLW 0xAA    ; Load W with pattern 0xAA", instruction);
        execute_instruction("00000010000110", "MOVWF 0x06    ; Write to PORTB (0x06)", instruction);
        execute_instruction("01010010100000", "BSF 0x20, 0   ; Set bit 0 in file register 0x20", instruction);
        execute_instruction("01010110100000", "BSF 0x20, 1   ; Set bit 1 in file register 0x20", instruction);
        execute_instruction("01000010100000", "BCF 0x20, 0   ; Clear bit 0 in file register 0x20", instruction);
        execute_instruction("01100010100000", "BTFSC 0x20, 0 ; Skip next instruction if bit 0 in register 0x20 is clear", instruction);
        
        -- Note: Since we're testing directly, we don't need to worry about GOTOs affecting the sequence
        execute_instruction("11000010101010", "MOVLW 0xAA    ; Load W with 0xAA", instruction);
        execute_instruction("00000010100001", "MOVWF 0x21    ; Store W to file register 0x21", instruction);
        execute_instruction("00010000100001", "IORWF 0x21, W ; OR W with file register 0x21", instruction);
        
        -- Test CALL instruction, manually push to stack
        report "Testing CALL instruction and subroutine execution" severity note;
        execute_instruction("10000000100011", "CALL 0x023    ; Call subroutine at address 0x023 (decimal 35)", instruction);
        
        -- Add a delay to observe stack operations
        wait for CLK_PERIOD * 2;
        
        -- Since we're manually feeding instructions, continue with the subroutine code
        execute_instruction("11000011111111", "MOVLW 0xFF    ; Load W with 0xFF (subroutine at 0x023)", instruction);
        execute_instruction("00000010100011", "MOVWF 0x23    ; Store W to file register 0x23", instruction);
        execute_instruction("00101010000101", "INCF 0x05, F  ; Increment PORTA", instruction);
        
        -- Test RETURN instruction, manually pop from stack
        execute_instruction("00000000001000", "RETURN        ; Return from subroutine", instruction);
        
        -- Add a delay to observe stack operations
        wait for CLK_PERIOD * 2;
        
        -- After return, execute the instruction after CALL
        execute_instruction("00101010000110", "INCF 0x06, F  ; Increment PORTB after returning from subroutine", instruction);
        
        -- Test RETLW instruction
        report "Testing RETLW instruction" severity note;
        execute_instruction("10000000100011", "CALL 0x023    ; Call subroutine again", instruction);
        wait for CLK_PERIOD * 2;
        execute_instruction("11010000100000", "RETLW 0x20    ; Return with literal in W", instruction);
        wait for CLK_PERIOD * 2;
        
        -- Test another RETURN (to ensure stack handling works with multiple operations)
        execute_instruction("00000000001000", "RETURN        ; Return again (testing multiple stack operations)", instruction);
        
        -- Test loop functionality (without actual looping)
        execute_instruction("11000000001010", "MOVLW 0x0A    ; Load W with counter value 10", instruction);
        execute_instruction("00000010100010", "MOVWF 0x22    ; Store counter to register 0x22", instruction);
        execute_instruction("00001110100010", "DECF 0x22, F  ; Decrement counter", instruction);
        execute_instruction("00100000100010", "MOVF 0x22, W  ; Move counter to W", instruction);
        execute_instruction("00010000000011", "IORWF 0x03, W ; OR with STATUS (check Z flag)", instruction);
        execute_instruction("01100100000011", "BTFSC 0x03, 2 ; Skip if Z flag is clear (counter not zero)", instruction);
        
        -- End simulation
        report "Instruction sequence testing complete" severity note;
        sim_end <= true;
        wait;
    end process;

    -- Monitor process to print state at each clock cycle
    monitor_proc: process(clk)
    begin
        if rising_edge(clk) and reset = '0' then
            print_state;
        end if;
    end process;

    -- Stack operation monitor process - specifically track stack operations
    stack_op_monitor: process(stack_push, stack_pop)
    begin
        if stack_push'event and stack_push = '1' then
            report "*** Stack PUSH operation detected ***" severity note;
        elsif stack_pop'event and stack_pop = '1' then
            report "*** Stack POP operation detected ***" severity note;
        end if;
    end process;

    -- Monitor process to print stack status on any change
    stack_monitor: process(stack_push, stack_pop, stack_data_in, stack_data_out)
        variable l : line;
    begin
        write(l, string'("Stack operation - Push: "));
        write(l, stack_push);
        write(l, string'(", Pop: "));
        write(l, stack_pop);
        write(l, string'(", Data in: 0x"));
        hwrite(l, stack_data_in);
        write(l, string'(", Data out: 0x"));
        hwrite(l, stack_data_out);
        writeline(output, l);
    end process;

    -- Monitor process to print port changes
    port_monitor: process(pin_A_output, pin_B_output)
        variable l : line;
    begin
        if reset = '0' then
            write(l, string'("Port A Output: 0b"));
            write(l, pin_A_output);
            write(l, string'(", Port B Output: 0b"));
            write(l, pin_B_output);
            writeline(output, l);
        end if;
    end process;

end architecture behavioral;
