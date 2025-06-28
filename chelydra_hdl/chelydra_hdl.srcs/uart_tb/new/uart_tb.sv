`timescale 1ns / 1ps

module uart_tb();
   /* Module inputs */
   logic rx_clk;
   logic tx_clk;
   logic rx;
   logic rx_clr;
   logic [7:0] tx_data;
   logic       tx_en;

   /* Module outputs */
   logic       tx;
   logic [7:0] rx_data;
   logic       rx_available;

   /* Testbench logic */
   logic [2:0] clk_counter;

   uart uart_dut(
                 .rx_clk(rx_clk),
                 .tx_clk(tx_clk),
                 .rx(rx),
                 .tx(tx),
                 .tx_data(tx_data),
                 .tx_en(tx_en),
                 .rx_data(rx_data),
                 .rx_available(rx_available),
                 .rx_clr(rx_clr)
                 );

   assign rx_clk = clk_counter[0];
   assign tx_clk = clk_counter[2];

   task send_to_uart(input [7:0] data);
      begin
          /* Start bit */

         rx = 1'b0;
         #8;

         /* Data bits */

         for (int i = 0; i < 8; i++) begin
            rx = data[i];
            #8;
         end

         /* Stop bit */

         rx = 1'b1;
         #8;

         /* Check result */

         assert (rx_data == data);
      end
   endtask // send_to_uart

   task clear_rx;
     begin
        rx_clr = 1'b1;
        #8;
        rx_clr = 1'b0;
        #8;
     end
   endtask

   task receive_from_uart(input [7:0] data);
      begin
         tx_data = data;
         tx_en = 1'b1;
         #8;
         tx_en = 1'b0;

         assert (tx == 1'b0);
         #8;

         for (int i = 0; i < 8; i++) begin
            assert (tx == data[i]);
            #8;               
         end
         #8;

         assert (tx == 1'b1);
      end
   endtask // receive_from_uart

   initial forever begin
      clk_counter += 1;
      #1;
   end

   initial begin
      clk_counter = 3'd0;
      rx = 1'b1;
      rx_clr = 1'b0;
      tx_en = 1'b0;
      #8;
      
      /* RX test: receive DEADBEEF */

      send_to_uart(8'hef);
      clear_rx();      
      #1;
      send_to_uart(8'hbe);
      clear_rx();      
      #2;
      send_to_uart(8'had);
      clear_rx();      
      #3;
      send_to_uart(8'hde);
      clear_rx();      
      #4;

      /* TX tests: send 8BADF00D */

      receive_from_uart(8'h0d);      
      #1;
      receive_from_uart(8'hf0);
      #2;
      receive_from_uart(8'had);
      #3;
      receive_from_uart(8'h8b);

      $stop;
   end
endmodule
