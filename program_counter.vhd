library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity program_counter is
    port(
        clk    : in  std_logic;
        PCNext : in  std_logic_vector(31 downto 0);
        PC     : out std_logic_vector(31 downto 0)
    );
end program_counter;

architecture rtl of program_counter is
    -- Kh?i t?o giá tr? ban ??u là 0 tr?c ti?p
    signal pc_reg : std_logic_vector(31 downto 0) := (others => '0');
begin
    process(clk)
    begin
        if rising_edge(clk) then
            -- Ch? c?p nh?t n?u PCNext là giá tr? xác ??nh (không ph?i U, X, Z...)
            -- ?i?u này ng?n giá tr? rác t?i 0ns ghi ?è vào s? 0 ban ??u
            if not is_X(PCNext) then
                pc_reg <= PCNext;
            end if;
        end if;
    end process;
    
    PC <= pc_reg;
end rtl;
