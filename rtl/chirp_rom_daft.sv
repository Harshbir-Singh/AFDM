`timescale 1ns / 1ps

module chirp_rom_daft (
    input logic clk,

    input logic [5:0] c1_addr,
    input logic [5:0] c2_addr,

    output logic signed [15:0] c1_real,
    output logic signed [15:0] c1_imag,

    output logic signed [15:0] c2_real,
    output logic signed [15:0] c2_imag
);

    (* rom_style = "block" *)
    logic [31:0] memory [0:127];

    initial begin
        $readmemh("chirp_daft.hex", memory);
    end

    always_ff @(posedge clk) begin
        {c1_real, c1_imag} <= memory[{1'b0, c1_addr}];
        {c2_real, c2_imag} <= memory[{1'b1, c2_addr}];
    end

endmodule