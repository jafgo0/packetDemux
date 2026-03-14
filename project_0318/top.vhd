library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;  

entity top is
    port (
        
        clk             : in  std_logic;
        reset           : in  std_logic;
        
        in_data         : in  std_logic_vector(7 downto 0);  
        in_data_valid   : in  std_logic;                     
        in_data_last    : in  std_logic;                     

        
        out_data0       : out std_logic_vector(7 downto 0);
        out_data0_valid : out std_logic;
        out_data0_last  : out std_logic;

       
        out_data1       : out std_logic_vector(7 downto 0);
        out_data1_valid : out std_logic;
        out_data1_last  : out std_logic;

        -- Fel-signal (1 klockcykel om längden är fel)
        packet_length_error : out std_logic
    );
end entity;
-----------------------------------------------------------------------
architecture rtl of top is
-- Tillstånd för vår FSM (tillståndsmaskin)
     type t_state is (IDLE , RUT0, RUT1, DISCARD); --idle : väntar , route0/1 = skickar data.  discard = kastar bort
                                                                                        
     signal state : t_state;
     --counter = räknar orden i apketet
     signal counter : unsigned(7 downto 0);
begin
--------------------------------------------------------------------------
process(clk, reset)
begin
    if reset = '1' then
        state              <= IDLE;
        counter            <= (others => '0');
        
        out_data0           <= (others => '0');
        out_data0_valid     <= '0';
        out_data0_last      <= '0';
                           
        out_data1           <=  (others => '0');
        out_data1_valid     <= '0';
        out_data1_last      <= '0';
        packet_length_error <= '0';
        
     elsif rising_edge(clk) then   --annars nollställa plusssignaler varje klockcykel
        
        out_data0_valid      <= '0';
        out_data0_last       <= '0';
        out_data1_valid      <= '0';
        out_data1_last       <= '0';
        packet_length_error  <= '0';
        ----här kollar vi vilke tillstånd vi är 
        ---------------------------------------------------------------------------------------
        case state is
        ---------------------------------------------------------------------------------
            when IDLE =>
                counter <= (others => '0');
                
                if in_data_valid = '1' then    --data har kommit
                    counter     <= to_unsigned(1,8); --räkna ordet
                    
                    if in_data = x"F0" then
                        state   <= RUT0;          --gå till utgång 0
                    elsif in_data = x"F1" then
                        state   <= RUT1;          --gå till utgång 1
                        else
                        state   <= DISCARD;       --ogiltig, kasta boort
                    end if;
                            if in_data_last = '1' then
                                state               <= IDLE;
                                packet_length_error <= '1';
                            end if;
                    
                end if;
     -------------------------------------------------------------------------------------------
            when RUT0 =>
                if in_data_valid = '1' then
                    counter         <= counter + 1;
                    out_data0       <= in_data;
                    out_data0_valid <= '1';
                    
                 if in_data_last = '1' then
                    out_data0_last  <= '1';
                    state           <= IDLE;
                    
                        if counter +1 /= unsigned( in_data) then
                            packet_length_error <= '1';
                        end if;    
                 end if;    
                end if;
     ---------------------------------------------------------------------------------------------           
            when RUT1 =>
                if in_data_valid = '1' then                           
                    counter         <= counter + 1;                   
                    out_data1       <= in_data;                       
                    out_data1_valid <= '1';                           
                                                      
                 if in_data_last = '1' then                           
                    out_data1_last  <= '1';                           
                    state           <= IDLE;                          
                                                                      
                        if counter +1 /= unsigned( in_data) then      
                            packet_length_error <= '1';               
                        end if;                                       
                  end if;                                              
                 end if;
        ------------------------------------------------------------------------------------------- 
            when DISCARD =>
                    if in_data_valid = '1' and in_data_last = '1' then
                        state <= IDLE;     --väntar tills paketet slutar
                      end if;  
        
        -------------------------------------------------------------------------------------
        end case;
     end if; 
     
     end process;
end architecture;     