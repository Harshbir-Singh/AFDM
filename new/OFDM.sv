`timescale 1ns / 1ps
module OFDM(
  input logic clk,
  input logic rst_n,
  input logic in,
  input logic valid_in,
  input logic signed [15:0] noise_real_in,
  input logic signed [15:0] noise_complex_in,
  output logic out,
  output logic valid_out,
  output logic done
);
  
  logic signed [15:0] real_in, imag_in, real_in_c, complex_in_c, complex_c_out, real_c_out, real_q_sub, imag_q_sub, real_out_fft, imag_out_fft, real_ex_q, imag_ex_q;
  logic valid_out_c, valid_c_out, valid_s_q, valid_q_sub, valid_fft_ex, valid_sub_q, valid_q_p;
  logic [1:0] bits, bits_out;
  logic start;
  logic valid_sub_ifft;
  
  Serial_to_Parallel S_P(
    .clk(clk),
    .rst_n(rst_n),
    .valid_in(valid_in),
    .in(in),
    .out(bits),
    .valid_out(valid_s_q)
  );
  
  QPSK_Mapper QPSK_in(
    .clk(clk),
    .rst_n(rst_n),
    .valid_in(valid_s_q),
    .bits(bits),
    .real_out(real_q_sub),
    .imag_out(imag_q_sub),
    .valid_out(valid_q_sub)
);
  Subcarrier_Allocator Allocator(

    .clk(clk),
    .rst_n(rst_n),

    // From QPSK Mapper
    .qpsk_valid(valid_q_sub),
    .qpsk_real(real_q_sub),
    .qpsk_imag(imag_q_sub),

    // To IFFT
    .ifft_start(start),
    .ifft_valid(valid_sub_ifft),
    .ifft_real(real_in),
    .ifft_imag(imag_in),

    // Status
    .qpsk_ready(),
    .done()
);

  
  IFFT_64 IFFT(
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .valid_in(valid_sub_ifft),
    .real_in(real_in),
    .imag_in(imag_in),
    .real_out(real_in_c),
    .imag_out(complex_in_c),
    .valid_out(valid_out_c),
    .done()
);

  AWGN_Channel Channel(
    .clk(clk), 
    .rst_n(rst_n),
    .valid_in(valid_out_c),
    .real_in(real_in_c),
    .complex_in(complex_in_c),
    .noise_real_in(noise_real_in),
    .noise_complex_in(noise_complex_in),
    .real_out(real_c_out),
    .complex_out(complex_c_out),
    .valid_out(valid_c_out)
);
  
  FFT_64 FFT(
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .valid_in(valid_c_out),
    .real_in(real_c_out),
    .imag_in(complex_c_out),
    .real_out(real_out_fft),
    .imag_out(imag_out_fft),
    .valid_out(valid_fft_ex),
    .done()
);

   Subcarrier_Extractor Extractor (

    .clk(clk),
    .rst_n(rst_n),
   
   // from FFT
    .fft_valid(valid_fft_ex),
    .fft_real(real_out_fft),
    .fft_imag(imag_out_fft),

    // To QPSK DeMapper
    .qpsk_valid(valid_sub_q),
    .qpsk_real(real_ex_q),
    .qpsk_imag(imag_ex_q),

    // Status
    .done()
);

   QPSK_Demapper Demapper( 
    .clk(clk),
    .rst_n(rst_n),
    .valid_in(valid_sub_q),
    .real_in(real_ex_q),
    .imag_in(imag_ex_q),
    .bits(bits_out),
    .valid_out(valid_q_p)
);
   Parallel_to_Serial P_S(
    .clk(clk),
    .rst_n(rst_n),
    .valid_in(valid_q_p),
    .in(bits_out),
    .out(out),
    .valid_out(valid_out),
    .done(done)
);
 
endmodule
