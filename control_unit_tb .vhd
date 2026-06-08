library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_control_unit is
end tb_control_unit;

architecture sim of tb_control_unit is

    -- Inputs
    signal opcode   : std_logic_vector(6 downto 0);
    signal funct3   : std_logic_vector(2 downto 0);
    signal op_5     : std_logic;
    signal funct7_5 : std_logic;
    signal Zero     : std_logic;

    -- Outputs
    signal PCSrc      : std_logic;
    signal ResultSrc  : std_logic;
    signal MemWrite   : std_logic;
    signal ALUSrc     : std_logic;
    signal ImmSrc     : std_logic_vector(1 downto 0);
    signal RegWrite   : std_logic;
    signal ALUControl : std_logic_vector(2 downto 0);

    -- Instruction
    signal instr : std_logic_vector(31 downto 0);

begin

    -- Instantiate DUT
    uut: entity work.control_unit
        port map(
            opcode     => opcode,
            funct3     => funct3,
            op_5       => op_5,
            funct7_5   => funct7_5,
            Zero       => Zero,
            PCSrc      => PCSrc,
            ResultSrc  => ResultSrc,
            MemWrite   => MemWrite,
            ALUSrc     => ALUSrc,
            ImmSrc     => ImmSrc,
            RegWrite   => RegWrite,
            ALUControl => ALUControl
        );

    -- Decode instruction fields
    opcode   <= instr(6 downto 0);
    funct3   <= instr(14 downto 12);
    op_5     <= instr(26);
    funct7_5 <= instr(25);

    -- Stimulus
    process
    begin
        report "===== TEST CONTROL UNIT =====";

        ----------------------------------------------------------------
        -- TEST 1: LW (x"0000A103")
        ----------------------------------------------------------------
        instr <= x"0000A103";
        Zero  <= '0';
        wait for 20 ns;

        report "LW:";
        report "RegWrite=" & std_logic'image(RegWrite) &
               " MemWrite=" & std_logic'image(MemWrite) &
               " ALUSrc=" & std_logic'image(ALUSrc) &
               " ResultSrc=" & std_logic'image(ResultSrc) &
               " PCSrc=" & std_logic'image(PCSrc);

        ----------------------------------------------------------------
        -- TEST 2: SW (x"00202223")
        ----------------------------------------------------------------
        instr <= x"00202223";
        Zero  <= '0';
        wait for 20 ns;

        report "SW:";
        report "RegWrite=" & std_logic'image(RegWrite) &
               " MemWrite=" & std_logic'image(MemWrite) &
               " ALUSrc=" & std_logic'image(ALUSrc) &
               " ResultSrc=" & std_logic'image(ResultSrc) &
               " PCSrc=" & std_logic'image(PCSrc);

        ----------------------------------------------------------------
        -- TEST 3: BEQ (x"FE0000E3") - Zero = 1 (branch taken)
        ----------------------------------------------------------------
        instr <= x"FE0000E3";
        Zero  <= '1';
        wait for 20 ns;

        report "BEQ (taken):";
        report "PCSrc=" & std_logic'image(PCSrc);

        ----------------------------------------------------------------
        -- TEST 4: BEQ (NOT taken)
        ----------------------------------------------------------------
        Zero <= '0';
        wait for 20 ns;

        report "BEQ (not taken):";
        report "PCSrc=" & std_logic'image(PCSrc);

        ----------------------------------------------------------------
        report "===== DONE =====";
        wait;
    end process;

end sim;
