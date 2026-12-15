library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity Proj9 is
	port(CLOCK_50 : in std_logic;
		  SW : in std_logic_vector(1 downto 0);
		  KEY : in std_logic_vector(2 downto 0);
		  HEX0 : out std_logic_vector(6 downto 0);
		  HEX1 : out std_logic_vector(6 downto 0);
		  HEX4 : out std_logic_vector(6 downto 0);
		  HEX5 : out std_logic_vector(6 downto 0);
		  LEDR : out std_logic_vector(0 downto 0));
end Proj9;

architecture Structural of Proj9 is
signal key0, key1, key2 : std_logic;
--sinal startstopControl
signal s_startstop : std_logic;
-- sinais inputRegister
signal s_timeExtra : std_logic_vector(2 downto 0);
signal s_timeAmassar, s_timeLevedar, s_timeCozedura : std_logic_vector(3 downto 0);
signal s_timeWait : std_logic_vector(6 downto 0);
-- sinais FSM
signal s_selectingTime : std_logic_vector(1 downto 0);
signal s_displayState : std_logic_vector(2 downto 0);
signal s_timeToCountOut : std_logic_vector(6 downto 0);
signal s_sumOfTimes : std_logic_vector(5 downto 0); 
signal s_resetStartstop, s_setStartstop, s_working, s_selectingProgram, s_forceTimeCozer : std_logic; 
-- sinal pulseGen 
signal s_pulse : std_logic;
-- sinais counter
signal s_timer : std_logic_vector(6 downto 0);
signal s_timerFinished : std_logic; 

begin

		
	debouncer0 : entity work.Debouncer(Behavioral)
								port map(refClk => CLOCK_50, --ins
											dirtyIn => KEY(0),
											pulsedOut => key0); --outs
										
	debouncer1 : entity work.Debouncer(Behavioral)
								port map(refClk => CLOCK_50, --ins
											dirtyIn => KEY(1),									
											pulsedOut => key1); --outs
	
	debouncer2 : entity work.Debouncer(Behavioral)
								port map(refClk => CLOCK_50, --ins
											dirtyIn => KEY(2),									
											pulsedOut => key2); --outs
	
											
	startstopControl : entity work.startstopControl(Behavioral)
								port map(clk => CLOCK_50,
											reset => s_resetStartstop,
											set => s_setStartstop,
											startstop => key1, --ins
											control => s_startstop); --outs
	
	inputRegister : entity work.inputRegister(Behavioral)
								port map(clk => CLOCK_50, --ins
											switch0 => SW(0),
											switch1 => SW(1),
											timeInput => key0,
											selectingProgram => s_selectingProgram,
											selectingTime => s_selectingTime,
											sumOfTimes => s_sumOfTimes, 		
											timeWait => s_timeWait, --outs
											timeAmassar => s_timeAmassar,
											timeLevedar => s_timeLevedar,
											timeCozedura => s_timeCozedura,
											timeExtra => s_timeExtra);
											
	controlFSM : entity work.controlFSM(Behavioral)
								port map(clk => CLOCK_50, --ins
											reset => key2,	
											timeWait => s_timeWait,	
											timeAmassar => s_timeAmassar,
											timeLevedar => s_timeLevedar,
											timeCozedura => s_timeCozedura,
											timeExtra => s_timeExtra,
											timerFinished => s_timerFinished,
											startStop => s_startstop,	
											displayState => s_displayState,		--outs
											resetStartstop => s_resetStartstop,
											setStartstop => s_setStartstop,
											working => s_working,
											outLed => LEDR(0),
											forceTimeCozer => s_forceTimeCozer,
											selectingProgram => s_selectingProgram,
											selectingTime => s_selectingTime,
											sumOfTimes => s_sumOfTimes,
											timeToCountOut => s_timeToCountOut);
											
											
	pulseGen : entity work.pulseGen(Behavioral)
								port map(clk => CLOCK_50, --ins
											reset => key2,
											startstop => s_startstop,
											pulse => s_pulse); --outs
	
	
	counterDown4 : entity work.counterDown4(Behavioral)
									port map(newTime => s_timeToCountOut, --ins
												pulse => s_pulse,
												clk => CLOCK_50,
												force => s_forceTimeCozer,
												timer => s_timer, --outs
												timerFinished => s_timerFinished);
											
	display : entity work.Display(Behavioral)	
									port map(clk => CLOCK_50, --ins
												working => s_working,	
												timer => s_timer,
												timeExtra => s_timeExtra,
												displayState => s_displayState,	
												sumOfTimes => s_sumOfTimes,	
												timeWait => s_timeWait,	
												decOut_0 => HEX0(6 downto 0),	 --outs
												decOut_1 => HEX1(6 downto 0),
												decOut_4 => HEX4(6 downto 0),
												decOut_5 => HEX5(6 downto 0));
											
end Structural;