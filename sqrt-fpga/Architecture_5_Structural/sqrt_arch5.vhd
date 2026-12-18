
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity sqrt_arch5 is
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
end sqrt_arch5;


architecture structural of sqrt_arch5 is

    constant W : integer := 2*n+2;

    -- FSM states
    type state_type is (
        IDLE,
        CALC_BASE,
        CALC_TERM,
        CALC_REMAINDER,
        UPDATE_ROOT,
        DONE
    );

    signal state : state_type := IDLE;

    -- Datapath registers
    signal D_reg    : unsigned(2*n-1 downto 0);
    signal R_reg    : signed(W-1 downto 0);
    signal Z_reg    : unsigned(n-1 downto 0);

    signal base_reg : signed(W-1 downto 0);
    signal term_reg : signed(W-1 downto 0);

    signal count : integer range 0 to n-1;

    -- Shared adder/subtractor connections
    signal alu_A      : signed(W-1 downto 0);
    signal alu_B      : signed(W-1 downto 0);
    signal alu_SUB    : std_logic;
    signal alu_RESULT : signed(W-1 downto 0);

begin

    ------------------------------------------------
    -- Shared arithmetic unit
    ------------------------------------------------

    ALU: entity work.adder_subtractor
        generic map (
            WIDTH => W
        )
        port map (
            A      => alu_A,
            B      => alu_B,
            SUB    => alu_SUB,
            RESULT => alu_RESULT
        );


    ------------------------------------------------
    -- Operand selection (multiplexing logic)
    ------------------------------------------------

    process(state, R_reg, D_reg, Z_reg, base_reg, term_reg)
    begin

        alu_A   <= (others => '0');
        alu_B   <= (others => '0');
        alu_SUB <= '0';

        case state is

            -- Calculate 4R + d
            when CALC_BASE =>

                alu_A <= shift_left(R_reg, 2);

                alu_B <= resize(
                    signed('0' & D_reg(2*n-1 downto 2*n-2)),
                    W
                );

            -- Calculate 4Z + 1 or 4Z + 3
            when CALC_TERM =>

                alu_A <= shift_left(
                    resize(signed('0' & Z_reg), W), 2
                );

                if R_reg >= to_signed(0, W) then
                    alu_B <= to_signed(1, W);
                else
                    alu_B <= to_signed(3, W);
                end if;

            -- Calculate new remainder
            when CALC_REMAINDER =>

                alu_A <= base_reg;
                alu_B <= term_reg;

                if R_reg >= to_signed(0, W) then
                    alu_SUB <= '1';
                else
                    alu_SUB <= '0';
                end if;

            when others =>
                null;

        end case;

    end process;


    ------------------------------------------------
    -- FSM and datapath register control
    ------------------------------------------------

    process(clk)

        variable Z_next : unsigned(n-1 downto 0);

    begin

        if rising_edge(clk) then

            if reset = '1' then

                state     <= IDLE;

                D_reg     <= (others => '0');
                R_reg     <= (others => '0');
                Z_reg     <= (others => '0');

                base_reg  <= (others => '0');
                term_reg  <= (others => '0');

                count     <= 0;

                Result    <= (others => '0');
                finished  <= '0';

            else

                case state is

                    --------------------------------
                    -- Wait for a new input
                    --------------------------------

                    when IDLE =>

                        finished <= '0';

                        if start = '1' then

                            D_reg <= A;
                            R_reg <= (others => '0');
                            Z_reg <= (others => '0');

                            base_reg <= (others => '0');
                            term_reg <= (others => '0');

                            count <= 0;

                            if A = 0 then
                                Result <= (others => '0');
                                finished <= '1';
                                state <= DONE;
                            else
                                state <= CALC_BASE;
                            end if;

                        end if;


                    --------------------------------
                    -- First arithmetic operation
                    -- base = 4R + d
                    --------------------------------

                    when CALC_BASE =>

                        base_reg <= alu_RESULT;

                        state <= CALC_TERM;


                    --------------------------------
                    -- Second arithmetic operation
                    -- term = 4Z + 1 or 4Z + 3
                    --------------------------------

                    when CALC_TERM =>

                        term_reg <= alu_RESULT;

                        state <= CALC_REMAINDER;


                    --------------------------------
                    -- Third arithmetic operation
                    -- Calculate new remainder
                    --------------------------------

                    when CALC_REMAINDER =>

                        R_reg <= alu_RESULT;

                        state <= UPDATE_ROOT;


                    --------------------------------
                    -- Update root and dividend
                    --------------------------------

                    when UPDATE_ROOT =>

                        Z_next := shift_left(Z_reg, 1);

                        if R_reg >= to_signed(0, W) then
                            Z_next(0) := '1';
                        else
                            Z_next(0) := '0';
                        end if;

                        Z_reg <= Z_next;

                        D_reg <= D_reg(2*n-3 downto 0) & "00";

                        if count = n-1 then

                            Result <= Z_next;
                            finished <= '1';

                            state <= DONE;

                        else

                            count <= count + 1;

                            state <= CALC_BASE;

                        end if;


                    --------------------------------
                    -- Wait for start to be released
                    --------------------------------

                    when DONE =>

                        if start = '0' then
                            finished <= '0';
                            state <= IDLE;
                        end if;


                end case;

            end if;

        end if;

    end process;

end structural;
