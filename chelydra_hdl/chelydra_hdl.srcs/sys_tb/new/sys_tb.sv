`timescale 1ns / 1ps

module sys_tb();
   logic fpga_clk;
   logic rx;
   logic comp;
   logic [4:0] charge_ctrl;
   logic       gnd_ctrl;
   logic       vin_ctrl;
   logic       tx;
   
   top dut(
           .fpga_clk(fpga_clk),
           .rx(rx),
           .comp(comp),
           .charge_ctrl(charge_ctrl),
           .gnd_ctrl(gnd_ctrl),
           .vin_ctrl(vin_ctrl),
           .tx(tx)
           );
      
   /* Testing tasks */
   task send_start_oneshot();      
      logic [7:0] data;      
      begin
         data = 8'd01;
         rx = 1'b1;
         @(negedge dut.baud_clk);         
         @(posedge dut.baud_clk);
           
         /* Start bit */
         
         rx = 1'b0;
         @(posedge dut.baud_clk);         

         /* Data bits */

         for (int i = 0; i < 8; i++) begin
            rx = data[i];            
            @(posedge dut.baud_clk);            
         end

         /* Stop bit */

         rx = 1'b1;
         @(posedge dut.baud_clk);         

         /* Check if received correctly */

         assert (dut.uart_mod.rx_data == data);
      end
   endtask // send_start_oneshot

   task run_oneshot(input real vin_over_vref);
      real vcomp;
      real v_result;      
      begin
         @(dut.adc_mod.state);
         #1;        
         
         /* Sampling vin */
         assert (vin_ctrl == 1'b0);
         assert (gnd_ctrl == 1'b1);
         assert (charge_ctrl == 5'd0);
         @(dut.adc_mod.state);
         #1;        
         
         /* Hold 0 state */
         assert (gnd_ctrl == 1'b0);
         assert (vin_ctrl == 1'b0);
         assert (charge_ctrl == 5'b0);
         @(dut.adc_mod.state);
         #1;
         
         /* Hold 1 state */
         assert (gnd_ctrl == 1'b0);
         assert (vin_ctrl == 1'b1);
         assert (charge_ctrl == 5'b11111);
         @(dut.adc_mod.state);

         /* Comparisons */
         for (int i = 0; i < 4; i++) begin
            #1;            
            vcomp = 1.0 / 16.0 * (15 - (charge_ctrl >> 1));
            comp = (vcomp >= vin_over_vref);
            assert (charge_ctrl[4 - i] == 1'b0);
            @(dut.adc_mod.state);            
         end       
      end
   endtask // run_oneshot

   task check_oneshot_result(input [7:0] data);
      begin
         @(posedge dut.baud_clk);
         @(negedge dut.baud_clk);  
         assert (tx == 1'b0);
         @(posedge dut.baud_clk);
         @(negedge dut.baud_clk);         

         for (int i = 0; i < 8; i++) begin
            assert (tx == data[i]);
            @(posedge dut.baud_clk);      
            @(negedge dut.baud_clk);               
         end
         @(posedge dut.baud_clk);
         @(negedge dut.baud_clk);         

         assert (tx == 1'b1);
      end
   endtask // check_oneshot_result

   task oneshot_test(input real vin_over_vref, input [7:0] expected_result);
      begin
         send_start_oneshot();
         run_oneshot(vin_over_vref);
         check_oneshot_result(expected_result);
      end
   endtask // oneshot_test

   initial forever begin
      force dut.clk = 1'b1;
      #1;
      force dut.clk = 1'b0;
      #1;      
   end

   initial begin  
      oneshot_test(0.5, 8'd7);      
      $stop;
   end   
endmodule
