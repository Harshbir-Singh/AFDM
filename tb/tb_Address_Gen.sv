`timescale 1ns / 1ps

module tb_Address_Gen();
  logic [2:0] stage_in; //6 stages
  logic [4:0] butterfly_count_in; //32 butterflies per stage
  logic [5:0] addr_A_out;  //64 point
  logic [5:0] addr_B_out;
  logic [4:0] twiddle_addr_out;  //32 twiddle factors

  Address_Gen DUT(
  .stage(stage_in), //6 stages
  .butterfly_count(butterfly_count_in), //32 butterflies per stage
  .addr_A(addr_A_out),  //64 point
  .addr_B(addr_B_out),
  .twiddle_addr(twiddle_addr_out)  //32 twiddle factors
);

  initial
    begin
      stage_in = 0;
      butterfly_count_in = 7;
      #10;
      stage_in = 0;
      butterfly_count_in = 25;
      #10;
      stage_in = 1;
      butterfly_count_in = 5;
      #10;
      stage_in = 1;
      butterfly_count_in = 20;
      #10;
      stage_in = 2;
      butterfly_count_in = 3;
      #10;
      stage_in = 2;
      butterfly_count_in = 13;
      #10;
      stage_in = 3;
      butterfly_count_in = 11;
      #10;
      stage_in = 4;
      butterfly_count_in = 17;
      #10;
      stage_in = 5;
      butterfly_count_in = 9;
      #10;
      stage_in = 5;
      butterfly_count_in = 31;
    end
    
  initial
    begin
      $monitor("Addr_A: %d, Addr_B: %d, Twiddle_Addr: %d", addr_A_out, addr_B_out, twiddle_addr_out);
      
      #150
      $finish();
    end
endmodule
