`timescale 1ns / 1ps

module top(
           input        fpga_clk,
           input        rx,
           input        comp,
           output [4:0] charge_ctrl,
           output       gnd_ctrl,
           output       vin_ctrl,
           output       tx
           );
   logic [9:0]          clk_counter = 10'd0;
   logic                rx_clk;
   logic                baud_clk;
   logic [7:0]          rx_data;
   logic                rx_clr;
   logic [7:0]          tx_data;
   logic                tx_en;
   logic                clk;
   
   assign rx_clk = clk_counter[7];
   assign baud_clk = clk_counter[9];

   always @(posedge clk) begin
      clk_counter = clk_counter + 1;
   end

   chelydra_clk clk_gen(
                        .clk_in1(fpga_clk),
                        .clk_out1(clk)
                        );

   uart uart_mod(
                 .rx_clk(rx_clk),
                 .tx_clk(baud_clk),
                 .rx(rx),
                 .tx(tx),
                 .tx_data(tx_data),
                 .tx_en(tx_en),
                 .rx_data(rx_data),
                 .rx_available(rx_available),
                 .rx_clr(rx_clr)
                 );

   adc_controller adc_mod(
                          .clk(baud_clk),
                          .rx_available(rx_available),
                          .rx_data(rx_data),
                          .comp(comp),
                          .rx_clr(rx_clr),
                          .tx_data(tx_data),
                          .tx_en(tx_en),
                          .charge_ctrl(charge_ctrl),
                          .vin_ctrl(vin_ctrl),
                          .gnd_ctrl(gnd_ctrl)
                          );
endmodule // top
