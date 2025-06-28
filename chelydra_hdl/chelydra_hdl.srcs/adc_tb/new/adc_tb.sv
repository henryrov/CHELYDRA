`timescale 1ns / 1ps

module adc_tb();
   /* Module inputs */
   logic clk;
   logic rx_available;
   logic [7:0] rx_data;
   logic       comp;

   /* Module outputs */
   logic       rx_clr;
   logic [7:0] tx_data;
   logic       tx_en;
   logic [4:0] charge_ctrl;
   logic       vin_ctrl;
   logic       gnd_ctrl;

   /* Testbench logic */
   adc_controller adc_dut(
                          .clk(clk),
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

   task start_oneshot(input real vin_over_vref);
      real vcomp;
      real v_result;
      begin
         /* Idle */
         assert (vin_ctrl == 1'b0);
         assert (gnd_ctrl == 1'b0);
         assert (charge_ctrl == 5'd0);
         #2;

         rx_available = 1'b1;
         rx_data = 8'd1;
         @(adc_dut.state);
         #1;

         /* Sampling vin */
         rx_available = 1'b0;
         assert (rx_clr == 1'b1);
         assert (vin_ctrl == 1'b0);
         assert (gnd_ctrl == 1'b1);
         assert (charge_ctrl == 5'd0);
         @(adc_dut.state);
         #1;

         /* Hold 0 state */
         assert (gnd_ctrl == 1'b0);
         assert (vin_ctrl == 1'b0);
         assert (charge_ctrl == 5'b0);
         @(adc_dut.state);
         #1;
         
         /* Hold 1 state */
         assert (gnd_ctrl == 1'b0);
         assert (vin_ctrl == 1'b1);
         assert (charge_ctrl == 5'b11111);
         @(adc_dut.state);
         #1;

         /* Comparisons */
         for (int i = 0; i < 4; i++) begin
            vcomp = 1.0 / 16.0 * (15 - (charge_ctrl >> 1));
            comp = (vcomp >= vin_over_vref);
            assert (charge_ctrl[4 - i] == 1'b0);
            @(adc_dut.state);
            #1;
         end

         /* Result is loaded to tx_data */
         v_result = 1.0 / 16.0 * tx_data;
         assert (v_result <= vin_over_vref && v_result + 1.0 / 16 >= vin_over_vref);

         /* Enable tx */
         assert (tx_en == 1'b1);
         @(adc_dut.state);
         #1;
      end
   endtask // start_oneshot

   task start_freerun(input real vin[3]);
      real vcomp;
      real v_result;
      begin
         rx_available = 1'b1;
         rx_data = 8'd2;
         @(adc_dut.state);
         #1;

         for (int sample = 0; sample < 3; sample++) begin
            while (adc_dut.state != 3'd3) begin
               @(adc_dut.state);
               #1;
            end

            for (int i = 0; i < 4; i++) begin
               vcomp = 1.0 / 16.0 * (15 - (charge_ctrl >> 1));
               comp = (vcomp >= vin[sample]);
               @(adc_dut.state);
               #1;
            end
         end // for (int sample = 0; sample < 3; sample++)

         rx_data = 8'd0;
         rx_available = 1'b1;
         #1;
      end
   endtask // start_freerun

   initial forever begin
      clk = 1'b0;
      #1;
      clk = 1'b1;
      #1;
   end

   initial begin
      rx_available = 1'b0;
      rx_data = 8'd0;
      comp = 1'b0;
      #2;

      /* Test extremes */
      start_oneshot(1.0);
      start_oneshot(0.0);

      /* Test intermediate values */
      start_oneshot(0.5);
      start_oneshot(0.8);
      start_oneshot(0.1);

      /* Test freerun */
      start_freerun({0.2, 0.3, 0.4});
      #200;
      $stop;
   end
endmodule
