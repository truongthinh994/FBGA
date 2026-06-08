library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity register_file is
    port(
        clk     : in  std_logic;
        A1      : in  std_logic_vector(4 downto 0); -- ??a ch? ??c 1 (rs1)
        A2      : in  std_logic_vector(4 downto 0); -- ??a ch? ??c 2 (rs2)
        A3      : in  std_logic_vector(4 downto 0); -- ??a ch? ghi (rd)
        WD3     : in  std_logic_vector(31 downto 0);-- D? li?u ghi
        WE3     : in  std_logic;                    -- Tín hi?u cho phép ghi
        RD1     : out std_logic_vector(31 downto 0);-- D? li?u ??c 1
        RD2     : out std_logic_vector(31 downto 0) -- D? li?u ??c 2
    );
end register_file;

architecture behavioral of register_file is
    type reg_array is array (0 to 31) of std_logic_vector(31 downto 0);
    -- Kh?i t?o t?t c? b?ng 0, ??m b?o x0 và các thanh ghi khác có giá tr? xác ??nh ban ??u
    signal regs : reg_array := (others => (others => '0'));
    
begin

    -- 1. WRITE PROCESS (??ng b? theo Clock)
    -- D? li?u ch? ???c ch?t vào thanh ghi t?i c?nh lên c?a clock
    process(clk)
    begin
        if rising_edge(clk) then
            -- Ch? ghi khi WE3=1 và ??a ch? rd (A3) không ph?i là x0
            if WE3 = '1' and (not is_X(A3)) then
                if to_integer(unsigned(A3)) /= 0 then
                    regs(to_integer(unsigned(A3))) <= WD3;
                end if;
            end if;
        end if;
    end process;
    
    -- 2. READ PROCESS RD1 (T? h?p - Asynchronous Read)
    -- ??c tr?c ti?p t? m?ng thanh ghi, không l?y tr?c ti?p t? WD3 ?? tránh Combinational Loop
    process(A1, regs)
        variable addr1_v : integer;
    begin
        if is_X(A1) then
            RD1 <= (others => '0');
        else
            addr1_v := to_integer(unsigned(A1));
            if addr1_v = 0 then
                RD1 <= (others => '0'); -- Quy t?c RISC-V: x0 luôn luôn là 0
            else
                RD1 <= regs(addr1_v);
            end if;
        end if;
    end process;
    
    -- 3. READ PROCESS RD2 (T? h?p - Asynchronous Read)
    process(A2, regs)
        variable addr2_v : integer;
    begin
        if is_X(A2) then
            RD2 <= (others => '0');
        else
            addr2_v := to_integer(unsigned(A2));
            if addr2_v = 0 then
                RD2 <= (others => '0'); -- Quy t?c RISC-V: x0 luôn luôn là 0
            else
                RD2 <= regs(addr2_v);
            end if;
        end if;
    end process;

end behavioral;
