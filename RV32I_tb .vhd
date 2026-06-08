--------------------------------------------------------------------------------
-- TESTBENCH CHO CPU RV32I
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity RV32I_tb is
end RV32I_tb;

architecture sim of RV32I_tb is
    signal clk         : std_logic := '0';
    signal feedback_in : std_logic_vector(31 downto 0) := (others => '0');
    signal phase_lag_out : std_logic_vector(31 downto 0);
    
    constant CLK_PERIOD : time := 2 us;
    
begin
    uut: entity work.RV32I port map(clk, feedback_in, phase_lag_out);
    
    -- Clock
    clk <= not clk after CLK_PERIOD/2;
    
    -- Test
process
begin
    -- Set feedback = 0.3 (Q8.24 = 0x004CCCCD)
    feedback_in <= x"004CCCCD";

    wait for 500 us;

    report "Simulation completed";
    wait;
end process;
    
end sim;
