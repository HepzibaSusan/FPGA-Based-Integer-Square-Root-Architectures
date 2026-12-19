library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_sqrt_arch2 is
end tb_sqrt_arch2;

architecture sim of tb_sqrt_arch2 is

    constant n : integer := 32;

    -- DUT signals
    signal clk      : std_logic := '0';
    signal reset    : std_logic := '1';
    signal start    : std_logic := '0';
    signal A        : unsigned(2*n-1 downto 0);
    signal Result   : unsigned(n-1 downto 0);
    signal finished : std_logic;

    -- Array of test inputs
    type input_array is array (0 to 6) of unsigned(63 downto 0);

    constant test_inputs : input_array := (
        to_unsigned(0, 64),
        to_unsigned(1, 64),
        to_unsigned(7, 64),
        to_unsigned(15, 64),
        to_unsigned(512, 64),
        to_unsigned(5499030, 64),
        to_unsigned(1194877489, 64)
    );

    -- Array of expected square-root results
    type result_array is array (0 to 6) of unsigned(31 downto 0);

    constant expected_results : result_array := (
        to_unsigned(0, 32),
        to_unsigned(1, 32),
        to_unsigned(2, 32),
        to_unsigned(3, 32),
        to_unsigned(22, 32),
        to_unsigned(2345, 32),
        to_unsigned(34567, 32)
    );

begin

    -- Clock generation: 10 ns period
    clk <= not clk after 5 ns;

    -- Instantiate Architecture 2
    DUT: entity work.sqrt_arch2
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

    -- Test stimulus
    stimulus: process

        variable cycles : integer;
        variable done   : boolean;

    begin

        -- Apply reset
        reset <= '1';
        wait for 20 ns;

        reset <= '0';
        wait until rising_edge(clk);
        wait for 1 ns;

        -- Test all seven inputs
        for i in 0 to 6 loop

            report "Starting test number "
                & integer'image(i+1)
                severity note;

            -- Apply input and start calculation
            A <= test_inputs(i);
            start <= '1';

            -- Wait for DUT to accept the input
            -- This cycle is NOT counted
            wait until rising_edge(clk);
            wait for 1 ns;

            -- Initialize cycle counter
            cycles := 0;
            done := false;

            -- Wait for computation to finish
            for j in 1 to 40 loop

                wait until rising_edge(clk);
                wait for 1 ns;

                cycles := cycles + 1;

                -- Check completion
                if finished = '1' then
                    done := true;
                    exit;
                end if;

            end loop;

            -- Check whether calculation completed
            assert done
                report "ERROR: Timeout waiting for finished"
                severity error;

            -- Check square-root result
            assert Result = expected_results(i)
                report "ERROR: Incorrect square root!"
                severity error;

            report "Test passed: "
                & integer'image(i+1)
                severity note;

            -- Check number of computation cycles
            assert cycles = 32
                report "ERROR: Expected 32 computation cycles"
                severity error;

            report "Computation cycles = "
                & integer'image(cycles)
                severity note;

            -- Release start before next computation
            start <= '0';

            wait until rising_edge(clk);
            wait for 1 ns;

        end loop;

        -- All tests completed
        report "ALL SEVEN TESTS COMPLETED SUCCESSFULLY!"
            severity note;

        wait;

    end process;

end sim;
