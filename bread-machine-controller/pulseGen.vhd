library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity pulseGen is
	generic(F : positive := 50000000);
	port(clk : in std_logic;
		  reset : in std_logic;
		  startstop : in std_logic; --mesmo funcionamento que o reset
		  pulse : out std_logic);
end pulseGen;

architecture Behavioral of pulseGen is
	signal s: natural := 0;
begin
	process(clk)
	begin
		if rising_edge(clk) then
			if reset = '1' then s <= 0; pulse <= '0';
			elsif(startstop = '0') then s <= 0; pulse <= '0';
			elsif(s = F -1) then pulse <= '1'; s <= 0;
			else s <= s+1; pulse <= '0';
			end if;
		end if;
	end process;
end Behavioral;