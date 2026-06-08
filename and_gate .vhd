--------------------------------------------------------------------------------
-- Kh?i AND - T?o PCSrc cho CPU RISC-V
-- PCSrc = Branch AND Zero
--
-- ??u vào:
--   Zero   : t? ALU (1 khi k?t qu? ALU = 0)
--   Branch : t? Main Decoder (1 khi l?nh là BEQ/BNE)
--
-- ??u ra:
--   PCSrc  : 1 khi Branch=1 và Zero=1 (r? nhánh), ng??c l?i = 0
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity and_gate is
    port(
        Zero   : in  std_logic;
        Branch : in  std_logic;
        PCSrc  : out std_logic
    );
end and_gate;

architecture rtl of and_gate is
begin
    PCSrc <= Zero and Branch;
end rtl;
