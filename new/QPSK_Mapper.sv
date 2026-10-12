`timescale 1ns / 1ps
module QPSK_Mapper(
  input logic clk,
  input logic rst_n,
  input logic valid_in,
  input logic [1:0] bits,
  output logic signed [15:0] real_out,
  output logic signed [15:0] imag_out,
  output logic valid_out
);
  
  
  localparam logic signed [15:0] QPSK_POS = 16'sd23170;  // Normalised form 2^15 * 1/root2
  localparam logic signed [15:0] QPSK_NEG = - 16'sd23170;
  
  always_ff@(posedge clk)
    begin
      if(!rst_n)
        begin
          valid_out <= 0;
          real_out <= 16'd0;
          imag_out <= 16'd0;
        end
      else
        begin
          valid_out <= valid_in;
          if(valid_in)
          begin
             case(bits)
                2'b00: begin
                  real_out <= QPSK_POS;
                  imag_out <= QPSK_POS;
                end
                2'b01: begin
                  real_out <= QPSK_NEG;
                  imag_out <= QPSK_POS;
                end
                2'b10: begin
                  real_out <= QPSK_POS;
                  imag_out <= QPSK_NEG;
                end
                2'b11: begin
                  real_out <= QPSK_NEG;
                  imag_out <= QPSK_NEG;
                end        
              endcase
           end
        end
    end
endmodule
