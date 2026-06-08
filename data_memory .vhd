library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity data_memory is
    port(
        clk  : in  std_logic;
        WE   : in  std_logic;                   -- Write enable t? CPU
        A    : in  std_logic_vector(31 downto 0); -- ??a ch? (byte)
        WD   : in  std_logic_vector(31 downto 0); -- D? li?u ghi t? CPU
        RD   : out std_logic_vector(31 downto 0); -- D? li?u ??c cho CPU
        
        -- I/O ??c bi?t cho Simulink
        WD1  : in  std_logic_vector(31 downto 0); -- Feedback t? Simulink
        RD1  : out std_logic_vector(31 downto 0)  -- Output Phase-lag controller sang Simulink
    );
end data_memory;

architecture rtl of data_memory is
    type ram_array is array (0 to 255) of std_logic_vector(31 downto 0);
    
    impure function init_ram return ram_array is
        variable ram_data : ram_array := (others => (others => '0'));
    begin
-- WORD0: feedback (t? WD1)
ram_data(0) := (others => '0');

-- WORD1: output u(n) (g?i ra RD1)
ram_data(1) := (others => '0');

-- WORD2: setpoint (giá tr? ??t) - Q8.24 (ví d? gi? nguyên là 0.5)
ram_data(2) := x"00800000";   -- setpoint = 0.5

-- H? s? b? ?i?u khi?n Phase Lag (20s+120)/(20s+1), Q8.24, Ts = 2.2*10^-5 s
ram_data(3) := x"0100044A";   -- WORD3: b0 = 1.00006545
ram_data(4) := x"FF00045D";   -- WORD4: b1 = -0.99993345
ram_data(5) := x"FF000012";   -- WORD5: a1 = -0.99999890
        return ram_data;
    end function;
    
    signal ram : ram_array := init_ram;
    
begin
    -- =============================================================
    -- 1. GHI D? LI?U (??ng b? - Theo gi?i pháp c?a b?n)
    -- =============================================================
    process(clk)
        variable v_addr_word : integer;
    begin
        if rising_edge(clk) then
            -- Ghi t? Simulink (B?o v? tín hi?u l?i)
            if not is_X(WD1) then
                ram(0) <= WD1;
            end if;

            -- Ghi t? CPU (Ki?m tra WE, tín hi?u l?i, Range và Alignment)
            if (WE = '1') and (not is_X(A)) and (not is_X(WD)) then
                if (unsigned(A) <= 1023) and (A(1 downto 0) = "00") then
                    v_addr_word := to_integer(unsigned(A(9 downto 2)));
                    -- B?o v? WORD0 không b? CPU ghi ?è
                    if v_addr_word /= 0 then
                        ram(v_addr_word) <= WD;
                    end if;
                end if;
            end if;
        end if;
    end process;

    -- =============================================================
    -- 2. ??C D? LI?U (T? h?p - Theo gi?i pháp c?a b?n)
    -- =============================================================
    process(A, ram, WE)
        variable v_addr_word : integer;
    begin
        -- M?c ??nh RD = 0
        RD <= (others => '0');
        
        -- Ch? th?c hi?n ??c khi WE = 0 và ??a ch? h?p l?
        if (WE = '0') and (not is_X(A)) then
            if (unsigned(A) <= 1023) and (A(1 downto 0) = "00") then
                v_addr_word := to_integer(unsigned(A(9 downto 2)));
                RD <= ram(v_addr_word);
            end if;
        end if;
    end process;

    -- =============================================================
    -- 3. XU?T D? LI?U CHO SIMULINK (RD1)
    -- =============================================================
    RD1 <= ram(1);

end rtl;
