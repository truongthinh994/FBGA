library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity imm_extend is
    port(
        instr   : in  std_logic_vector(31 downto 0);
        ImmSrc  : in  std_logic_vector(1 downto 0);
        imm_ext : out std_logic_vector(31 downto 0)
    );
end imm_extend;

architecture rtl of imm_extend is
    -- Không c?n khai báo signal trung gian n?u dùng kh?i ch?n tr?c ti?p, 
    -- nh?ng khai báo nh? b?n s? giúp code d? debug h?n trong Simulation.
begin

    process(instr, ImmSrc)
    begin
        case ImmSrc is
            -- =============================================
            -- I-type (ImmSrc = "00") : LW, ADDI...
            -- L?y 12 bit [31:20], kéo dài bit d?u 31 ra 32 bit
            -- =============================================
            when "00" =>
                imm_ext <= (31 downto 12 => instr(31)) & instr(31 downto 20);

            -- =============================================
            -- S-type (ImmSrc = "01") : SW
            -- Ghép [31:25] và [11:7], kéo dài bit d?u 31
            -- =============================================
            when "01" =>
                imm_ext <= (31 downto 12 => instr(31)) & instr(31 downto 25) & instr(11 downto 7);

            -- =============================================
            -- B-type (ImmSrc = "10") : BEQ, BNE...
            -- Ghép lo?n x? bit, bit 0 luôn là '0'
            -- =============================================
            when "10" =>
                imm_ext <= (31 downto 12 => instr(31)) & instr(7) & instr(30 downto 25) & instr(11 downto 8) & '0';

            -- =============================================
            -- M?c ??nh (Tránh Latch và x? lý các ki?u khác n?u c?n)
            -- =============================================
            when others =>
                imm_ext <= (others => '0');
        end case;
    end process;

end rtl;
