library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_register_file is
end tb_register_file;

architecture clean_tb of tb_register_file is

    -- =========================
    -- DUT declaration
    -- =========================
    component register_file
        port(
            clk     : in  std_logic;
            A1      : in  std_logic_vector(4 downto 0);
            A2      : in  std_logic_vector(4 downto 0);
            A3      : in  std_logic_vector(4 downto 0);
            WD3     : in  std_logic_vector(31 downto 0);
            WE3     : in  std_logic;
            RD1     : out std_logic_vector(31 downto 0);
            RD2     : out std_logic_vector(31 downto 0)
        );
    end component;

    -- =========================
    -- Signals
    -- =========================
    signal clk : std_logic := '0';
    signal A1, A2, A3 : std_logic_vector(4 downto 0) := (others => '0');
    signal WD3 : std_logic_vector(31 downto 0) := (others => '0');
    signal WE3 : std_logic := '0';
    signal RD1, RD2 : std_logic_vector(31 downto 0);

    constant CLK_PERIOD : time := 10 ns;

    -- =========================
    -- Helper function
    -- =========================
    function to_slv(i : integer) return std_logic_vector is
    begin
        return std_logic_vector(to_signed(i, 32));
    end;

begin

    -- =========================
    -- Instantiate DUT
    -- =========================
    uut: register_file
        port map(
            clk => clk,
            A1  => A1,
            A2  => A2,
            A3  => A3,
            WD3 => WD3,
            WE3 => WE3,
            RD1 => RD1,
            RD2 => RD2
        );

    -- =========================
    -- Clock generator
    -- =========================
    clk_process : process
    begin
        while true loop
            clk <= '0';
            wait for CLK_PERIOD/2;
            clk <= '1';
            wait for CLK_PERIOD/2;
        end loop;
    end process;

    -- =========================
    -- Stimulus + Self-check
    -- =========================
    stim_proc: process

        -- Local procedure for check
        procedure check_equal(
            signal actual   : std_logic_vector;
            expected        : integer;
            msg             : string
        ) is
        begin
            assert signed(actual) = to_signed(expected, 32)
            report msg & " | Expected=" & integer'image(expected) &
                   " Got=" & integer'image(to_integer(signed(actual)))
            severity error;
        end procedure;

    begin

        report "===== START TEST =====" severity note;

        -- =========================
        -- TEST 1: Write & Read
        -- =========================
        WE3 <= '1';
        A3  <= "00001"; -- x1
        WD3 <= to_slv(10);
        wait for CLK_PERIOD;

        WE3 <= '0';
        A1  <= "00001";
        wait for 1 ns;

        check_equal(RD1, 10, "TEST1 FAILED");

        -- =========================
        -- TEST 2: x0 always = 0
        -- =========================
        A1 <= "00000";
        wait for 1 ns;

        check_equal(RD1, 0, "TEST2 FAILED");

        -- =========================
        -- TEST 3: BYPASS RD1
        -- =========================
        WE3 <= '1';
        A3  <= "00010"; -- x2
        WD3 <= to_slv(20);
        A1  <= "00010";
        wait for 1 ns;

        check_equal(RD1, 20, "TEST3 BYPASS RD1 FAILED");

        wait for CLK_PERIOD;

        -- =========================
        -- TEST 4: BYPASS RD2
        -- =========================
        WE3 <= '1';
        A3  <= "00011"; -- x3
        WD3 <= to_slv(30);
        A2  <= "00011";
        wait for 1 ns;

        check_equal(RD2, 30, "TEST4 BYPASS RD2 FAILED");

        wait for CLK_PERIOD;

        -- =========================
        -- TEST 5: No wrong bypass
        -- =========================
        WE3 <= '1';
        A3  <= "00100"; -- x4
        WD3 <= to_slv(40);
        A1  <= "00001"; -- x1
        wait for 1 ns;

        check_equal(RD1, 10, "TEST5 WRONG BYPASS");

        wait for CLK_PERIOD;

        -- =========================
        -- TEST 6: WE3 = 0 (no write)
        -- =========================
        WE3 <= '0';
        A3  <= "00101";
        WD3 <= to_slv(50);
        wait for CLK_PERIOD;

        A1 <= "00101";
        wait for 1 ns;

        check_equal(RD1, 0, "TEST6 WRITE WHEN WE3=0");

        -- =========================
        -- DONE
        -- =========================
        report "===== ALL TESTS PASSED =====" severity note;

        wait;
    end process;

end clean_tb;
