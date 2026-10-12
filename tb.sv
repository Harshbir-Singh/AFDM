`timescale 1ns/1ps

module tb();
  logic clk;
  logic rst_n;
  logic valid_in;
  logic valid_out;
  logic done;
  logic in;
  logic out;
  logic signed [15:0] noise_real_in, noise_complex_in;
  logic signed [15:0] noise_real_mem [0:63];
  logic signed [15:0] noise_imag_mem [0:63];
  int count, noise_count;

  integer input_file;
  integer output_file;

  OFDM DUT(
    .clk(clk),
    .rst_n(rst_n),
    .valid_in(valid_in),
    .in(in),
    .out(out),
    .noise_real_in(noise_real_in),
    .noise_complex_in(noise_complex_in),
    .valid_out(valid_out),
    .done(done)
  );

  initial clk = 0;
  always #5 clk = ~clk;     // 100 MHz


  initial begin
    // Open files
    input_file  = $fopen("input_bits.txt", "w");
    output_file = $fopen("output_bits.txt", "w");
    $readmemh("pure_noise_real.hex", noise_real_mem);
    $readmemh("pure_noise_imag.hex", noise_imag_mem);
    rst_n = 0;
    valid_in = 0;
    in = 0;
    count = 0;
    noise_count = 0;
    
    repeat(3) @(posedge clk);
    @(negedge clk);
    
    rst_n = 1;
    for(count = 0; count < 96; count = count + 1) begin
        valid_in = 1;
        in = $urandom_range(0,1);
        $fdisplay(input_file, "%b", in);
        @(negedge clk);
    end
    valid_in = 0;
    in = 0;

    wait(done);

    repeat(2) @(posedge clk);
    $fclose(input_file);
    $fclose(output_file);
    $display("--------------------------------");
    $display("OFDM transmission completed");
    $display("Input  file : input_bits.txt");
    $display("Output file : output_bits.txt");
    $display("--------------------------------");
    $finish;

  end
  always @(posedge clk) begin
    if(valid_out) begin
        $fdisplay(output_file, "%b", out);
        $display("OFDM OUT: out = %b", out);
    end
  end
  always @(negedge clk) begin
    if(!rst_n) begin
        noise_count <= 0;
        noise_real_in <= 0;
        noise_complex_in <= 0;
    end
    else if(DUT.valid_out_c) begin
        noise_real_in <= noise_real_mem[noise_count];
        noise_complex_in <= noise_imag_mem[noise_count];
        if(noise_count == 63)
            noise_count <= 0;
        else
            noise_count <= noise_count + 1;
    end
  end
endmodule