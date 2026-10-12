`timescale 1ns / 1ps

module AWGN_Channel(
    input logic clk, 
    input logic rst_n,
    input logic valid_in,
    input logic signed [15:0] real_in,
    input logic signed [15:0] complex_in,
    input logic signed [15:0] noise_real_in,
    input logic signed [15:0] noise_complex_in,
    output logic signed [15:0] real_out,
    output logic signed [15:0] complex_out,
    output logic valid_out
);

    logic signed [16:0] adder_real;
    logic signed [16:0] adder_complex;

    always_comb begin
        adder_real = $signed({real_in[15], real_in}) + $signed({noise_real_in[15], noise_real_in});
        adder_complex = $signed({complex_in[15], complex_in}) + $signed({noise_complex_in[15], noise_complex_in});
    end


    always_ff @(posedge clk) begin
        if(!rst_n) begin
            real_out <= 16'sd0;
            complex_out <= 16'sd0;
            valid_out <= 1'b0;
        end
        else begin
            valid_out <= valid_in;
            if(valid_in) begin
                // Real saturation
                if(adder_real > 17'sd32767)
                    real_out <= 16'sd32767;
                else if(adder_real < -17'sd32768)
                    real_out <= -16'sd32768;
                else
                    real_out <= adder_real[15:0];

                // Imaginary saturation
                if(adder_complex > 17'sd32767)
                    complex_out <= 16'sd32767;
                else if(adder_complex < -17'sd32768)
                    complex_out <= -16'sd32768;
                else
                    complex_out <= adder_complex[15:0];
            end
        end
    end

endmodule