`timescale 1ns / 1ps

module adc_controller(
                      input              clk,
                      input              rx_available,
                      input [7:0]        rx_data,
                      input              comp,
                      output logic       rx_clr,
                      output logic [7:0] tx_data,
                      output logic       tx_en,
                      output logic [4:0] charge_ctrl,
                      output logic       vin_ctrl,
                      output logic       gnd_ctrl
                      );
   typedef enum                          logic [3:0] {
                                                      ADC_IDLE = 4'd0,
                                                      ADC_CLEAR_RX_ON_0 = 4'd1,
                                                      ADC_SAMPLE = 4'd2,
                                                      ADC_HOLD_0 = 4'd3,
                                                      ADC_HOLD_1 = 4'd4,
                                                      ADC_COMP_0 = 4'd5,
                                                      ADC_COMP_1 = 4'd6,
                                                      ADC_COMP_2 = 4'd7,
                                                      ADC_COMP_3 = 4'd8,
                                                      ADC_TX = 4'd9
                                                      } adc_state_e;

   integer state_lengths[10] = {
                               144,
                               144,
                               144,
                               144,
                               144,
                               144,
                               144,
                               144,
                               144,
                               1
                               };

   logic [14:0] clk_counter = 15'd0;
   logic       free_running = 1'b0;   

   adc_state_e state = ADC_IDLE;

   always_ff @(posedge clk) begin
      clk_counter = clk_counter + 7'd1;
      if (clk_counter == state_lengths[state]) begin
         clk_counter = 7'd0;
         case (state)
           ADC_IDLE: begin
              tx_data = 8'd0;
              if (rx_available) begin
                 case (rx_data)
                   8'd1: state = ADC_SAMPLE;
                   8'd2: begin
                      free_running = 1'b1;
                      state = ADC_SAMPLE;
                   end
                   default: begin
                      state = ADC_CLEAR_RX_ON_0;
                      free_running = 1'b0;
                   end
                 endcase
              end else if (free_running) begin
                 state = ADC_SAMPLE;
              end
           end
           ADC_SAMPLE: state = ADC_HOLD_0;
           ADC_HOLD_0: state = ADC_HOLD_1;
           ADC_HOLD_1: state = ADC_COMP_0;
           ADC_COMP_0: begin
              tx_data[3] = ~comp;
              state = ADC_COMP_1;
           end

           ADC_COMP_1: begin
              tx_data[2] = ~comp;
              state = ADC_COMP_2;
           end
           ADC_COMP_2: begin
              tx_data[1] = ~comp;
              state = ADC_COMP_3;
           end
           ADC_COMP_3: begin
              tx_data[0] = ~comp;
              state = ADC_TX;
           end
           ADC_TX: state = ADC_IDLE;
           default: state = ADC_IDLE;
         endcase // case (state)
      end
end // always_ff @ (posedge clk)

   always_comb begin
      case (state)
        ADC_IDLE: begin
           rx_clr = 1'b0;
           tx_en = 1'b0;
           charge_ctrl = 5'd0;
           vin_ctrl = 1'b0;
           gnd_ctrl = 1'b0;
        end
        ADC_CLEAR_RX_ON_0: begin
            rx_clr = 1'b1;
            tx_en = 1'b0;
            charge_ctrl = 5'b0;
            vin_ctrl = 1'b0;
            gnd_ctrl = 1'b0;
        end
        ADC_SAMPLE: begin
           rx_clr = 1'b1;
           tx_en = 1'b0;
           charge_ctrl = 5'd0;
           vin_ctrl = 1'b0;
           gnd_ctrl = 1'b1;
        end
        ADC_HOLD_0: begin
           rx_clr = 1'b0;
           tx_en = 1'b0;
           charge_ctrl = 5'd0;
           vin_ctrl = 1'b0;
           gnd_ctrl = 1'b0;
        end
        ADC_HOLD_1: begin
           rx_clr = 1'b0;
           tx_en = 1'b0;
           charge_ctrl = 5'b11111;
           vin_ctrl = 1'b1;
           gnd_ctrl = 1'b0;
        end
        ADC_COMP_0: begin
           rx_clr = 1'b0;
           tx_en = 1'b0;
           charge_ctrl = 5'b01111;
           vin_ctrl = 1'b1;
           gnd_ctrl = 1'b0;
        end
        ADC_COMP_1: begin
           rx_clr = 1'b0;
           tx_en = 1'b0;
           charge_ctrl = 5'b00111 | ((~tx_data[3]) << 4);
           vin_ctrl = 1'b1;
           gnd_ctrl = 1'b0;
        end
        ADC_COMP_2: begin
           rx_clr = 1'b0;
           tx_en = 1'b0;
           charge_ctrl = 5'b00011 | ((~tx_data[3:2]) << 3);
           vin_ctrl = 1'b1;
           gnd_ctrl = 1'b0;
        end
        ADC_COMP_3: begin
           rx_clr = 1'b0;
           tx_en = 1'b0;
           charge_ctrl = 5'b00001 | ((~tx_data[3:1]) << 2);
           vin_ctrl = 1'b1;
           gnd_ctrl = 1'b0;
        end
        ADC_TX: begin
           rx_clr = 1'b0;
           tx_en = 1'b1;
           charge_ctrl = 5'b00001 | ((~tx_data[3:1]) << 2);
           vin_ctrl = 1'b1;
           gnd_ctrl = 1'b0;
        end
        default: begin
           rx_clr = 1'b0;
           tx_en = 1'b0;
           charge_ctrl = 5'd0;
           vin_ctrl = 1'b0;
           gnd_ctrl = 1'b0;
        end
      endcase // case (state)
   end // always_comb
endmodule
