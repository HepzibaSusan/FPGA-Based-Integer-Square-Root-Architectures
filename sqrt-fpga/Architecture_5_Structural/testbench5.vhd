
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_sqrt_arch5 is
end tb_sqrt_arch5;

architecture simulation of tb_sqrt_arch5 is

    constant n : integer := 32;

    signal clk      : std_logic := '0';
    signal reset    : std_logic := '1';
    signal start    : std_logic := '0';
    signal A        : unsigned(2*n-1 downto 0) := (others => '0');
    signal Result   : unsigned(n-1 downto 0);
    signal finished : std_logic;

    constant CLK_PERIOD : time := 10 ns;

    type input_array is array (0 to 6) of unsigned(63 downto 0);
    type result_array is array (0 to 6) of unsigned(31 downto 0);

    constant test_inputs : input_array := (
        to_unsigned(0, 64),
        to_unsigned(1, 64),
        to_unsigned(7, 64),
        to_unsigned(15, 64),
        to_unsigned(512, 64),
        to_unsigned(5499030, 64),
        to_unsigned(1194877489, 64)
    );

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

    -- Clock generation
    clk <= not clk after CLK_PERIOD/2;

    -- DUT
    DUT: entity work.sqrt_arch5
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

    -- Test process
    stimulus: process
        variable timeout_count : integer;
    begin

        -- Reset
        reset <= '1';
        wait for 3*CLK_PERIOD;
        wait until rising_edge(clk);
        reset <= '0';

        wait until rising_edge(clk);

        for i in 0 to 6 loop

            -- Apply input
            A <= test_inputs(i);
            start <= '1';

            -- Start the computation
            wait until rising_edge(clk);
            start <= '0';

            -- Wait for completion, with timeout
            timeout_count := 0;

            while finished /= '1' and timeout_count < 200 loop
                wait until rising_edge(clk);
                timeout_count := timeout_count + 1;
            end loop;

            wait for 1 ns;

            -- Check result
            if finished = '1' then
                if Result = expected_results(i) then
                    report "Test " & integer'image(i) &
                           " PASSED. Input = " &
                           integer'image(to_integer(test_inputs(i)(31 downto 0)));
                else
                    report "Test " & integer'image(i) &
                           " FAILED. Expected = " &
                           integer'image(to_integer(expected_results(i))) &
                           ", Got = " &
                           integer'image(to_integer(Result))
                           severity error;
                end if;
            else
                report "Test " & integer'image(i) &
                       " TIMEOUT: computation did not finish."
                       severity error;
            end if;

            -- Allow the FSM to return to IDLE
            wait until rising_edge(clk);

        end loop;

        report "All Architecture 5 tests completed.";
        wait;

    end process;

end simulation;
