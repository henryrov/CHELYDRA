`timescale 1ns / 1ps

module uart_tx(
               input tx_clk,
               input tx_en,
               input [7:0] tx_data,
               output logic tx
               );
   logic [3:0]              bits_sent = 4'd0;

   typedef enum             logic {
                                   TX_IDLE,
                                   TX_ACTIVE
                                   } tx_state_e;

   tx_state_e state = TX_IDLE;

   always_ff @(posedge tx_clk) begin
      if (state == TX_IDLE) begin
         if (tx_en) begin               
            tx = 1'b0;
            state = TX_ACTIVE;
         end else begin
            tx = 1'b1;
         end
      end else if (state == TX_ACTIVE) begin
         if (bits_sent == 4'd8) begin
            state = TX_IDLE;
            bits_sent = 4'd0;
            tx = 1'b1;
         end else begin
            tx = tx_data[bits_sent];
            bits_sent = bits_sent + 4'd1;
         end
      end
   end // always_ff @ (posedge tx_clk)
endmodule // uart_tx
