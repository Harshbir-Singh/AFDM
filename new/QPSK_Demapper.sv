`timescale 1ns / 1ps
module QPSK_Demapper(
  input logic clk,
  input logic rst_n,
  input logic valid_in,
  input logic signed [15:0] real_in,
  input logic signed [15:0] imag_in,
  output logic [1:0] bits,
  output logic valid_out
);
 
  always_ff@(posedge clk)
    begin
      if(!rst_n)
        begin
          valid_out <= 0;
          bits <= 2'b00;
        end
      else
        begin
          valid_out <= valid_in;
          if(valid_in)  begin
             if(real_in >= 0 && imag_in >= 0)
               begin
                 bits <= 2'b00;
               end
             else if(real_in < 0 && imag_in >= 0)
               begin
                 bits <= 2'b01;
               end
             else if(real_in >= 0 && imag_in < 0)
               begin
                 bits <= 2'b10;
               end
             else begin
                 bits <= 2'b11;
             end
          end
        end
     end
endmodule
