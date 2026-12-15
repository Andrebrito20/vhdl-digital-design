library IEEE;
use IEEE.STD_Logic_1164.all;
use IEEE.numeric_STD.all;

entity counterDown4 is 
	port (newTime : in std_logic_vector(6 downto 0);
			pulse : in std_logic;
			clk : in std_logic;
			force : in std_logic;
			timer : out std_logic_vector(6 downto 0);
			timerFinished : out std_logic);
end counterDown4;

architecture Behavioral of counterDown4 is
	signal s_count : unsigned(6 downto 0) := "0000000";
begin
	process(clk)
	begin
		if rising_edge(clk) then
			timerFinished <= '0';
			if (newTime /= "0000000") then
				s_count <= unsigned(newTime);
			elsif (pulse = '1') then
				if(s_count = "0000001") then
					timerFinished <= '1';
					if(force = '1') then
						s_count <= "0001010";
					end if;		
				else
					s_count <= s_count - 1;
				end if;
			end if;
		end if;
		timer <= std_logic_vector(s_count);
	end process;
end Behavioral;