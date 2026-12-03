library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity tb_displays is end entity;

architecture test of tb_displays is
    signal digit : std_logic_vector(3 downto 0) := "0000";
    signal negative : std_logic := '0';
    signal digits, sign, status_digits, status_sign : std_logic_vector(1 to 7);
    type glyphs is array (0 to 15) of std_logic_vector(1 to 7);
    -- Preserve the lab's original digit/mirrored-digit mapping.
    constant expected : glyphs := (
        "0000001", "1001111", "0010010", "0000110",
        "1001100", "0100100", "0100000", "0001111",
        "0000000", "1111011", "0100000", "0100100",
        "1001100", "0000110", "0010010", "1001111");
begin
    number_display : entity work.ssseg port map (digit, negative, digits, sign);
    status_display : entity work.sseg7 port map (digit, negative, status_digits, status_sign);

    process
    begin
        wait for 1 ns;
        assert sign = "1111111" and status_sign = "1111111"
            report "Positive values must blank both active-low sign displays" severity failure;
        negative <= '1';
        wait for 1 ns;
        assert sign = "1111110" and status_sign = "1111110"
            report "Sign-only changes must show a minus without changing the digit" severity failure;
        negative <= '0';
        wait for 1 ns;
        assert sign = "1111111" and status_sign = "1111111"
            report "Negative-to-positive transitions must clear the sign" severity failure;
        for value in 0 to 15 loop
            digit <= std_logic_vector(to_unsigned(value, 4));
            wait for 1 ns;
            assert digits = expected(value) report "Lab digit mapping changed" severity failure;
        end loop;
        report "PASS: display glyphs and sign-only transitions";
        stop;
        wait;
    end process;
end architecture;
