--------------------------------------------------------------------------------
-- Adder cho CPU RISC-V 32-bit
-- Dùng ?? tính:
--   1. PCPlus4 = PC + 4
--   2. PCTarget = PC + (ImmExt << 1) (cho branch/jump)
--   3. B?t k? phép c?ng 32-bit nào khác
--
-- ??u vào:
--   SrcA : 32-bit
--   SrcB : 32-bit
--
-- ??u ra:
--   Result : 32-bit (SrcA + SrcB)
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adder is
    port(
        SrcA   : in  std_logic_vector(31 downto 0);
        SrcB   : in  std_logic_vector(31 downto 0);
        Result : out std_logic_vector(31 downto 0)
    );
end adder;

architecture rtl_signed of adder is
begin
    Result <= std_logic_vector(signed(SrcA) + signed(SrcB));
end rtl_signed;
