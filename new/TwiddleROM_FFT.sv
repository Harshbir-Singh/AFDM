`timescale 1ns / 1ps
module Twiddle_ROM_FFT (
    output logic signed [15:0] W_real [0:31],
    output logic signed [15:0] W_complex [0:31]
);

    // W64^k = cos(2*pi*k/64) - j*sin(2*pi*k/64)

    assign W_real[0] = 16'sd32767;
    assign W_complex[0] = 16'sd0;

    assign W_real[1] = 16'sd32610;
    assign W_complex[1] = -16'sd3212;

    assign W_real[2] = 16'sd32138;
    assign W_complex[2] = -16'sd6393;

    assign W_real[3] = 16'sd31357;
    assign W_complex[3] = -16'sd9512;

    assign W_real[4] = 16'sd30274;
    assign W_complex[4] = -16'sd12539;

    assign W_real[5] = 16'sd28898;
    assign W_complex[5] = -16'sd15446;

    assign W_real[6] = 16'sd27245;
    assign W_complex[6] = -16'sd18205;

    assign W_real[7] = 16'sd25329;
    assign W_complex[7] = -16'sd20787;

    assign W_real[8] = 16'sd23170;
    assign W_complex[8] = -16'sd23170;

    assign W_real[9] = 16'sd20787;
    assign W_complex[9] = -16'sd25329;

    assign W_real[10] = 16'sd18205;
    assign W_complex[10] = -16'sd27245;

    assign W_real[11] = 16'sd15446;
    assign W_complex[11] = -16'sd28898;

    assign W_real[12] = 16'sd12539;
    assign W_complex[12] = -16'sd30274;

    assign W_real[13] = 16'sd9512;
    assign W_complex[13] = -16'sd31357;

    assign W_real[14] = 16'sd6393;
    assign W_complex[14] = -16'sd32138;

    assign W_real[15] = 16'sd3212;
    assign W_complex[15] = -16'sd32610;

    assign W_real[16] = 16'sd0;
    assign W_complex[16] = -16'sd32768;

    assign W_real[17] = -16'sd3212;
    assign W_complex[17] = -16'sd32610;

    assign W_real[18] = -16'sd6393;
    assign W_complex[18] = -16'sd32138;

    assign W_real[19] = -16'sd9512;
    assign W_complex[19] = -16'sd31357;

    assign W_real[20] = -16'sd12539;
    assign W_complex[20] = -16'sd30274;

    assign W_real[21] = -16'sd15446;
    assign W_complex[21] = -16'sd28898;

    assign W_real[22] = -16'sd18205;
    assign W_complex[22] = -16'sd27245;

    assign W_real[23] = -16'sd20787;
    assign W_complex[23] = -16'sd25329;

    assign W_real[24] = -16'sd23170;
    assign W_complex[24] = -16'sd23170;

    assign W_real[25] = -16'sd25329;
    assign W_complex[25] = -16'sd20787;

    assign W_real[26] = -16'sd27245;
    assign W_complex[26] = -16'sd18205;

    assign W_real[27] = -16'sd28898;
    assign W_complex[27] = -16'sd15446;

    assign W_real[28] = -16'sd30274;
    assign W_complex[28] = -16'sd12539;

    assign W_real[29] = -16'sd31357;
    assign W_complex[29] = -16'sd9512;

    assign W_real[30] = -16'sd32138;
    assign W_complex[30] = -16'sd6393;

    assign W_real[31] = -16'sd32610;
    assign W_complex[31] = -16'sd3212;

endmodule