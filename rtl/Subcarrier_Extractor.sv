`timescale 1ns / 1ps

module Subcarrier_Extractor (

    input logic clk,
    input logic rst_n,
   
   // from FFT
    input logic fft_valid,
    input logic signed [15:0] fft_real,
    input logic signed [15:0] fft_imag,

    // To QPSK DeMapper
    output logic qpsk_valid,
    output logic signed [15:0] qpsk_real,
    output logic signed [15:0] qpsk_imag,

    // Status
    output logic done
);
    logic [5:0] bin_count;
    logic state;
    localparam EXTRACT = 1'd0, FINISH = 1'd1;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            state <= EXTRACT;
            bin_count <= 6'd0;
            qpsk_valid <= 1'b0;
            qpsk_real <= 16'sd0;
            qpsk_imag <= 16'sd0;
            done <= 1'b0;
        end
        else begin
            qpsk_valid <= 1'b0;
            done <= 1'b0;
            case (state)
                EXTRACT: begin
                   if(fft_valid) begin
                     if(bin_count != 6'd0 && bin_count != 6'd7 && bin_count != 6'd21 && bin_count != 6'd43 && bin_count != 6'd57 && !(bin_count >= 6'd27 && bin_count <= 6'd37)) 
                       begin
                         qpsk_valid <= 1'b1;
                         qpsk_real <= fft_real;
                         qpsk_imag <= fft_imag;
                       end
                     if(bin_count == 6'd63) begin
                         bin_count <= 6'd0;       
                         state <= FINISH;
                     end
                     else begin
                         bin_count <= bin_count + 1;
                     end      
                   end    
                end
                FINISH: begin
                    done <= 1'b1;
                    state <= EXTRACT;
                end
            endcase
        end
    end
endmodule
