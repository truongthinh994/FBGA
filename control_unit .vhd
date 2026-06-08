--------------------------------------------------------------------------------
-- Control Unit - B? ?i?u khi?n trung tâm cho CPU RISC-V
-- K?t n?i Main Decoder, ALU Decoder và AND Gate
--
-- ??u vào:
--   opcode   : 7-bit t? l?nh (instr(6 downto 0))
--   funct3   : 3-bit t? l?nh (instr(14 downto 12))
--   op_5     : bit 26 c?a l?nh (instr(26))
--   funct7_5 : bit 25 c?a l?nh (instr(25))
--   Zero     : t? ALU (1 khi k?t qu? ALU = 0)
--
-- ??u ra:
--   PCSrc      : ch?n PC (0 = PC+4, 1 = PCTarget)
--   ResultSrc  : ch?n k?t qu? ghi vào thanh ghi (0 = ALUResult, 1 = ReadData)
--   MemWrite   : ghi vào Data Memory
--   ALUSrc     : ch?n toán h?ng ALU (0 = RD2, 1 = ImmExt)
--   ImmSrc     : lo?i immediate (2-bit)
--   RegWrite   : ghi vào Register File
--   ALUControl : mã ?i?u khi?n ALU (3-bit)
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity control_unit is
    port(
        -- ??u vào t? l?nh
        opcode   : in  std_logic_vector(6 downto 0);
        funct3   : in  std_logic_vector(2 downto 0);
        op_5     : in  std_logic;   -- 
        funct7_5 : in  std_logic;   -- 
        
        -- ??u vào t? ALU
        Zero     : in  std_logic;
        
        -- ??u ra ?i?u khi?n
        PCSrc      : out std_logic;
        ResultSrc  : out std_logic;
        MemWrite   : out std_logic;
        ALUSrc     : out std_logic;
        ImmSrc     : out std_logic_vector(1 downto 0);
        RegWrite   : out std_logic;
        ALUControl : out std_logic_vector(2 downto 0)
    );
end control_unit;

architecture structural of control_unit is
    -- Tín hi?u k?t n?i gi?a các kh?i
    signal Branch  : std_logic;
    signal ALUOp   : std_logic_vector(1 downto 0);
begin
    -- =============================================
    -- Main Decoder
    -- =============================================
    main_dec: entity work.main_decoder
        port map(
            opcode     => opcode,
            RegWrite   => RegWrite,
            ImmSrc     => ImmSrc,
            ALUSrc     => ALUSrc,
            MemWrite   => MemWrite,
            ResultSrc  => ResultSrc,
            Branch     => Branch,
            ALUOp      => ALUOp
        );
    
    -- =============================================
    -- ALU Decoder
    -- =============================================
    alu_dec: entity work.alu_decoder
        port map(
            ALUOp       => ALUOp,
            funct3      => funct3,
            op_5        => op_5,
            funct7_5    => funct7_5,
            ALUControl  => ALUControl
        );
    
    -- =============================================
    -- AND Gate (t?o PCSrc t? Branch và Zero)
    -- =============================================
    and_gate_inst: entity work.and_gate
        port map(
            Zero   => Zero,
            Branch => Branch,
            PCSrc  => PCSrc
        );
    
end structural;
