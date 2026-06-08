--------------------------------------------------------------------------------
-- 2-to-1 Multiplexer 32-bit
-- Ch?n gi?a two ??u vào d?a trên tín hi?u sel
--
-- sel = '0' ? Output = In0
-- sel = '1' ? Output = In1
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity mux2 is
    port(
        In0    : in  std_logic_vector(31 downto 0);
        In1    : in  std_logic_vector(31 downto 0);
        s      : in  std_logic;
        Output : out std_logic_vector(31 downto 0)
    );
end mux2;

architecture rtl of mux2 is
begin
    Output <= In0 when s = '0' else In1;
end rtl;
