`timescale 1ns/1ps

module tb_FFT64();

  logic clk;
  logic rst_n;
  logic start, valid_in, valid_out, done;

  logic [15:0] real_mem [0:63];
  logic [15:0] imag_mem [0:63];

  logic [15:0] real_in, real_out;
  logic [15:0] imag_in, imag_out;

  int count;

  IFFT_64 DUT(
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .valid_in(valid_in),
    .real_in(real_in),
    .imag_in(imag_in),
    .real_out(real_out),
    .imag_out(imag_out),
    .valid_out(valid_out),
    .done(done)
  );

  initial begin
    $readmemh("ifft_input_real.hex", real_mem);
    $readmemh("ifft_input_imag.hex", imag_mem);
  end

  initial clk = 0;
  always #5 clk = ~clk;


  initial begin
    rst_n = 0;
    start = 0;
    valid_in = 0;
    real_in = 0;
    imag_in = 0;
    count = 0;

    // Reset for a few clocks
    repeat(3) @(posedge clk);

    // Release reset away from sampling edge
    @(negedge clk);
    rst_n = 1;

    // Start pulse
    @(negedge clk);
    start = 1;

    @(negedge clk);
    start = 0;

    // Send 64 samples
    for (count = 0; count < 64; count = count + 1) begin
        valid_in = 1;
        real_in = real_mem[count];
        imag_in = imag_mem[count];

        @(negedge clk);
    end

    valid_in = 0;
    real_in = 0;
    imag_in = 0;

    wait(done);

    #20;
    $finish;
  end


  // Display FFT/IFFT outputs
  always @(posedge clk) begin
    if(valid_out) begin
      $display("FFT OUT: real = %d, imag = %d",$signed(real_out), $signed(imag_out));
    end
  end

endmodule