`timescale 1ns / 1ps
`timescale 1ns / 1ps

module Subcarrier_Allocator (

    input logic clk,
    input logic rst_n,

    // From QPSK Mapper
    input logic qpsk_valid,
    input logic signed [15:0] qpsk_real,
    input logic signed [15:0] qpsk_imag,

    // To IFFT
    output logic ifft_start,
    output logic ifft_valid,
    output logic signed [15:0] ifft_real,
    output logic signed [15:0] ifft_imag,

    // Status
    output logic qpsk_ready,
    output logic done
);

    logic signed [31:0] qpsk_mem [0:47];
    logic [5:0] write_count;
    logic [5:0] data_count;
    logic [5:0] bin_count;
    logic [1:0] state;
    localparam COLLECT = 2'd0, START_IFFT = 2'd1, ALLOCATE = 2'd2, FINISH = 2'd3;

    // Pilot values
    localparam logic signed [15:0] PILOT_POS = 16'sd32767; // 1
    localparam logic signed [15:0] PILOT_NEG = -16'sd32768; // -1

    assign qpsk_ready = (state == COLLECT);

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            state <= COLLECT;
            write_count <= 6'd0;
            data_count <= 6'd0;
            bin_count <= 6'd0;
            ifft_start <= 1'b0;
            ifft_valid <= 1'b0;
            ifft_real <= 16'sd0;
            ifft_imag <= 16'sd0;
            done <= 1'b0;
        end
        else begin
            ifft_start <= 1'b0;
            ifft_valid <= 1'b0;
            done <= 1'b0;
            case (state)
                COLLECT: begin
                    if (qpsk_valid) begin
                        qpsk_mem[write_count] <= {qpsk_real, qpsk_imag};
                        if (write_count == 6'd47) begin
                            write_count <= 6'd0;
                            data_count <= 6'd0;
                            bin_count  <= 6'd0;
                            state <= START_IFFT;
                        end
                        else begin
                            write_count <= write_count + 1'b1;
                        end
                    end
                end
                START_IFFT: begin
                    ifft_start <= 1'b1;
                    state <= ALLOCATE;
                end
                ALLOCATE: begin
                    ifft_valid <= 1'b1;
                    // NULL SUBCARRIERS
                    if ((bin_count == 6'd0) || ((bin_count >= 6'd27) && (bin_count <= 6'd37))) begin
                        ifft_real <= 16'sd0;
                        ifft_imag <= 16'sd0;
                    end
                    // PILOT +7
                    else if (bin_count == 6'd7) begin
                        ifft_real <= PILOT_POS;
                        ifft_imag <= 16'sd0;
                    end
                    // PILOT +21
                    else if (bin_count == 6'd21) begin
                        ifft_real <= PILOT_NEG;
                        ifft_imag <= 16'sd0;
                    end
                    // PILOT -21
                    else if (bin_count == 6'd43) begin
                        ifft_real <= PILOT_POS;
                        ifft_imag <= 16'sd0;
                    end
                    // PILOT -7
                    else if (bin_count == 6'd57) begin
                        ifft_real <= PILOT_POS;
                        ifft_imag <= 16'sd0;
                    end
                    // DATA SUBCARRIER
                    else begin
                        ifft_real <= qpsk_mem[data_count][31:16];
                        ifft_imag <= qpsk_mem[data_count][15:0];
                        data_count <= data_count + 1'b1;
                    end
                    // 64 bins completed
                    if (bin_count == 6'd63) begin
                        bin_count <= 6'd0;
                        data_count <= 6'd0;
                        state <= FINISH;
                    end
                    else begin
                        bin_count <= bin_count + 1'b1;
                    end
                end

                FINISH: begin
                    done <= 1'b1;
                    state <= COLLECT;
                end
            endcase
        end
    end
endmodule
