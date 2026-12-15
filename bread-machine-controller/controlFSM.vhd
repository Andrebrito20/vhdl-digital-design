library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity controlFSM is
	port (clk : in std_logic;
			reset : in std_logic;
			timeWait : in std_logic_vector(6 downto 0);
			timeAmassar : in std_logic_vector(3 downto 0);
			timeLevedar : in std_logic_vector(3 downto 0);
			timeCozedura : in std_logic_vector(3 downto 0);
			timeExtra    : in std_logic_vector(2 downto 0);
			timerFinished : in std_logic; -- Deve ficar 1 por 1 ciclo clock
			startStop : in std_logic;
			forceTimeCozer : out std_logic := '0';
			displayState : out std_logic_vector(2 downto 0) := "011";
			resetStartstop : out std_logic;
			setStartstop : out std_logic := '0';
			working  : out std_logic;
			outLed : out std_logic;
			selectingProgram : out std_logic := '1';
			selectingTime : out std_logic_vector(1 downto 0) := "00"; --11 finishing, 10 extra
			sumOfTimes : out std_logic_vector(5 downto 0);
			timeToCountOut : out std_logic_vector(6 downto 0));
	
end controlFSM;

architecture Behavioral of controlFSM is
	
	type TState is (S0, S1, S2, S3, S4, S5, S6, S7, S8, S9, S10);
	signal pState, nState : TState;
	signal emFuncoes, waiting, s_working: std_logic := '0';
	signal s_timeAmassar, s_timeLevedar, s_timeCozedura: unsigned(5 downto 0) := "000000";
	signal timeToCount : unsigned(6 downto 0) := "0000000";
begin
	sync_proc : process(clk)
	begin
		if(rising_edge(clk)) then
			s_timeAmassar(3 downto 0) <= unsigned(timeAmassar(3 downto 0));
			s_timeLevedar(3 downto 0) <= unsigned(timeLevedar(3 downto 0));
			s_timeCozedura(3 downto 0) <= unsigned(timeCozedura(3 downto 0));

			sumOfTimes <= std_logic_vector(s_timeAmassar + s_timeLevedar + s_timeCozedura); --evitar mais sinais
			
			if(reset = '1') then
				pState <= S0;
			else 
				pState <= nState;
			end if;
		end if;
	end process;
	
	comb_proc : process(pState, timerFinished, timeAmassar)
	begin
		case pState is
			when S0 =>	-- funciona como reset
				forceTimeCozer <= '0';
				setStartstop <= '0';
				resetStartstop <= '1';
				waiting <= '0';
				displayState <= "011";
				emFuncoes <= '0';
				selectingProgram <= '1';
				selectingTime <= "00";
				timeToCount <= "0000000"; --Fica diferente de 0 um sinal de clock, comunicando com o counter
				if(timeAmassar = "1010") then
					resetStartstop <= '1';
					nState <= S1;
				elsif(timeAmassar = "1111") then
					resetStartstop <= '1'; --tem de levar reset pois irá iniciar o programa quando for 1
					nState <= S2;
				else 
					nState <= S0;
				end if;
			
			when S1 => --Programa C selecionado
				displayState <= "001";
				resetStartstop <= '0';
				if(timeAmassar = "1111") then
					nState <= S2;
				elsif(timeAmassar <= "0000") then --Reset por desselecionamento do programa
					nState <= S0;
				elsif (startStop = '1') then
					nState <= S3;
					resetStartstop <= '1';
				else 
					nState <= S1;
				end if;
						
			when S2 => --Programa R selecionado
				displayState <= "010";
				resetStartstop <= '0';
				if(timeAmassar = "1010") then
					nState <= S1;
				elsif(timeAmassar <= "0000") then --Reset por desselecionamento do programa
					nState <= S0;
				elsif (startStop = '1') then
					nState <= S3;
					resetStartstop <= '1';
				else 
					nState <= S2;
				end if;
			
			when S3 => --Selectionar tempo de finalização (ultima parte do projeto)
				resetStartstop <= '0';
				selectingProgram <= '0';
				selectingTime <= "11";
				displayState <= "100";
				if (startStop = '1') then
					if (timeWait = "0000000") then
						timeToCount(3 downto 0) <= unsigned(timeAmassar);
						nState <= S5;
					else
						timeToCount <= unsigned(timeWait);
						nState <= S4;
					end if;
				else
					nState <= S3;
				end if;
					
			
			when S4 => --Tempo de espera antes do começo (ultima parte do projeto)
				selectingProgram <= '0';
				timeToCount <= "0000000";
				waiting <= '1';
				displayState <= "011";
				emFuncoes <= '1';
				if(timerFinished = '1') then
					timeToCount(3 downto 0) <= unsigned(timeAmassar);
					nState <= S5;
				else 
					nState <= S4;
				end if;
			
			
			when S5 => --Amassar
				selectingProgram <= '0';
				timeToCount <= "0000000";
				waiting <= '0';
				displayState <= "011";
				emFuncoes <= '1';
				if(timerFinished = '1') then
					timeToCount(3 downto 0) <= unsigned(timeLevedar);
					nState <= S6;
				else 
					nState <= S5;
				end if;
					
			when S6 => --Levedar
				forceTimeCozer <= '1';
				selectingProgram <= '0';
				emFuncoes <= '1';
				timeToCount <= "0000000";
				if(timerFinished = '1') then
					--timeToCount(3 downto 0) <= "1010";
					nState <= S7;
				else 
					nState <= S6;
				end if;
					
			when S7 => --Cozer
				forceTimeCozer <= '0';
				selectingProgram <= '0';
				timeToCount <= "0000000";
				waiting <= '0';
				displayState <= "011";
				if(timerFinished = '1') then
					resetStartstop <= '1'; --tem de levar reset pois irá ser iniciado o timeExtra(se houver) quando for 1
					nState <= S8;
				else 
					nState <= S7;
				end if;
					
			when S8 => --estado de input de tempo extra
				displayState <= "000";
				emFuncoes <= '0';
				resetStartstop <= '0';
				selectingTime <= "10";
				if(startstop = '1') then	
					selectingTime <= "00";
					if (timeExtra = "000") then
						timeToCount <= "0000010";
						nState <= S10;
					else
						timeToCount <= "0000000"; --Provavelmente desnecessario
						timeToCount(2 downto 0) <= unsigned(timeExtra);
						nState <= S9;
					end if;
				else 
					nState <= S8;
				end if;
						
			when S9 => --tempo extra
				timeToCount <= "0000000";
				displayState <= "011";
				selectingTime <= "00";
				emFuncoes <= '1';
				if (timerFinished = '1') then
					timeToCount <= "0000010";
					nState <= S10;
				else 
					nState <= S9;
				end if;
			
			
			when S10 => --2 segundos de espera finais
				timeToCount <= "0000000";
				displayState <= "011";
				selectingTime <= "00";
				nState <= S0;
				emFuncoes <= '0';
				setStartstop <= '1';
				if(timerFinished = '1') then					
					nState <= S0;
				else 
					nState <= S10;
				end if;
		end case;
		s_working <= startstop and emFuncoes; 
		working <= s_working;
		outLed <= s_working and (not waiting);
		timeToCountOut <= std_logic_vector(timeToCount);
	end process;		
end Behavioral;
				
				
				

	
	