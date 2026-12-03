LIBRARY ieee ;
USE ieee.std_logic_1164.all ;

ENTITY sseg7 IS
PORT ( bcd : IN STD_LOGIC_VECTOR(3 DOWNTO 0);
n : IN STD_LOGIC;
leds : OUT STD_LOGIC_VECTOR(1 TO 7);
neg : OUT STD_LOGIC_VECTOR(1 TO 7)) ;
END sseg7;

ARCHITECTURE Behavior OF sseg7 IS
BEGIN
    -- Active-low segments: only g is lit for a minus; all high is blank.
    neg <= "1111110" when n = '1' else "1111111";
	PROCESS (bcd)
	BEGIN	

		CASE bcd IS
			WHEN "0000" => leds <= "0010101";
			WHEN "0001" => leds <= "0110011";
			WHEN others => leds <= "0000000";
		END CASE;
	END PROCESS;
END Behavior;
