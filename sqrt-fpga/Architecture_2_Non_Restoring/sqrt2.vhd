library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity sqrt_arch2 is
    generic (
        n : integer := 32
    );
    port (
        clk      : in  std_logic;
        reset    : in  std_logic;
        start    : in  std_logic;
        A        : in  unsigned(2*n-1 downto 0);
        Result   : out unsigned(n-1 downto 0);
        finished : out std_logic --signal to tell that sqrt has been calculated for the present input
    );
end sqrt_arch2;


architecture a2 of sqrt_arch2 is

    signal D       : unsigned(2*n-1 downto 0);
    signal R       : signed(2*n+1 downto 0);
    signal Z       : unsigned(n-1 downto 0);

    signal count   : integer range 0 to n; --counts the number of iterations
    signal busy    : std_logic; --Indicates that the circuit is calculating.
    signal wait_release : std_logic; --Prevents a new calculation from starting while the previous start signal is still high.

begin

    process(clk)

        variable R_temp : signed(2*n+1 downto 0);
        variable Z_temp : unsigned(n-1 downto 0);

    begin

        if rising_edge(clk) then

            if reset = '1' then

                D            <= (others => '0');
                R            <= (others => '0');
                Z            <= (others => '0');
                count        <= 0;
                busy         <= '0';
                wait_release <= '0';
                finished     <= '0';
                Result       <= (others => '0');

            else

                if busy = '0' then
                
                    if wait_release = '1' then
                        if start = '0' then
                            wait_release <= '0';
                        end if;

                    elsif start = '1' then

                        D            <= A;
                        R            <= (others => '0');
                        Z            <= (others => '0');
                        count        <= 0;
                        busy         <= '1';
                        finished     <= '0';

                    end if;

                elsif busy = '1' then

                    -- Step 1: Calculate new remainder

                    if R >= to_signed(0, R'length) then --checking if R is greater than or equal to zero
                        R_temp := shift_left(R, 2) --implementing R*4 as a left shift of 2 bits since 4=2^2
                                + resize(signed('0' & D(2*n-1 downto 2*n-2)), R'length) --D(2*n-1 downto 2*n-2) takes the 2 MSBs of D
                                - (shift_left(resize(signed('0' & Z), R'length), 2) --adding the 0 before a signed number tells it is positive signed number. This is to avoid a sign coversion of Z or D/2^2n-2 by mistake
                                    + to_signed(1, R'length));

                    else
                        R_temp := shift_left(R, 2) --implementing R*4 as a left shift of 2 bits since 4=2^2
                                + resize(signed('0' & D(2*n-1 downto 2*n-2)), R'length) --D(2*n-1 downto 2*n-2) takes the 2 MSBs of D
                                + (shift_left(resize(signed('0' & Z), R'length), 2) --adding the 0 before a signed number tells it is positive signed number. This is to avoid a sign coversion of Z or D/2^2n-2 by mistake
                                    + to_signed(3, R'length));

                    end if;


                    -- Step 2: Update square root

                    Z_temp := shift_left(Z, 1); --implementing 2*Z

                    if R_temp >= to_signed(0, R_temp'length) then
                        Z_temp(0) := '1';
                    else
                        Z_temp(0) := '0';
                    end if;


                    -- Step 3: Store updated remainder

                    R <= R_temp;


                    -- Step 4: Check final iteration

                    if count = n-1 then

                        Z <= Z_temp;
                        Result <= Z_temp;

                        finished <= '1';
                        busy <= '0';
                        wait_release <= '1';

                        count <= n;

                    else

                        Z <= Z_temp;

                        -- Shift D left by 2 bits
                        D <= shift_left(D, 2);

                        count <= count + 1;

                    end if;

                end if;

            end if;

        end if;

    end process;

end a2;
