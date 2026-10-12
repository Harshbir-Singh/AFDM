`timescale 1ns / 1ps

module Parallel_to_Serial(
    input logic clk,
    input logic rst_n,
    input logic valid_in,
    input logic [1:0] in,
    output logic out,
    output logic valid_out,
    output logic done
);
    // Store 48 recovered QPSK pairs
    logic [1:0] temp [0:47];
    logic [5:0] write_count;
    logic [5:0] read_count;
    logic bit_select;
    logic state;
    localparam COLLECT   = 1'b0;
    localparam SERIALIZE = 1'b1;

    always_ff @(posedge clk) begin

        if (!rst_n) begin
            state <= COLLECT;
            write_count <= 6'd0;
            read_count <= 6'd0;
            bit_select <= 1'b1;
            out <= 1'b0;
            valid_out <= 1'b0;
        end
        else begin
            valid_out <= 1'b0;
            case (state)
                COLLECT: begin
                    if (valid_in) begin
                        temp[write_count] <= in;
                        if (write_count == 6'd47) begin
                            write_count <= 6'd0;
                            read_count  <= 6'd0;
                            bit_select  <= 1'b1;
                            state <= SERIALIZE;
                        end
                        else begin
                            write_count <= write_count + 1'b1;
                        end
                    end
                end
                SERIALIZE: begin
                    valid_out <= 1'b1;
                    if (bit_select == 1'b1) begin
                        out <= temp[read_count][1];
                        bit_select <= 1'b0;
                    end
                    else begin
                        out <= temp[read_count][0];
                        bit_select <= 1'b1;
                        if (read_count == 6'd47) begin
                            read_count <= 6'd0;
                            done <= 1'b1;
                            state <= COLLECT;
                        end
                        else begin
                            read_count <= read_count + 1'b1;
                        end
                    end
                end
            endcase
        end
    end
endmodule