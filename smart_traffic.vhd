library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity semaforo is
	port(
	CLK, clr, z, p : in std_logic;
	--verde1, amarelo1, vermelho1, verde2, amarelo2, vermelho2, pdverde1, pdvermelho1, pdverde2, pdvermelho2 : out std_logic);
	saidas : out std_logic_vector (9 downto 0));

end semaforo;

architecture behavioral of semaforo is
	type state_type is (state_0, state_1, state_2, state_3, state_4);
	signal ps, ns : state_type;
	--signal saidas : std_logic_vector (9 downto 0);

	signal clock2sec : std_logic;
	signal troca: integer range 0 to 20 := 0;
	signal counter : integer range 0 to 100_000_000 := 0;
	signal reset : std_logic;
begin
	--saidas <= verde1 & amarelo1 & vermelho1 & verde2 & amarelo2 & vermelho2 & pdverde1 & pdvermelho1 & pdverde2 & pdvermelho2;
	clock_process : process (CLK, reset)
	begin
        if (reset = '1') then
            counter <= 0;
				clock2sec <= '1';
        elsif rising_edge(CLK) then
            if counter = 50_000_000 then
                counter <= 0;
                clock2sec <= not clock2sec;
            else
                counter <= counter + 1;  -- incrementa o counter
            end if;
        end if;
    end process clock_process;

	 clock_reset_process : process (clock2sec, reset)
	 begin
		if (reset = '1') then
			troca <= 0;
		elsif rising_edge(clock2sec) then
			troca <= troca + 1;
		end if;
	end process clock_reset_process;

	tune_process : process (CLK, ps, ns, clr)
	begin
		if (clr = '1') then
				ps <= state_0;
		elsif	(rising_edge(clk)) then
			if (ps = ns) then reset <= '0';
			else reset <= '1'; end if;

			ps <= ns;
		end if;
	end process tune_process;

	main_process : process (z, p, clk, ps)
	begin
		saidas <= "0000000000";
			case ps is
				when state_0 =>
					saidas <= "1000010110";
					if (z = '1' or p = '1') then
						ns <= state_1;
					else ns <= state_0;
					end if;

				when state_1 =>
					saidas <= "1000010110";
						if (troca = 5) then
							ns <= state_2;
						else ns <= state_1;
					end if;

				when state_2 =>
					saidas <= "0100010110";
						if (troca = 1) then
							ns <= state_3;
						else ns <= state_2;
					end if;

				when state_3 =>
				saidas <= "0011001001";
						if (troca = 4) then
							ns <= state_4;
						else ns <= state_3;
					end if;

				when state_4 =>
					saidas <= "0010101001";
						if (troca = 1) then
							ns <= state_0;
						else ns <= state_4;
					end if;

				when others =>
					saidas <= "0000000000";
					ns <= state_0;
			end case;
	end process main_process;
end behavioral;
