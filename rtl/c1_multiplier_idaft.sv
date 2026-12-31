`timescale 1ns / 1ps
module c2_multiplier_idaft(
  input logic clk,
  input logic rst_n,

  input logic start,
  input logic valid_in,
  
  input logic signed [15:0] c2_real,
  input logic signed [15:0] c2_imag,
  
  input logic signed [15:0] data_real,
  input logic signed [15:0] data_imag,
  
  output logic [5:0] c2_addr,
  
  output logic signed [15:0] ifft_real,
  output logic signed [15:0] ifft_imag,
  
  output logic start_out,
  output logic valid_out
);

  logic signed [32:0] scaled_real, scaled_imag;
  logic [1:0] state;
  logic [5:0] index_q;
  logic signed [32:0] temp_real, temp_imag; 
  localparam IDLE = 0, Multiply = 1;
  assign c2_addr = (state == Multiply && valid_in) ? index_q + 6'd1 : index_q;
  
  always_ff@(posedge clk)
    begin
      if(!rst_n)
        begin
          start_out <= 0;
          valid_out <= 0;
          temp_real <= '0;
          temp_imag <= '0;
          index_q <= 6'd0;
          state <= IDLE;
        end
      else
        begin
          start_out <= 0;
          valid_out <= 0;
          case(state)
            IDLE: begin
              if(start)
                begin
                  start_out <= 1;
                  state <= Multiply;
              end
            end 
            Multiply: begin
              if(valid_in)
                begin
                  temp_real <= data_real*c2_real - data_imag*c2_imag;
                  temp_imag <= data_real*c2_imag + data_imag*c2_real;
                  valid_out <= 1;
                  index_q <= index_q + 6'd1;
                  if (index_q == 6'd63) state <= IDLE;
                end
            end
          endcase
        end
    end
  assign scaled_real = temp_real >>> 15;
  assign scaled_imag = temp_imag >>> 15;

  assign ifft_real = (scaled_real > 33'sd32767)  ? 16'sd32767 :
                     (scaled_real < -33'sd32768) ? 16'sh8000 : scaled_real[15:0];

  assign ifft_imag = (scaled_imag > 33'sd32767)  ? 16'sd32767 :
                     (scaled_imag < -33'sd32768) ? 16'sh8000 : scaled_imag[15:0];
endmodule
