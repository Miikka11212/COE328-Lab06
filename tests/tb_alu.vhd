library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity tb_alu is end entity;

architecture test of tb_alu is
    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal a, b, basic_result : std_logic_vector(7 downto 0) := (others => '0');
    signal basic_op : unsigned(7 downto 0) := (others => '0');
    signal extended_op : unsigned(15 downto 0) := (others => '0');
    signal upper, lower : std_logic_vector(3 downto 0);
    signal basic_sign, extended_sign : std_logic;
begin
    basic : entity work.ALU port map (clk, reset, a, b, basic_op, basic_sign, basic_result);
    extended : entity work.SECOND_ALU port map (clk, reset, a, b, extended_op, extended_sign, upper, lower);

    process
        variable av, bv, expected_basic, expected_extended : unsigned(7 downto 0);
        procedure tick is
        begin
            clk <= '0'; wait for 1 ns;
            clk <= '1'; wait for 1 ns;
        end procedure;
    begin
        wait for 1 ns;
        assert basic_result = x"00" and basic_sign = '0'
            report "Basic ALU reset must drive both the result and sign" severity failure;
        assert (upper & lower) = x"00" and extended_sign = '0'
            report "Extended ALU reset failed" severity failure;
        reset <= '0';
        for left_value in 0 to 255 loop
            av := to_unsigned(left_value, 8);
            a <= std_logic_vector(av);
            for right_value in 0 to 255 loop
                bv := to_unsigned(right_value, 8);
                b <= std_logic_vector(bv);
                for operation in 0 to 7 loop
                    basic_op <= shift_left(to_unsigned(1, 8), operation);
                    extended_op <= shift_left(to_unsigned(1, 16), operation);
                    case operation is
                        when 0 => expected_basic := av + bv; expected_extended := bv - 9;
                        when 1 => expected_basic := av - bv; expected_extended := bv(3 downto 0) & bv(7 downto 4);
                        when 2 => expected_basic := not av; expected_extended := shift_left(av, 2);
                        when 3 => expected_basic := (not av) or (not bv); expected_extended := not (av and bv);
                        when 4 =>
                            expected_basic := (not av) and (not bv);
                            if av > bv then expected_extended := av; else expected_extended := bv; end if;
                        when 5 =>
                            expected_basic := av and bv;
                            -- The original lab operation reverses B and flips alternating bits.
                            for bit_index in 0 to 7 loop
                                expected_extended(7 - bit_index) := bv(bit_index);
                                if bit_index mod 2 = 0 then
                                    expected_extended(7 - bit_index) := not bv(bit_index);
                                end if;
                            end loop;
                        when 6 => expected_basic := av xor bv; expected_extended := (others => '0');
                        when 7 => expected_basic := av or bv; expected_extended := av(7 downto 4) & bv(3 downto 0);
                    end case;
                    tick;
                    assert basic_result = std_logic_vector(expected_basic)
                        report "Basic ALU mismatch for operation " & integer'image(operation) severity failure;
                    assert (upper & lower) = std_logic_vector(expected_extended)
                        report "Extended ALU mismatch for operation " & integer'image(operation) severity failure;
                    assert basic_sign = expected_basic(7) and extended_sign = expected_extended(7)
                        report "Sign must reflect result bit 7" severity failure;
                end loop;
            end loop;
        end loop;
        basic_op <= (others => '0'); extended_op <= (others => '0'); tick;
        assert basic_result = x"00" and (upper & lower) = x"00"
            report "Disabled operations must return zero" severity failure;
        basic_op <= to_unsigned(3, 8); extended_op <= to_unsigned(3, 16); tick;
        assert basic_result = x"00" and (upper & lower) = x"00"
            report "Non-one-hot operations must return zero" severity failure;
        extended_op <= x"8000"; tick;
        assert (upper & lower) = x"00" report "Unimplemented opcode must return zero" severity failure;
        reset <= '1'; wait for 1 ns;
        assert basic_result = x"00" and basic_sign = '0' and (upper & lower) = x"00" and extended_sign = '0'
            report "Asynchronous reset failed" severity failure;
        report "PASS: both ALUs, all 65,536 operand pairs x 8 operations, signs, invalid opcodes, and resets";
        stop;
        wait;
    end process;
end architecture;
