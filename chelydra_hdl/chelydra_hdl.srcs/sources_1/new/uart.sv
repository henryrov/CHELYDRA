`timescale 1ns / 1ps

module uart(
            input        rx_clk,
            input        tx_clk,
            input        rx,
            input        rx_clr,
            input [7:0]  tx_data,
            input        tx_en,
            output       tx,
            output [7:0] rx_data,
            output       rx_available
            );

   uart_rx rx_mod(
                  .rx_clk(rx_clk),
                  .rx(rx),
                  .rx_clr(rx_clr),
                  .rx_data(rx_data),
                  .rx_available(rx_available)
                  );

   uart_tx tx_mod(
                  .tx_clk(tx_clk),
                  .tx_en(tx_en),
                  .tx_data(tx_data),
                  .tx(tx)
                  );

endmodule
