library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_imm_extend is
end tb_imm_extend;

architecture sim of tb_imm_extend is

    -- DUT signals
    signal instr   : std_logic_vector(31 downto 0);
    signal ImmSrc  : std_logic_vector(1 downto 0);
    signal imm_ext : std_logic_vector(31 downto 0);

begin

    -- Instantiate DUT
    uut: entity work.imm_extend
        port map(
            instr   => instr,
            ImmSrc  => ImmSrc,
            imm_ext => imm_ext
        );

    -- Stimulus process
    process
    begin

        --------------------------------------------------
        -- TEST 1: LW x2, 20(x0)
        -- opcode = 0000011 ? I-type ? ImmSrc = "00"
        -- imm = 20 = 0x00000014
        --------------------------------------------------
        instr  <= x"01402103";
        ImmSrc <= "00";
        wait for 10 ns;

        --------------------------------------------------
        -- TEST 2: SW x2, 4(x0)
        -- opcode = 0100011 ? S-type ? ImmSrc = "01"
        -- imm = 4 = 0x00000004
        --------------------------------------------------
        instr  <= x"00202223";
        ImmSrc <= "01";
        wait for 10 ns;

        --------------------------------------------------
        -- TEST 3: BEQ x0, x0, -8
        -- opcode = 1100011 ? B-type ? ImmSrc = "10"
        -- imm = -8 = 0xFFFFFFF8
        --------------------------------------------------
        instr  <= x"FE000CE3";
        ImmSrc <= "10";
        wait for 10 ns;

        --------------------------------------------------
        -- END
        --------------------------------------------------
        wait;

    end process;

end sim;
