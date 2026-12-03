library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ALU is
port (clk, res : in std_logic;
		A, B 	: in std_logic_vector(7 downto 0);
		OP	 	: in unsigned(7 downto 0);
		neg 	: out std_logic;
		result	:	out std_logic_vector(7 downto 0)
		);
end ALU;

architecture calc of ALU is
    signal temp_result : std_logic_vector(7 downto 0);
begin
process (clk, res)
	begin

	if res = '1' then
		temp_result <= "00000000";
	elsif rising_edge(clk) then
		case OP is
			when "00000001" => temp_result <= std_logic_vector(unsigned(A) + unsigned(B));
			when "00000010" => temp_result <= std_logic_vector(unsigned(A) - unsigned(B));
			when "00000100" => temp_result <= NOT A;
			when "00001000" => temp_result <= NOT A OR NOT B;
			when "00010000" => temp_result <= NOT A AND NOT B;
			when "00100000" => temp_result <= A AND B;
			when "01000000" => temp_result <= A XOR B;
			when "10000000" =>	temp_result <= A OR B;

			when others => temp_result <= "00000000";
		end case;
end if;
end process;

    result <= temp_result;
    neg <= temp_result(7);
end calc;
