library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_sqrt_arch4 is
end tb_sqrt_arch4;

architecture test of tb_sqrt_arch4 is

    constant n : integer := 32;

    signal clk      : std_logic := '0';
    signal reset    : std_logic := '1';
    signal A        : unsigned(2*n-1 downto 0) := (others => '0');
    signal Result   : unsigned(n-1 downto 0);
    signal finished : std_logic;

    type input_array is array (0 to 6) of unsigned(2*n-1 downto 0);
    type output_array is array (0 to 6) of unsigned(n-1 downto 0);

    constant test_inputs : input_array := (
        to_unsigned(0, 2*n),
        to_unsigned(1, 2*n),
        to_unsigned(7, 2*n),
        to_unsigned(15, 2*n),
        to_unsigned(512, 2*n),
        to_unsigned(5499030, 2*n),
        to_unsigned(1194877489, 2*n)
    );

    constant expected_outputs : output_array := (
        to_unsigned(0, n),
        to_unsigned(1, n),
        to_unsigned(2, n),
        to_unsigned(3, n),
        to_unsigned(22, n),
        to_unsigned(2345, n),
        to_unsigned(34567, n)
    );

begin

    -- Instantiate Architecture 4
    uut: entity work.sqrt_arch4
        generic map (
            n => n
        )
        port map (
            clk      => clk,
            reset    => reset,
            A        => A,
            Result   => Result,
            finished => finished
        );

    -- Clock generation
    clk <= not clk after 5 ns;

    -- Test process
    stimulus: process
    begin

        -- Apply reset
        reset <= '1';
        wait for 20 ns;
        wait until rising_edge(clk);
        reset <= '0';

        -- Apply a new input every clock cycle
        for i in 0 to 6 loop
            wait until rising_edge(clk);
            A <= test_inputs(i);
        end loop;

        -- Wait for the pipeline to fill
        wait until finished = '1';
        wait for 1 ns;

        -- Check the outputs
        for i in 0 to 6 loop

            assert Result = expected_outputs(i)
                report "Test failed at output index " & integer'image(i)
                severity error;

            report "Test passed for output index " & integer'image(i)
                severity note;

            if i < 6 then
                wait until rising_edge(clk);
                wait for 1 ns;
            end if;

        end loop;

        report "All pipeline tests completed."
            severity note;

        wait;
    end process;

end test;
