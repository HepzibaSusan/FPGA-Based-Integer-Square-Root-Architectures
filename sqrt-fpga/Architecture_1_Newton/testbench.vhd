library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_sqrt_arch1 is
end tb_sqrt_arch1;

architecture sim of tb_sqrt_arch1 is

    constant n : integer := 32;

    signal clk      : std_logic := '0';
    signal reset    : std_logic := '1';
    signal start    : std_logic := '0';
    signal A        : unsigned(63 downto 0);
    signal Result   : unsigned(31 downto 0);
    signal finished : std_logic;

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

    -- 10 ns clock period
    clk <= not clk after 5 ns;

    -- Instantiate Architecture 1
    DUT: entity work.sqrt_arch1
        generic map (
            n => n
        )
        port map (
            clk      => clk,
            reset    => reset,
            start    => start,
            A        => A,
            Result   => Result,
            finished => finished
        );

    stimulus: process

        variable cycles : integer;
        variable done   : boolean;

    begin

        -- Reset
        reset <= '1';
        wait for 20 ns;
        reset <= '0';

        wait until rising_edge(clk);
        wait for 1 ns;

        -- Run all seven tests
        for i in 0 to 6 loop

            report "Starting test number " &
                   integer'image(i+1)
                severity note;

            A <= test_inputs(i);
            start <= '1';

            -- Wait for input acceptance
            wait until rising_edge(clk);
            wait for 1 ns;

            cycles := 0;
            done := false;

            -- Wait for computation to finish
            for j in 1 to 50 loop

                wait until rising_edge(clk);
                wait for 1 ns;

                cycles := cycles + 1;

                if finished = '1' then
                    done := true;
                    exit;
                end if;

            end loop;

            assert done
                report "ERROR: Timeout waiting for finished"
                severity error;

            if done then

                if Result = expected_results(i) then

                    report "Test passed: " &
                           integer'image(i+1)
                        severity note;

                else

                    report "ERROR: Incorrect result in test " &
                           integer'image(i+1) &
                           ". Expected = " &
                           integer'image(to_integer(expected_results(i))) &
                           ", Actual = " &
                           integer'image(to_integer(Result))
                        severity error;

                end if;

                report "Computation cycles = " &
                       integer'image(cycles)
                    severity note;

            end if;

            -- Release start before next computation
            start <= '0';

            wait until rising_edge(clk);
            wait for 1 ns;

        end loop;

        report "ALL SEVEN TESTS COMPLETED!"
            severity note;

        wait;

    end process;

end sim;
