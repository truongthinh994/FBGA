library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
    port(
        SrcA       : in  std_logic_vector(31 downto 0);
        SrcB       : in  std_logic_vector(31 downto 0);
        ALUControl : in  std_logic_vector(2 downto 0);
        ALUResult  : out std_logic_vector(31 downto 0);
        Zero       : out std_logic
    );
end alu;

architecture behavioral of alu is
    -- Kh?i t?o giá tr? m?c ??nh ?? d?p t?t c?nh báo 0ns
    signal result_signed : signed(31 downto 0) := (others => '0');
begin
    
    process(SrcA, SrcB, ALUControl)
        variable a           : signed(31 downto 0);
        variable b           : signed(31 downto 0);
        variable product_64  : signed(63 downto 0);
    begin
        -- KI?M TRA METAVALUE: N?u ??u vào có 'U' ho?c 'X', ép k?t qu? v? 0
        -- ?i?u này c?c k? quan tr?ng ?? b?o v? ??a ch? b? nh? không b? l?ch bit (nh? l?i address = 2)
        if is_X(SrcA) or is_X(SrcB) or is_X(ALUControl) then
            result_signed <= (others => '0');
        else
            a := signed(SrcA);
            b := signed(SrcB);
            
            case ALUControl is
                when "000" =>   -- ADD: Tính toán phase-lag controller và ??a ch? b? nh? (LW/SW)
                    result_signed <= a + b;
                    
                when "001" =>   -- SUB: Tính Error (Setpoint - Feedback) và BEQ
                    result_signed <= a - b;
                    
                when "010" =>   -- MUL: Nhân h? s? phase-lag controller ??nh d?ng Q8.24
                    product_64 := a * b;
                    -- L?y 32 bit ? gi?a (t? bit 24 ??n 55) ?? gi? ?úng v? trí d?u ph?y t?nh
                    result_signed <= product_64(55 downto 24);
                    
                when others =>  -- Các mã l?nh khác m?c ??nh v? 0
                    result_signed <= (others => '0');
            end case;
        end if;
    end process;
    
    -- Gán k?t qu? ??u ra
    ALUResult <= std_logic_vector(result_signed);
    
    -- C? Zero: Ph?c v? cho l?nh nh?y BEQ (khi SrcA - SrcB = 0)
    Zero <= '1' when result_signed = x"00000000" else '0';
    
end behavioral;
