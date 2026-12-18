library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity sqrt_arch4 is
    generic (
        n : integer := 32
    );
    port (
        clk      : in  std_logic;
        reset    : in  std_logic;
        A        : in  unsigned(2*n-1 downto 0);
        Result   : out unsigned(n-1 downto 0);
        finished : out std_logic
    );
end sqrt_arch4;

architecture pipelined of sqrt_arch4 is

    -- Arrays to store intermediate values at each stage
    type D_array is array (1 to n) of unsigned(2*n-1 downto 0);
    type R_array is array (1 to n) of signed(2*n+1 downto 0);
    type Z_array is array (1 to n) of unsigned(n-1 downto 0);

    signal D_pipe : D_array;
    signal R_pipe : R_array;
    signal Z_pipe : Z_array;

    -- Indicates when the pipeline contains valid results
    signal valid_pipe : std_logic_vector(1 to n);

begin

    process(clk)

        variable D_var  : unsigned(2*n-1 downto 0);
        variable R_var  : signed(2*n+1 downto 0);
        variable Z_var  : unsigned(n-1 downto 0);
        variable R_temp : signed(2*n+1 downto 0);

    begin

        if rising_edge(clk) then

            if reset = '1' then

                for i in 1 to n loop
                    D_pipe(i) <= (others => '0');
                    R_pipe(i) <= (others => '0');
                    Z_pipe(i) <= (others => '0');
                    valid_pipe(i) <= '0';
                end loop;

            else

                -- First pipeline stage receives a new input A
                valid_pipe(1) <= '1';

                -- Advance the valid signal through the pipeline
                for i in 2 to n loop
                    valid_pipe(i) <= valid_pipe(i-1);
                end loop;

                -- Perform one iteration in each pipeline stage
                for i in 1 to n loop

                    -- Get input values for the current stage
                    if i = 1 then

                        D_var := A;
                        R_var := (others => '0');
                        Z_var := (others => '0');

                    else

                        D_var := D_pipe(i-1);
                        R_var := R_pipe(i-1);
                        Z_var := Z_pipe(i-1);

                    end if;

                    -- Step 1: Calculate new remainder
                    if R_var >= to_signed(0, R_var'length) then

                        R_temp := shift_left(R_var, 2)
                            + resize(signed('0' & D_var(2*n-1 downto 2*n-2)), R_var'length)
                            - (shift_left(resize(signed('0' & Z_var), R_var'length), 2)
                                + to_signed(1, R_var'length));

                    else

                        R_temp := shift_left(R_var, 2)
                            + resize(signed('0' & D_var(2*n-1 downto 2*n-2)), R_var'length)
                            + (shift_left(resize(signed('0' & Z_var), R_var'length), 2)
                                + to_signed(3, R_var'length));

                    end if;

                    -- Step 2: Update remainder
                    R_var := R_temp;

                    -- Step 3: Update square root
                    Z_var := shift_left(Z_var, 1);

                    if R_var >= to_signed(0, R_var'length) then
                        Z_var(0) := '1';
                    else
                        Z_var(0) := '0';
                    end if;

                    -- Step 4: Shift dividend left by 2 bits
                    D_var := D_var(2*n-3 downto 0) & "00";

                    -- Store results in the current pipeline stage
                    D_pipe(i) <= D_var;
                    R_pipe(i) <= R_var;
                    Z_pipe(i) <= Z_var;

                end loop;

            end if;

        end if;

    end process;

    -- Final pipeline output
    Result <= Z_pipe(n);
    finished <= valid_pipe(n);

end pipelined;
