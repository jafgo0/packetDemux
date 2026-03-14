library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_top is
end entity;

architecture sim of tb_top is

    signal clk                 : std_logic := '0';
    signal reset               : std_logic := '0';
    signal in_data             : std_logic_vector(7 downto 0) := (others => '0');
    signal in_data_valid       : std_logic := '0';
    signal in_data_last        : std_logic := '0';
    signal out_data0           : std_logic_vector(7 downto 0);
    signal out_data0_valid     : std_logic;
    signal out_data0_last      : std_logic;
    signal out_data1           : std_logic_vector(7 downto 0);
    signal out_data1_valid     : std_logic;
    signal out_data1_last      : std_logic;
    signal packet_length_error : std_logic;

begin

    -- DUT inkoppling
    utt : entity work.top
    port map(
        clk                 => clk,
        reset               => reset,
        in_data             => in_data,
        in_data_valid       => in_data_valid,
        in_data_last        => in_data_last,
        out_data0           => out_data0,
        out_data0_valid     => out_data0_valid,
        out_data0_last      => out_data0_last,
        out_data1           => out_data1,
        out_data1_valid     => out_data1_valid,
        out_data1_last      => out_data1_last,
        packet_length_error => packet_length_error
    );

    -- Klocka
    process
    begin
        clk <= '0';
        wait for 5 ns;
        clk <= '1';
        wait for 5 ns;
    end process;

    -- Testprocess
    process
    begin

        -- Reset
        reset <= '1';
        wait for 10 ns;
        reset <= '0';
        wait for 10 ns;

        -- ------------------------------------------------
        -- EXEMPEL 1: Giltigt paket till utgång 0
        -- Paket: F0, D0, D1, D2, D3, D4, D5, 08
        -- 8 ord totalt, sista säger 08 = rätt längd
        -- Förväntat: data ut på out_data0, ingen error
        -- ------------------------------------------------
        in_data       <= x"F0";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D0";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D1";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D2";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D3";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D4";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D5";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"08";  -- längd = 8, stämmer!
        in_data_valid <= '1';
        in_data_last  <= '1';
        wait for 10 ns;

        in_data_valid <= '0';
        in_data_last  <= '0';
        wait for 10 ns;

        -- ------------------------------------------------
        -- EXEMPEL 2: Ogiltigt första ord, sedan giltigt till utgång 1
        -- Paket 1: A5, D0, D1 → discard (ogiltigt)
        -- Paket 2: F1, D0, D1, D2, 05 → utgång 1
        -- Förväntat: paket 1 kastas, paket 2 ut på out_data1
        -- ------------------------------------------------

        -- Paket 1: ogiltigt
        in_data       <= x"A5";  -- ogiltigt adress
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D0";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D1";
        in_data_valid <= '1';
        in_data_last  <= '1';  -- sista ordet
        wait for 10 ns;

        in_data_valid <= '0';
        in_data_last  <= '0';
        wait for 20 ns;

        -- Paket 2: giltigt till utgång 1
        in_data       <= x"F1";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D0";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D1";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D2";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"05";  -- längd = 5, stämmer!
        in_data_valid <= '1';
        in_data_last  <= '1';
        wait for 10 ns;

        in_data_valid <= '0';
        in_data_last  <= '0';
        wait for 20 ns;

        -- ------------------------------------------------
        -- EXEMPEL 3: Två paket back-to-back
        -- Paket 1: F0, D0, 03 → utgång 0
        -- Paket 2: F1, D0, D1, D2, 05 → utgång 1
        -- Förväntat: båda hanteras rätt direkt efter varandra
        -- ------------------------------------------------

        -- Paket 1
        in_data       <= x"F0";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D0";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"03";  -- längd = 3, stämmer!
        in_data_valid <= '1';
        in_data_last  <= '1';
        wait for 10 ns;

        -- Paket 2 direkt efter (back-to-back, ingen paus!)
        in_data       <= x"F1";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D0";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D1";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D2";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;
        
        in_data_valid <= '0';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"05";  -- längd = 5, stämmer!
        in_data_valid <= '1';
        in_data_last  <= '1';
        wait for 10 ns;

        in_data_valid <= '0';
        in_data_last  <= '0';
        wait for 20 ns;

        -- ------------------------------------------------
        -- EXEMPEL 4: Fel längd i sista ordet
        -- Paket 1: F0 → ett ord (first=last) → error
        -- Paket 2: F0, D0, D1, 03 → fel längd (räknar 4, säger 3) → error
        -- Förväntat: packet_length_error = 1 för båda
        -- ------------------------------------------------

        -- Paket 1: bara ett ord
        in_data       <= x"F0";
        in_data_valid <= '1';
        in_data_last  <= '1';  -- första och sista samtidigt!
        wait for 10 ns;

        in_data_valid <= '0';
        in_data_last  <= '0';
        wait for 20 ns;

        -- Paket 2: fel längd
        in_data       <= x"F0";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D0";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D1";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"03";  -- fel! räknar 4 ord men säger 3
        in_data_valid <= '1';
        in_data_last  <= '1';
        wait for 10 ns;

        in_data_valid <= '0';
        in_data_last  <= '0';
        wait for 20 ns;

        -- ------------------------------------------------
        -- EXEMPEL 5: Mycket långt paket (valid faller ibland)
        -- Paket: F0, D0, valid=0 en stund, sedan 0x03
        -- Förväntat: valid=0 hanteras, data ut på out_data0
        -- ------------------------------------------------
        in_data       <= x"F0";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        in_data       <= x"D0";
        in_data_valid <= '1';
        in_data_last  <= '0';
        wait for 10 ns;

        -- Valid faller lågt en stund (ingen data)
        in_data_valid <= '0';
        wait for 30 ns;

        -- Valid kommer tillbaka
        in_data       <= x"03";  -- längd = 3, stämmer!
        in_data_valid <= '1';
        in_data_last  <= '1';
        wait for 10 ns;

        in_data_valid <= '0';
        in_data_last  <= '0';
        wait for 20 ns;

        wait;

    end process;

end architecture;