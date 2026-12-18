library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity sqrt_arch1 is
    generic (
        n : integer := 32
    );
    port (
        clk      : in  std_logic;
        reset    : in  std_logic;
        start    : in  std_logic;
        A        : in  unsigned(2*n-1 downto 0);
        Result   : out unsigned(n-1 downto 0);
        finished : out std_logic
    );
end sqrt_arch1;

architecture newton of sqrt_arch1 is

    signal A_reg        : unsigned(2*n-1 downto 0);
    signal x_reg        : unsigned(n downto 0);
    signal busy         : std_logic := '0';
    signal wait_release : std_logic := '0';

begin

    process(clk)

        variable highest_index : integer;
        variable initial_exp   : integer;

        variable quotient_full : unsigned(2*n-1 downto 0);
        variable quotient      : unsigned(n downto 0);

        variable sum_value     : unsigned(n+1 downto 0);
        variable next_x        : unsigned(n downto 0);

    begin

        if rising_edge(clk) then

            if reset = '1' then

                A_reg        <= (others => '0');
                x_reg        <= (others => '0');
                Result       <= (others => '0');
                finished     <= '0';
                busy         <= '0';
                wait_release <= '0';

            else

                if busy = '0' then

                    if wait_release = '1' then

                        if start = '0' then
                            wait_release <= '0';
                        end if;

                    elsif start = '1' then

                        finished <= '0';

                        if A = 0 then

                            Result       <= (others => '0');
                            finished     <= '1';
                            wait_release <= '1';

                        else

                            -- Find the highest set bit of A
                            highest_index := 0;

                            for i in 0 to 2*n-1 loop
                                if A(i) = '1' then
                                    highest_index := i;
                                end if;
                            end loop;

                            -- Calculate initial exponent
                            initial_exp := (highest_index + 2) / 2;

                            -- Load A and initial estimate
                            A_reg <= A;
                            x_reg <= shift_left(to_unsigned(1, n+1),initial_exp); -- initial estimate, x_reg is 33 bit wide
                            busy <= '1';

                        end if;

                    end if;

                else

                    -- Newton iteration: quotient = A / x
                    quotient_full :=
                        A_reg / resize(x_reg, 2*n); --64 bit quotient

                    quotient := resize(quotient_full, n+1); --resizing as 33bit quotient to add with 33bit x_reg

                    -- next_x = (x + A/x) / 2
                    sum_value := resize(x_reg, n+2) + resize(quotient, n+2); --34 bit sum value since we are adding two 33 bit terms and a carry may imply an extra bit, so 34 (indexes are from n+1 to 0)

                    next_x := sum_value(n+1 downto 1); -- next_x is obtained by diving the sum by 2, which means shifting right by 1 bit (2^1 =2)

                    -- Check convergence
                    if next_x >= x_reg then

                        Result <= resize(x_reg, n);

                        finished <= '1';
                        busy <= '0';
                        wait_release <= '1';

                    else

                        x_reg <= next_x;

                    end if;

                end if;

            end if;

        end if;

    end process;

end newton;
