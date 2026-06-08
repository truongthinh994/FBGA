--------------------------------------------------------------------------------
-- Main Decoder (Control Unit) cho CPU RISC-V
-- T?o các tín hi?u ?i?u khi?n d?a trên opcode
--
-- ??u vào:
--   opcode : 7-bit t? l?nh (instr(6 downto 0))
--
-- ??u ra:
--   RegWrite  : ghi vào Register File
--   ImmSrc    : lo?i immediate (2-bit)
--   ALUSrc    : ch?n toán h?ng ALU (0 = RD2, 1 = ImmExt)
--   MemWrite  : ghi vào Data Memory
--   ResultSrc : ch?n k?t qu? ghi vào thanh ghi (0 = ALUResult, 1 = ReadData)
--   Branch    : tín hi?u branch (k?t h?p v?i Zero ?? t?o PCSrc)
--   ALUOp     : mã op cho ALU Decoder (2-bit)
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity main_decoder is
    port(
        opcode     : in  std_logic_vector(6 downto 0);
        
        RegWrite   : out std_logic;
        ImmSrc     : out std_logic_vector(1 downto 0);
        ALUSrc     : out std_logic;
        MemWrite   : out std_logic;
        ResultSrc  : out std_logic;
        Branch     : out std_logic;
        ALUOp      : out std_logic_vector(1 downto 0)
    );
end main_decoder;

architecture rtl of main_decoder is
begin
    process(opcode)
    begin
        -- Default values
        RegWrite   <= '0';
        ImmSrc     <= "00";
        ALUSrc     <= '0';
        MemWrite   <= '0';
        ResultSrc  <= '0';
        Branch     <= '0';
        ALUOp      <= "00";
        
        if not is_X(opcode) then
            case opcode is
                when "0000011" => -- LW
                    RegWrite   <= '1';
                    ImmSrc     <= "00";
                    ALUSrc     <= '1';
                    ResultSrc  <= '1';
                    ALUOp      <= "00";
                    
                when "0100011" => -- SW
                    ImmSrc     <= "01";
                    ALUSrc     <= '1';
                    MemWrite   <= '1';
                    ALUOp      <= "00";
                    
                when "0110011" => -- R-type (ADD, SUB, MUL...)
                    RegWrite   <= '1';
                    ALUSrc     <= '0';
                    ALUOp      <= "10";

                when "0010011" => -- ADDI (M?I C?P NH?T)
                    RegWrite   <= '1';
                    ImmSrc     <= "00";
                    ALUSrc     <= '1';
                    ResultSrc  <= '0';
                    ALUOp      <= "10";
                    
                when "1100011" => -- BEQ
                    ImmSrc     <= "10";
                    ALUSrc     <= '0';
                    Branch     <= '1';
                    ALUOp      <= "01";
                    
                when others =>
                    null; 
            end case;
        end if;
    end process;
end rtl;
