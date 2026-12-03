library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity tb_control is end entity;

architecture test of tb_control is
    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal enable : std_logic := '0';
    signal data_in : std_logic := '0';
    signal address : std_logic_vector(3 downto 0) := (others => '0');
    signal register_input, register_output, decoded3 : std_logic_vector(7 downto 0) := (others => '0');
    signal decoded4 : std_logic_vector(15 downto 0);
    signal student, state : std_logic_vector(3 downto 0);
    type state_sequence is array (0 to 8) of natural;
    constant states : state_sequence := (0, 4, 3, 2, 1, 8, 7, 6, 5);
    constant digits : state_sequence := (5, 2, 2, 1, 0, 5, 3, 8, 9);
begin
    register8 : entity work.latch1 port map (register_input, reset, clk, register_output);
    controller : entity work.fsm port map (clk, data_in, reset, student, state);
    decoder4 : entity work.decoder4to16 port map (address, enable, decoded4);
    decoder3 : entity work.decoder3to8 port map (address(2 downto 0), enable, decoded3);

    process
        procedure tick is
        begin
            clk <= '0'; wait for 1 ns;
            clk <= '1'; wait for 1 ns;
        end procedure;
    begin
        wait for 1 ns;
        assert register_output = x"00" and state = x"0" and student = x"5"
            report "Register/FSM reset failed" severity failure;
        reset <= '0';
        register_input <= x"A5";
        wait for 1 ns;
        assert register_output = x"00" report "Register must wait for a rising edge" severity failure;
        for cycle in 1 to 18 loop
            data_in <= not data_in;
            tick;
            assert unsigned(state) = states(cycle mod 9) and unsigned(student) = digits(cycle mod 9)
                report "Original nine-state controller state_sequence changed" severity failure;
            assert register_output = x"A5" report "Register did not capture input" severity failure;
        end loop;
        for value in 0 to 15 loop
            address <= std_logic_vector(to_unsigned(value, 4));
            enable <= '1'; wait for 1 ns;
            assert unsigned(decoded4) = shift_left(to_unsigned(1, 16), value)
                report "4-to-16 decoder mismatch" severity failure;
            assert unsigned(decoded3) = shift_left(to_unsigned(1, 8), value mod 8)
                report "3-to-8 decoder mismatch" severity failure;
            enable <= '0'; wait for 1 ns;
            assert decoded4 = x"0000" and decoded3 = x"00"
                report "Decoder disable failed" severity failure;
        end loop;
        address <= "0X00"; enable <= '1'; wait for 1 ns;
        assert decoded4 = x"0000" and decoded3 = x"00"
            report "Unknown decoder address must disable all outputs" severity failure;
        reset <= '1'; wait for 1 ns;
        assert register_output = x"00" and state = x"0"
            report "Asynchronous register/FSM reset failed" severity failure;
        report "PASS: input register, FSM sequence, decoder inputs, enables, and unknown values";
        stop;
        wait;
    end process;
end architecture;
