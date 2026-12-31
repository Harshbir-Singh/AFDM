`timescale 1ns / 1ps

// Address generation is specifically for Reading only
module Address_Gen(
  input logic [2:0] stage, //6 stages
  input logic [4:0] butterfly_count, //32 butterflies per stage
  output logic [5:0] addr_A,  //64 point
  output logic [5:0] addr_B,
  output logic [4:0] twiddle_addr  //32 twiddle factors
);
 
  logic [5:0] D;
  logic [5:0] j;
  logic [4:0] group;
  logic [5:0] offset;
    
  always_comb begin
    
      D = 32 >> stage;
      j = butterfly_count % D;
      group = butterfly_count / D;
      offset = group * (2 * D);
    
      addr_A = offset + j;
      addr_B = offset + j + D;
   
      twiddle_addr = j << stage;    
  end
endmodule
