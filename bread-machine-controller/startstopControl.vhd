library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity startstopControl is --Converte o funcionamento de uma KEY para um SWITCH
	port( clk : in std_logic;
			reset : in std_logic; 
			set : in std_logic;
			startstop : in std_logic;
			control : out std_logic);
end startstopControl;

architecture Behavioral of startstopControl is
signal last_startstop : std_logic;
signal s_control : std_logic := '0';
signal s_reseting : std_logic := '0';
begin
	
	process(clk)
	begin
		if(rising_edge(clk)) then
			if (set = '1') then
				s_control <= '1';
			else
				if (reset = '1') then
					s_reseting <= '1';
					s_control <= '0';
				end if;
				if (s_reseting = '1') then
					if (startstop = '0') then
						s_reseting <= '0';
					end if;
				else	
					if (startstop > last_startstop) then --Substituto de rising_edge(startstop) para ser sincrono com o clk
						if (s_control = '1') then
							s_control <= '0';
						else
							s_control <= '1';
						end if;
					end if;
				end if;
			end if;
			last_startstop <= startstop;
		end if;
	end process;
	control <= s_control;
end Behavioral;
