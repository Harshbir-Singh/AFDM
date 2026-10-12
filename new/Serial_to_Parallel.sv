`timescale 1ns / 1ps
module Serial_to_Parallel(
  input logic clk,
  input logic rst_n,
  input logic valid_in,
  input logic in,
  output logic [1:0] out,
  output logic valid_out
  );
  logic temp;
  always_ff@(posedge clk)
    begin
      if(!rst_n)
        begin
          out <= 2'b00;
          valid_out <= 0;
          temp <= 0;
        end
      else
        begin
          valid_out <= 0;
          if(valid_in) begin
            out[0] <= in;
            out[1] <= out[0];
            
            if(temp == 1'b1) begin
               valid_out <= 1;
               temp <= 0;
            end
            else begin
              temp <= 1;
            end
          end
        end
    end
endmodule
