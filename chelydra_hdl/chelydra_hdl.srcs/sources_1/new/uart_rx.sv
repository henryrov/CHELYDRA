`timescale 1ns / 1ps

module uart_rx(
               input              rx_clk,
               input              rx,
               input              rx_clr,
               output logic [7:0] rx_data,
               output logic       rx_available
               );
   logic              prev_rx;
   logic [1:0]        sample_counter = 2'd0;
   logic [3:0]        bits_received = 4'd0;

   typedef enum       logic [1:0] {
                                   RX_IDLE,
                                   RX_ACTIVE,
                                   RX_DONE
                                   } rx_state_e;

   rx_state_e state = RX_IDLE;

   always_ff @(posedge rx_clk) begin
      sample_counter = sample_counter + 2'd1;

      if (rx != prev_rx) begin
         sample_counter = 2'd0;
      end

      if (sample_counter == 2'd2) begin
         if (state == RX_IDLE && rx == 1'b0) begin              
            state = RX_ACTIVE;
         end else if (state == RX_ACTIVE) begin
            if (bits_received == 4'd8) begin
               state = RX_DONE;
               rx_available = 1'b1;
               bits_received = 4'd0;
            end else begin
               bits_received = bits_received + 4'd1;
               rx_data = rx_data >> 1;
               rx_data[7] = rx;
            end
         end // if (state == RX_ACTIVE)
      end

      if (state == RX_DONE && rx_clr) begin
         state = RX_IDLE;
         rx_available = 1'b0;
         
      end

      prev_rx = rx;
   end
endmodule
