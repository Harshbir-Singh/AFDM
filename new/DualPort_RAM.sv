`timescale 1ns / 1ps

module DualPort_RAM (
    input logic clk,

    // Port A
    input logic we_a,
    input logic [5:0] addr_a,
    input logic signed [15:0] real_in_a,
    input logic signed [15:0] imag_in_a,
    output logic signed [15:0] real_out_a,
    output logic signed [15:0] imag_out_a,

    // Port B
    input logic we_b,
    input logic [5:0] addr_b,
    input logic signed [15:0] real_in_b,
    input logic signed [15:0] imag_in_b,
    output logic signed [15:0] real_out_b,
    output logic signed [15:0] imag_out_b
);

    (* ram_style = "block" *)
    logic signed [31:0] mem [0:63];

    // Port A
    always_ff @(posedge clk) begin
        if (we_a)
            mem[addr_a] <= {real_in_a, imag_in_a};
        {real_out_a, imag_out_a} <= mem[addr_a];
    end

    // Port B
    always_ff @(posedge clk) begin
        if (we_b)
            mem[addr_b] <= {real_in_b, imag_in_b};
        {real_out_b, imag_out_b} <= mem[addr_b];
    end

endmodule