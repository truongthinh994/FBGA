
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_instruction_memory is
end tb_instruction_memory;

architecture sim of tb_instruction_memory is

    -- DUT
    component instruction_memory
        port(
            A  : in  std_logic_vector(31 downto 0);
            RD : out std_logic_vector(31 downto 0)
        );
    end component;

    -- Signals
    signal A  : std_logic_vector(31 downto 0) := (others => '0');
    signal RD : std_logic_vector(31 downto 0);

    -- Helper
    function to_slv(i : integer) return std_logic_vector is
    begin
        return std_logic_vector(to_unsigned(i, 32));
    end;

    -- Check procedure
    procedure check_equal(
        signal actual : std_logic_vector;
        expected      : std_logic_vector;
        msg           : string
    ) is
    begin
        assert actual = expected
        report msg
        severity error;
    end procedure;

begin

    -- Instantiate DUT
    uut: instruction_memory
        port map(
            A  => A,
            RD => RD
        );

    -- =========================
    -- Stimulus
    -- =========================
    stim_proc: process
    begin

        report "===== START TEST =====" severity note;

        -- =========================
        -- TEST 1: Address 0
        -- =========================
        A <= x"00000000";  -- addr = 0
        wait for 1 ns;
        check_equal(RD, x"FFFFF0B7", "TEST1 FAILED");

        -- =========================
        -- TEST 2: Address 4
        -- =========================
        A <= x"00000004";  -- addr = 1
        wait for 1 ns;
        check_equal(RD, x"0000A103", "TEST2 FAILED");

        -- =========================
        -- TEST 3: Address 8
        -- =========================
        A <= x"00000008";  -- addr = 2
        wait for 1 ns;
        check_equal(RD, x"0040A183", "TEST3 FAILED");

        -- =========================
        -- TEST 4: Address 16
        -- =========================
        A <= x"00000010";  -- addr = 4
        wait for 1 ns;
        check_equal(RD, x"026282B3", "TEST4 FAILED");

        -- =========================
        -- TEST 5: Unused address ? 0
        -- =========================
        A <= x"00000020";  -- addr = 8
        wait for 1 ns;
        check_equal(RD, x"00000000", "TEST5 FAILED");

        -- =========================
        -- TEST 6: Out of range (warning expected)
        -- =========================
        A <= x"00001000";  -- v??t 1KB
        wait for 1 ns;
        -- không check value, ch? xem warning

        -- =========================
        -- TEST 7: Misaligned (PH?I FAIL)
        -- =========================
        A <= x"00000002";  -- misaligned
        wait for 1 ns;

        -- N?u ??n ?ây mà ch?a crash ? l?i test
        assert false
        report "TEST7 FAILED: Misaligned address did NOT trigger failure"
        severity error;

        wait;
    end process;

end sim;