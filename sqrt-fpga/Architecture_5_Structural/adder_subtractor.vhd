library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity adder_subtractor is
    generic (
        WIDTH : integer := 66
    );
    port (
        A      : in  signed(WIDTH-1 downto 0);
        B      : in  signed(WIDTH-1 downto 0);
        SUB    : in  std_logic;
        RESULT : out signed(WIDTH-1 downto 0)
    );
end adder_subtractor;

architecture rtl of adder_subtractor is
begin

    process(A, B, SUB)
    begin
        if SUB = '1' then
            RESULT <= A - B;
        else
            RESULT <= A + B;
        end if;
    end process;

end rtl;
