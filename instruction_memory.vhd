
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity instruction_memory is
    port(
        A  : in  std_logic_vector(31 downto 0);  -- byte address
        RD : out std_logic_vector(31 downto 0)   -- instruction
    );
end instruction_memory;

architecture rtl of instruction_memory is 

    type rom_array is array (0 to 255) of std_logic_vector(31 downto 0);

constant rom : rom_array := (

-- =====================================================
-- INIT (ch?y 1 l?n)
-- =====================================================

0  => x"00802083", -- LW  x1, 8(x0)    ; setpoint
1  => x"00C02383", -- LW  x7, 12(x0)   ; b0
2  => x"01002403", -- LW  x8, 16(x0)   ; b1
3  => x"01402483", -- LW  x9, 20(x0)   ; a1

-- x4 = e_prev = 0
4  => x"00000233", -- ADD x4, x0, x0

-- x5 = u_prev = 0
5  => x"000002B3", -- ADD x5, x0, x0

-- =====================================================
-- LOOP START (addr = 6)
-- =====================================================

-- feedback
6  => x"00002103", -- LW  x2, 0(x0)

-- e = setpoint - feedback
7  => x"402081B3", -- SUB x3, x1, x2

-- b0*e
8  => x"0033A533", -- MUL x10, x7, x3

-- b1*e_prev
9  => x"004425B3", -- MUL x11, x8, x4

-- a1*u_prev
10 => x"0054A633", -- MUL x12, x9, x5

-- u = b0e + b1e_prev
11 => x"00B506B3", -- ADD x13, x10, x11

-- u = u - a1*u_prev
12 => x"40C686B3", -- SUB x13, x13, x12

-- e_prev = e
13 => x"00018233", -- ADD x4, x3, x0

-- u_prev = u
14 => x"000682B3", -- ADD x5, x13, x0

-- output
15 => x"00D02223", -- SW  x13, 4(x0)

-- =====================================================
-- LOOP BACK
-- target = addr 6
-- current = addr 16
-- offset = (6-16)*4 = -40
-- =====================================================

16 => x"FC000CE3", -- BEQ x0,x0,-40

others => x"00000013" -- NOP

);

begin

process(A)
    variable addr : integer range 0 to 255;
begin
    -- Default
    RD <= (others => '0');

    -- Ch? x? lý khi A h?p l?
    if not is_x(A) then

        -- Alignment check
        if A(1 downto 0) /= "00" then
            assert false
            report "FATAL: Misaligned instruction address = " &
                   integer'image(to_integer(unsigned(A)))
            severity failure;
        end if;

        -- Range check
        if unsigned(A(31 downto 10)) /= 0 then
            report "WARNING: PC out of ROM range = " &
                   integer'image(to_integer(unsigned(A)))
            severity warning;
        end if;

        -- Address
        addr := to_integer(unsigned(A(9 downto 2)));

        -- Read ROM
        RD <= rom(addr);

    end if;
end process;

end rtl;