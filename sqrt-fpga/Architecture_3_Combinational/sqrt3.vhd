library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity sqrt_arch3 is
    generic (
        n : integer := 32
    );
    port (
        A      : in  unsigned(2*n-1 downto 0);
        Result : out unsigned(n-1 downto 0)
    );
end sqrt_arch3;

architecture combinational of sqrt_arch3 is

begin

    process(A)

        variable D_var : unsigned(2*n-1 downto 0);
        variable R_var : signed(2*n+1 downto 0);
        variable Z_var : unsigned(n-1 downto 0);
        variable R_temp : signed(2*n+1 downto 0);

    begin

        -- Initialize the variables
        D_var := A;
        R_var := (others => '0');
        Z_var := (others => '0');

        -- Perform all n iterations combinationally
        for i in n-1 downto 0 loop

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

        end loop;

        -- Final result
        Result <= Z_var;

    end process;

end combinational;
