`timescale 1ns / 1ps
module c1_multiplier_idaft(
  input logic clk,
  input logic rst_n,
  
  input logic valid_in,
  
  input logic signed [15:0] c1_real,
  input logic signed [15:0] c1_imag,
  
  input logic signed [15:0] data_real,
  input logic signed [15:0] data_imag,
  
  output logic [5:0] c1_addr,
  
  output logic signed [15:0] channel_real,
  output logic signed [15:0] channel_imag,
  
  output logic valid_out
);
  logic signed [15:0] data_real_d, data_imag_d;
  logic signed [32:0] scaled_real, scaled_imag;
  logic valid_d;
  logic [5:0] index_q;
  logic signed [32:0] temp_real, temp_imag; 
  assign c1_addr = index_q;
  
  always_ff@(posedge clk)
    begin
      if(!rst_n)
        begin
          data_real_d <= '0;
          data_imag_d <= '0;
          valid_d <= 0;
        end
      else
        begin
          data_real_d <= data_real;
          data_imag_d <= data_imag;
          valid_d <= valid_in;
        end
    end
  
  always_ff@(posedge clk)
    begin
      if(!rst_n)
        begin
          valid_out <= 0;
          temp_real <= '0;
          temp_imag <= '0;
          index_q <= 6'd0;
        end
      else
        begin
          valid_out <= valid_d;
          if(valid_in) index_q <= index_q + 6'd1;
          if(valid_d)
            begin
              temp_real <= data_real_d*c1_real - data_imag_d*c1_imag;
              temp_imag <= data_real_d*c1_imag + data_imag_d*c1_real;
            end
        end
    end
  assign scaled_real = temp_real >>> 15;
  assign scaled_imag = temp_imag >>> 15;

  assign channel_real = (scaled_real > 33'sd32767)  ? 16'sd32767 :
                     (scaled_real < -33'sd32768) ? 16'sh8000 : scaled_real[15:0];

  assign channel_imag = (scaled_imag > 33'sd32767)  ? 16'sd32767 :
                     (scaled_imag < -33'sd32768) ? 16'sh8000 : scaled_imag[15:0];
endmodule
