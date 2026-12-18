library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_sqrt_arch3 is
end tb_sqrt_arch3;

architecture sim2 of tb_sqrt_arch3 is

    constant n : integer := 32;

    signal A      : unsigned(2*n-1 downto 0);
    signal Result : unsigned(n-1 downto 0);

    type input_array is array (0 to 6) of unsigned(63 downto 0);

    constant test_inputs : input_array := (
        to_unsigned(0,64),
        to_unsigned(1,64),
        to_unsigned(7,64),
        to_unsigned(15,64),
        to_unsigned(512,64),
        to_unsigned(5499030,64),
        to_unsigned(1194877489,64)
    );

    type result_array is array (0 to 6) of unsigned(31 downto 0);

    constant expected_results : result_array := (
        to_unsigned(0,32),
        to_unsigned(1,32),
        to_unsigned(2,32),
        to_unsigned(3,32),
        to_unsigned(22,32),
        to_unsigned(2345,32),
        to_unsigned(34567,32)
    );

begin

    DUT: entity work.sqrt_arch3
        generic map(n => n)
        port map(
            A      => A,
            Result => Result
        );

    stimulus: process
    begin

        for i in 0 to 6 loop

            A <= test_inputs(i);

            wait for 10 ns;

            assert Result = expected_results(i)
                report "ERROR: Incorrect square root!"
                severity error;

            report "Test passed: " & integer'image(i+1)
                severity note;

            report "Input = " &
                integer'image(to_integer(test_inputs(i)(31 downto 0))) &
                ", Result = " &
                integer'image(to_integer(Result))
                severity note;

        end loop;

        report "ALL SEVEN TESTS COMPLETED SUCCESSFULLY!"
            severity note;

        wait;
    end process;

end sim2;
