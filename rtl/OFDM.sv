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
  output logic done,
  output logic noise_req
);
  
  logic signed [15:0] real_in, imag_in, real_in_c, complex_in_c, complex_c_out, real_c_out, real_q_sub, imag_q_sub, real_out_fft, imag_out_fft, real_ex_q, imag_ex_q, c1_real, c1_imag, c2_real, c2_imag, data_real_ifft, data_imag_ifft, real_in_ifft, imag_in_ifft, real_out_c2, imag_out_c2, data_real_c1, data_imag_c1, c1_real_daft, c1_imag_daft, c2_real_daft, c2_imag_daft;
  logic valid_c_out, valid_s_q, valid_q_sub, valid_fft_c2, valid_sub_q, valid_q_p, valid_sub_ifft, valid_sub_c1, valid_out_ch, valid_out_c2, valid_c2_ex, valid_c1_out;
  logic [1:0] bits, bits_out;
  logic start, start_out;
  logic [5:0] c1_addr, c2_addr, c2_addr_daft, c1_addr_daft;
  
  Serial_to_Parallel SP(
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

    // To c1_mul
    .ifft_start(start),
    .ifft_valid(valid_sub_c1),
    .ifft_real(real_in),
    .ifft_imag(imag_in),

    // Status
    .qpsk_ready(),
    .done()
);
  chirp_rom_idaft Chirp_ROM(
    .clk(clk),
    .c1_addr(c1_addr),
    .c2_addr(c2_addr),
    .c1_real(c1_real),
    .c1_imag(c1_imag),
    .c2_real(c2_real),
    .c2_imag(c2_imag)
);
  c2_multiplier_idaft c2_MUL(
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .valid_in(valid_sub_c1),
    .c2_real(c2_real),
    .c2_imag(c2_imag),
    .data_real(real_in),
    .data_imag(imag_in),
    .c2_addr(c2_addr),
    .ifft_real(real_in_ifft),
    .ifft_imag(imag_in_ifft),
    .start_out(start_out),
    .valid_out(valid_sub_ifft)
);
  
  IFFT_64 IFFT(
    .clk(clk),
    .rst_n(rst_n),
    .start(start_out),
    .valid_in(valid_sub_ifft),
    .real_in(real_in_ifft),
    .imag_in(imag_in_ifft),
    .real_out(data_real_ifft),
    .imag_out(data_imag_ifft),
    .valid_out(valid_out_c2),
    .done()
);
  c1_multiplier_idaft c1_MUL(
    .clk(clk),
    .rst_n(rst_n),
    .valid_in(valid_out_c2),
    .c1_real(c1_real),
    .c1_imag(c1_imag),
    .data_real(data_real_ifft),
    .data_imag(data_imag_ifft),
    .c1_addr(c1_addr),
    .channel_real(real_in_c),
    .channel_imag(complex_in_c),
    .valid_out(valid_out_ch)
);
  AWGN_Channel Channel(
    .clk(clk), 
    .rst_n(rst_n),
    .valid_in(valid_out_ch),
    .real_in(real_in_c),
    .complex_in(complex_in_c),
    .noise_real_in(noise_real_in),
    .noise_complex_in(noise_complex_in),
    .real_out(real_c_out),
    .complex_out(complex_c_out),
    .valid_out(valid_c_out)
);
  assign noise_req = valid_out_ch;
  chirp_rom_daft ROM_DAFT(
    .clk(clk),
    .c1_addr(c1_addr_daft),
    .c2_addr(c2_addr_daft),
    .c1_real(c1_real_daft),
    .c1_imag(c1_imag_daft),
    .c2_real(c2_real_daft),
    .c2_imag(c2_imag_daft)
);

  c1_multiplier_daft c1_mul_daft(
    .clk(clk),
    .rst_n(rst_n),
    .valid_in(valid_c_out),
    .c1_real(c1_real_daft),
    .c1_imag(c1_imag_daft),
    .data_real(real_c_out),
    .data_imag(complex_c_out),
    .c1_addr(c1_addr_daft),
    .fft_real(data_real_c1),
    .fft_imag(data_imag_c1),
    .valid_out(valid_c1_out)
);
  
  
  FFT_64 FFT(
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .valid_in(valid_c1_out),
    .real_in(data_real_c1),
    .imag_in(data_imag_c1),
    .real_out(real_out_fft),
    .imag_out(imag_out_fft),
    .valid_out(valid_fft_c2),
    .done()
);

  c2_multiplier_daft c2_mul_daft(
    .clk(clk),
    .rst_n(rst_n),
    .valid_in(valid_fft_c2),
    .c2_real(c2_real_daft),
    .c2_imag(c2_imag_daft),
    .data_real(real_out_fft),
    .data_imag(imag_out_fft),
    .c2_addr(c2_addr_daft),
    .data_real_out(real_out_c2),
    .data_imag_out(imag_out_c2),
    .valid_out(valid_c2_ex)
);

   Subcarrier_Extractor Extractor (

    .clk(clk),
    .rst_n(rst_n),
   
   // from c2
    .fft_valid(valid_c2_ex),
    .fft_real(real_out_c2),
    .fft_imag(imag_out_c2),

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
