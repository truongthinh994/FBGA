--------------------------------------------------------------------------------
-- ALU Decoder - T?o ALUControl 3-bit cho CPU phase-lag controller
-- H? tr?: LW, SW, BE1, ADD, SUB, MUL
-- Có x? lý ??y ?? op_5 (bit 26) và funct7_5 (bit 25)
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu_decoder is
    port(
        ALUOp       : in  std_logic_vector(1 downto 0);
        funct3      : in  std_logic_vector(2 downto 0);
        op_5        : in  std_logic;  -- instr(5)
        funct7_5    : in  std_logic;  -- instr(30)
        ALUControl  : out std_logic_vector(2 downto 0)
    );
end alu_decoder;

architecture rtl of alu_decoder is
begin
process(ALUOp, funct3, op_5, funct7_5) -- Danh sách nh?y c? th?
begin
    -- M?c ??nh an toàn: Phép c?ng (dùng cho LW/SW và tính PC)
    ALUControl <= "000"; 

    if not (is_X(ALUOp) or is_X(funct3)) then
        case ALUOp is
            when "00" =>   -- LW, SW (Luôn là ADD ?? tính ??a ch?)
                ALUControl <= "000";
                
            when "01" =>   -- BE1 (Luôn là SUB ?? so sánh)
                ALUControl <= "001";
                
            when "10" =>   -- R-type
                case funct3 is
                    when "000" =>   -- ADD / SUB
                        if op_5 = '1' and funct7_5 = '1' then
                            ALUControl <= "001"; -- SUB
                        else
                            ALUControl <= "000"; -- ADD
                        end if;
                    when "010" =>   -- MUL (116.16 cho phase-lag controller)
                        ALUControl <= "010";
                    when others =>
                        ALUControl <= "000"; -- M?c ??nh v? ADD thay vì 111 ?? tránh l?i ??a ch?
                end case;
                
            when others =>
                ALUControl <= "000";
        end case;
    end if;
end process;
end rtl;
