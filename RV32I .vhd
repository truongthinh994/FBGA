--------------------------------------------------------------------------------
-- RV32I - CPU RISC-V 32-bit Single Cycle
-- ?ã c?p nh?t kh?i t?o signal ?? t?i ?u mô ph?ng
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity RV32I is
    port(
        clk         : in  std_logic;
        
        -- I/O cho Simulink
        feedback_in : in  std_logic_vector(31 downto 0);  -- WD1 t? Simulink
        phase_lag_out : out std_logic_vector(31 downto 0) -- RD1 ra Simulink
    );
end RV32I;

architecture structural of RV32I is
    -- =============================================================
    -- SIGNAL DECLARATIONS (Kh?i t?o toàn b? v? 0 ?? tránh 'U' và 'X')
    -- =============================================================
    
    -- Signal c?a kh?i program_counter
    signal PC        : std_logic_vector(31 downto 0) := (others => '0');
    
    -- Signal c?a kh?i mux2 th? 1
    signal PCNext    : std_logic_vector(31 downto 0) := (others => '0');
    
    -- Signal c?a kh?i Instruction Memory
    signal Instr     : std_logic_vector(31 downto 0) := (others => '0');
    
    -- Signal c?a kh?i adder th? 1
    signal PCPlus4   : std_logic_vector(31 downto 0) := (others => '0');
    
    -- Signal c?a kh?i adder th? 2
    signal PCTarget  : std_logic_vector(31 downto 0) := (others => '0');
    
    -- Signal c?a kh?i Register File
    signal SrcA      : std_logic_vector(31 downto 0) := (others => '0');
    signal WriteData : std_logic_vector(31 downto 0) := (others => '0');
    
    -- Signal c?a kh?i extend
    signal ImmExt    : std_logic_vector(31 downto 0) := (others => '0');
    
    -- Signal c?a kh?i mux2 th? 2
    signal SrcB      : std_logic_vector(31 downto 0) := (others => '0');
    
    -- Signal c?a kh?i ALU
    signal Zero      : std_logic := '0';
    signal ALUResult : std_logic_vector(31 downto 0) := (others => '0');
    
    -- Signal c?a kh?i Data Memory
    signal ReadData  : std_logic_vector(31 downto 0) := (others => '0');
    
    -- Signal c?a kh?i mux2 th? 3
    signal Result    : std_logic_vector(31 downto 0) := (others => '0');
    
    -- Control Unit signals (kh?i t?o v? m?c logic an toàn)
    signal PCSrc      : std_logic := '0';
    signal ResultSrc  : std_logic := '0';
    signal MemWrite   : std_logic := '0';
    signal ALUSrc     : std_logic := '0';
    signal ImmSrc     : std_logic_vector(1 downto 0) := (others => '0');
    signal RegWrite   : std_logic := '0';
    signal ALUControl : std_logic_vector(2 downto 0) := (others => '0');
    
begin

    -- [Gi? nguyên các kh?i Port Map nh? c?]

    -- PROGRAM COUNTER
    pc_inst: entity work.program_counter
        port map(clk => clk, PCNext => PCNext, PC => PC);
    
    -- PCNext MUX
    pc_mux: entity work.mux2
        port map(In0 => PCPlus4, In1 => PCTarget, s => PCSrc, Output => PCNext);
    
    -- INSTRUCTION MEMORY
    imem_inst: entity work.instruction_memory
        port map(A => PC, RD => Instr);
    
    -- CONTROL UNIT
    control_inst: entity work.control_unit
        port map(
            opcode => Instr(6 downto 0), funct3 => Instr(14 downto 12),
            op_5 => Instr(5), funct7_5 => Instr(30), Zero => Zero,
            PCSrc => PCSrc, ResultSrc => ResultSrc, MemWrite => MemWrite,
            ALUSrc => ALUSrc, ImmSrc => ImmSrc, RegWrite => RegWrite,
            ALUControl => ALUControl
        );
    
    -- REGISTER FILE
    regfile_inst: entity work.register_file
        port map(
            clk => clk, A1 => Instr(19 downto 15), A2 => Instr(24 downto 20),
            A3 => Instr(11 downto 7), WD3 => Result, WE3 => RegWrite,
            RD1 => SrcA, RD2 => WriteData
        );
    
    -- IMMEDIATE EXTEND
    immext_inst: entity work.imm_extend
        port map(instr => Instr, ImmSrc => ImmSrc, imm_ext => ImmExt);
   
    -- ALU SrcB MUX
    alu_mux: entity work.mux2
        port map(In0 => WriteData, In1 => ImmExt, s => ALUSrc, Output => SrcB);
    
    -- ALU
    alu_inst: entity work.alu
        port map(
            SrcA => SrcA, SrcB => SrcB, ALUControl => ALUControl,
            ALUResult => ALUResult, Zero => Zero
        );
    
    -- DATA MEMORY
    dmem_inst: entity work.data_memory
        port map(
            clk => clk, WE => MemWrite, A => ALUResult, WD => WriteData,
            RD => ReadData, WD1 => feedback_in, RD1 => phase_lag_out
        );
    
    -- Write Back MUX
    wb_mux: entity work.mux2
        port map(In0 => ALUResult, In1 => ReadData, s => ResultSrc, Output => Result);
    
    -- ADDER: PC+4
    pc_plus4_adder: entity work.adder
        port map(SrcA => PC, SrcB => x"00000004", Result => PCPlus4);
    
    -- ADDER: PC + ImmExt
    pc_branch_adder: entity work.adder
        port map(SrcA => PC, SrcB => ImmExt, Result => PCTarget);
    
end structural;