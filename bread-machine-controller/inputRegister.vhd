library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity inputRegister is
	port( clk : in std_logic;
			switch0 : in std_logic;
			switch1 : in std_logic;
			timeInput : in std_logic; -- vai ser ligado a key0
			selectingProgram : in std_logic;
			selectingTime : in std_logic_vector(1 downto 0) := "00"; --01 finishing, 10 extra
			sumOfTimes: in std_logic_vector(5 downto 0);
			timeWait : out std_logic_vector(6 downto 0);
		   timeAmassar : out std_logic_vector(3 downto 0) := "0000";
			timeLevedar : out std_logic_vector(3 downto 0);
			timeCozedura : out std_logic_vector(3 downto 0);
			timeExtra    : out std_logic_vector(2 downto 0));
end inputRegister;

architecture Behavioral of inputRegister is
signal last_timeInput : std_logic;
signal s_timeExtra : unsigned(2 downto 0) := "000";
signal s_timeWait : unsigned(6 downto 0) := "0000000";
signal s_sumOfTimes : unsigned(5 downto 0) := "000000";
begin
	process(clk)
	begin
		if (rising_edge(clk)) then
			s_sumOfTimes <= unsigned(sumOfTimes);
			if(selectingProgram = '1') then
				s_timeExtra <= "000";
				s_timeWait <= "0000000";
				if (switch0 > switch1) then 
					timeAmassar <= "1010";
					timeLevedar <= "0100";
					timeCozedura <= "1010";
				elsif (switch1 > switch0) then
					timeAmassar <= "1111";
					timeLevedar <= "1000";
					timeCozedura <= "1010";
				elsif (switch0 /= '1') then --Seram ambos 0
					timeAmassar <= "0000"; --Suficiente informação para a FSM voltar ao estado 0				--Se ambos forem 1 nada é atualizado
				end if;
			end if;
			if(selectingTime = "11") then
				if(timeInput > last_timeInput) then
					if(s_timeWait + unsigned(sumOfTimes) = "1011010") then --Se estiver a 90 volta para 0
						s_timeWait <= "0000000";
					else
						s_timeWait <= s_timeWait + 10;
						if(s_timeWait + unsigned(sumOfTimes) + 10 > "1011010") then --Se passar 90 vai para 90, o +10 resolve um bug
							s_timeWait <= "1011010" - unsigned(sumOfTimes);
						end if;
					end if;
				end if;
			else
				if(timeInput > last_timeInput) then
					if(s_timeExtra = "101") then --Se estiver a 90 volta para 0
						s_timeExtra <= "000";
					else
						s_timeExtra <= s_timeExtra + 1;
					end if;
				end if;
			end if;
			last_timeInput <= timeInput;
			timeExtra <= std_logic_vector(s_timeExtra);
			timeWait <= std_logic_vector(s_timeWait);
		end if;	
	end process;
end Behavioral;
		
	