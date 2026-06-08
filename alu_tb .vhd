library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_alu is
end tb_alu;

architecture sim of tb_alu is

    -- Component ALU
    component alu
        port(
            SrcA       : in  std_logic_vector(31 downto 0);
            SrcB       : in  std_logic_vector(31 downto 0);
            ALUControl : in  std_logic_vector(2 downto 0);
            ALUResult  : out std_logic_vector(31 downto 0);
            Zero       : out std_logic
        );
    end component;

    -- Signals
    signal SrcA, SrcB : std_logic_vector(31 downto 0);
    signal ALUControl : std_logic_vector(2 downto 0);
    signal ALUResult  : std_logic_vector(31 downto 0);
    signal Zero       : std_logic;

begin

    -- Instantiate ALU
    uut: alu
        port map(
            SrcA => SrcA,
            SrcB => SrcB,
            ALUControl => ALUControl,
            ALUResult => ALUResult,
            Zero => Zero
        );

    -- Stimulus process
    stim_proc: process
    begin
        
        -- =========================
        -- TEST 1: ADD Q8.24 (1.5 + 2.0 = 3.5)
        -- =========================
        SrcA <= std_logic_vector(to_signed(25165824,32));   -- 1.5
        SrcB <= std_logic_vector(to_signed(33554432,32));  -- 2.0
        ALUControl <= "000";
        wait for 10 ns;

        -- =========================
        -- TEST 2: SUB (5 - 3 = 2)
        -- =========================
        SrcA <= std_logic_vector(to_signed(5,32));
        SrcB <= std_logic_vector(to_signed(3,32));
        ALUControl <= "001";
        wait for 10 ns;

        -- =========================
        -- TEST 3: SUB = 0 ? Zero flag
        -- =========================
        SrcA <= std_logic_vector(to_signed(4,32));
        SrcB <= std_logic_vector(to_signed(4,32));
        ALUControl <= "001";
        wait for 10 ns;

        -- =========================
        -- TEST 4: MUL Q8.24
        -- 1.5 * 2.0 = 3.0
        -- =========================
        -- 1.5 = 1.5 * 2^24 = 25165824
        -- 2.0 = 2 * 2^24 = 33554432
        SrcA <= std_logic_vector(to_signed(25165824,32));   -- 1.5
        SrcB <= std_logic_vector(to_signed(33554432,32));  -- 2.0
        ALUControl <= "010";
        wait for 10 ns;

        -- =========================
        -- TEST 5: MUL s? âm
        -- (-1.0) * 2.0 = -2.0
        -- =========================
        SrcA <= std_logic_vector(to_signed(-16777216,32));  -- -1.0
        SrcB <= std_logic_vector(to_signed(33554432,32));  -- 2.0
        ALUControl <= "010";
        wait for 10 ns;


        -- =========================
        -- TEST 6: MUL
        -- (-0.75) * 0.25 = -0.1875
        -- =========================

        SrcA <= std_logic_vector(to_signed(-12582912,32));  -- -0.75
        SrcB <= std_logic_vector(to_signed(4194304,32));  -- 0.25
        ALUControl <= "010";
        wait for 10 ns;

        -- =========================
        -- TEST 7: ALUControl = "011"
        -- =========================
        SrcA <= (others => '0');
        SrcB <= (others => '0');
        ALUControl <= "011";
        wait for 10 ns;

        -- K?t thúc mô ph?ng
        wait;
        
    end process;

end sim;
