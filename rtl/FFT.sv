// Q1.15 DIF 2-point FFT / IFFT
// FFT  : normal twiddle ROM
// IFFT : conjugated twiddle ROM

`timescale 1ns / 1ps

module FFT_IFFT_2pt(
    input logic clk,
    input logic signed [15:0] real_A,
    input logic signed [15:0] complex_A,
    input logic signed [15:0] real_B,
    input logic signed [15:0] complex_B,
    input logic signed [15:0] W_real,
    input logic signed [15:0] W_complex,
    output logic signed [15:0] A_out_real,
    output logic signed [15:0] A_out_complex,
    output logic signed [15:0] B_out_real,
    output logic signed [15:0] B_out_complex
);

    logic signed [15:0] diff_real;
    logic signed [15:0] diff_complex;

    logic signed [31:0] p1;
    logic signed [31:0] p2;
    logic signed [31:0] p3;
    logic signed [31:0] p4;

    logic signed [31:0] p1_reg;
    logic signed [31:0] p2_reg;
    logic signed [31:0] p3_reg;
    logic signed [31:0] p4_reg;

    logic signed [15:0] A_real_reg;
    logic signed [15:0] A_complex_reg;

    logic signed [32:0] mul_real;
    logic signed [32:0] mul_complex;
     
    logic signed [32:0] scaled_r, scaled_i;

    assign diff_real = ($signed({real_A[15], real_A}) - $signed({real_B[15], real_B})) >>> 1;
    assign diff_complex = ($signed({complex_A[15], complex_A}) - $signed({complex_B[15], complex_B})) >>> 1;

    assign p1 = diff_real * W_real;
    assign p2 = diff_complex * W_complex;
    assign p3 = diff_real * W_complex;
    assign p4 = diff_complex * W_real;

    always_ff @(posedge clk) begin
        p1_reg <= p1;
        p2_reg <= p2;
        p3_reg <= p3;
        p4_reg <= p4;
        A_real_reg <= ($signed({real_A[15], real_A}) + $signed({real_B[15], real_B})) >>> 1;
        A_complex_reg <= ($signed({complex_A[15], complex_A}) + $signed({complex_B[15], complex_B})) >>> 1;
    end

    assign mul_real = $signed({p1_reg[31], p1_reg}) - $signed({p2_reg[31], p2_reg});
    assign mul_complex = $signed({p3_reg[31], p3_reg}) + $signed({p4_reg[31], p4_reg});

    assign A_out_real = A_real_reg;
    assign A_out_complex = A_complex_reg;

    // Q2.30 -> Q1.15
    assign scaled_r = mul_real >>> 15;
    assign scaled_i = mul_complex >>> 15;

    assign B_out_real = (scaled_r > 33'sd32767)  ? 16'sd32767 :
                        (scaled_r < -33'sd32768) ? 16'sh8000 : scaled_r[15:0];

    assign B_out_complex = (scaled_i > 33'sd32767)  ? 16'sd32767 :
                           (scaled_i < -33'sd32768) ? 16'sh8000 : scaled_i[15:0];

endmodule