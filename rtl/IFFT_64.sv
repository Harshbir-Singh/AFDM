`timescale 1ns / 1ps

module IFFT_64(
    input logic clk,
    input logic rst_n,
    input logic start,
    input logic valid_in,
    input logic signed [15:0] real_in,
    input logic signed [15:0] imag_in,
    output logic signed [15:0] real_out,
    output logic signed [15:0] imag_out,
    output logic valid_out,
    output logic done
);
    logic [2:0] stage;
    logic [4:0] butterfly_count;
    logic [5:0] load_addr;
    logic [5:0] output_count;
    logic load_mode;
    logic read_mode;
    logic write_mode;
    logic output_mode;
    logic we_a;
    logic we_b;

    logic [5:0] fft_addr_a;
    logic [5:0] fft_addr_b;
    logic [4:0] twiddle_addr;

    logic [5:0] ram_addr_a;
    logic [5:0] ram_addr_b;
    logic signed [15:0] ram_real_in_a;
    logic signed [15:0] ram_imag_in_a;
    logic signed [15:0] ram_real_in_b;
    logic signed [15:0] ram_imag_in_b;
    logic signed [15:0] ram_real_out_a;
    logic signed [15:0] ram_imag_out_a;
    logic signed [15:0] ram_real_out_b;
    logic signed [15:0] ram_imag_out_b;

    logic signed [15:0] W_real [0:31];
    logic signed [15:0] W_complex [0:31];

    logic signed [15:0] bf_A_real;
    logic signed [15:0] bf_A_imag;
    logic signed [15:0] bf_B_real;
    logic signed [15:0] bf_B_imag;


    FSM Machine (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .valid_in(valid_in),
        .stage(stage),
        .butterfly_count(butterfly_count),
        .load_addr(load_addr),
        .output_count(output_count),
        .we_a(we_a),
        .we_b(we_b),
        .load_mode(load_mode),
        .read_mode(read_mode),
        .write_mode(write_mode),
        .output_mode(output_mode),
        .valid_out(valid_out),
        .done(done)
    );

    Address_Gen Address_Generation (
        .stage(stage),
        .butterfly_count(butterfly_count),
        .addr_A(fft_addr_a),
        .addr_B(fft_addr_b),
        .twiddle_addr(twiddle_addr)
    );

    always_comb begin      
        if (load_mode) begin
            ram_addr_a = load_addr;
            ram_addr_b = 6'd0;
        end
        else if(output_mode) begin
            ram_addr_a = {output_count[0], output_count[1], output_count[2], output_count[3], output_count[4], output_count[5]};
            ram_addr_b = 6'd0;
        end
        else begin
            ram_addr_a = fft_addr_a;
            ram_addr_b = fft_addr_b;
        end
    end

    always_comb begin  
        if (load_mode) begin
            ram_real_in_a = real_in;
            ram_imag_in_a = imag_in;
            ram_real_in_b = 16'sd0;
            ram_imag_in_b = 16'sd0;
        end
        else begin
            ram_real_in_a = bf_A_real;
            ram_imag_in_a = bf_A_imag;
            ram_real_in_b = bf_B_real;
            ram_imag_in_b = bf_B_imag;
        end
    end

    DualPort_RAM Memory (
        .clk(clk),

        // Port A
        .we_a(we_a),
        .addr_a(ram_addr_a),
        .real_in_a(ram_real_in_a),
        .imag_in_a(ram_imag_in_a),
        .real_out_a(ram_real_out_a),
        .imag_out_a(ram_imag_out_a),

        // Port B
        .we_b(we_b),
        .addr_b(ram_addr_b),
        .real_in_b(ram_real_in_b),
        .imag_in_b(ram_imag_in_b),
        .real_out_b(ram_real_out_b),
        .imag_out_b(ram_imag_out_b)
    );

    Twiddle_ROM_IFFT W_IFFT (
        .W_real(W_real),
        .W_complex(W_complex)
    );
    
    FFT_IFFT_2pt Butterfly (
        .clk(clk),
        .real_A(ram_real_out_a),
        .complex_A(ram_imag_out_a),
        .real_B(ram_real_out_b),
        .complex_B(ram_imag_out_b),
        .W_real(W_real[twiddle_addr]),
        .W_complex(W_complex[twiddle_addr]),
        .A_out_real(bf_A_real),
        .A_out_complex(bf_A_imag),
        .B_out_real(bf_B_real),
        .B_out_complex(bf_B_imag)
    );

    assign real_out = ram_real_out_a;
    assign imag_out = ram_imag_out_a;


endmodule