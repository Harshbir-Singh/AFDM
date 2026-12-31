`timescale 1ns / 1ps

module OFDM_FPGA_Wrapper (
    input wire clk,
    input wire rst_n,
    input wire start,
    output reg done,
    output reg busy,
    output reg bram_en,
    output reg [3:0] bram_we,
    output reg [31:0] bram_addr,
    output reg [31:0] bram_din,
    input wire [31:0] bram_dout
);
    localparam [31:0] INPUT_BASE = 32'd0;
    localparam [31:0] NOISE_BASE = 32'd64;
    localparam [31:0] OUTPUT_BASE = 32'd384;
    
    reg [95:0] input_bits;
    reg [95:0] output_bits;

    reg signed [15:0] noise_real_mem [0:63];
    reg signed [15:0] noise_imag_mem [0:63];

    reg [1:0] input_word_count;
    reg [6:0] input_bit_count;

    reg [5:0] noise_load_count;
    reg [5:0] noise_play_count;

    reg [6:0] output_bit_count;
    reg [1:0] output_word_count;

    reg start_d;
    wire start_pulse;
    assign start_pulse = start & ~start_d;

    reg core_valid_in;
    reg core_in;

    wire signed [15:0] core_noise_real;
    wire signed [15:0] core_noise_imag;

    wire core_out;
    wire core_valid_out;
    wire core_done;
    wire core_noise_req;
    wire core_rst_n;

    localparam [3:0]
        IDLE = 4'd0,
        RESET_CORE = 4'd1,
        READ_INPUT_REQ = 4'd2,
        READ_INPUT_CAPTURE = 4'd3,
        READ_NOISE_REQ = 4'd4,
        READ_NOISE_CAPTURE = 4'd5,
        SEND_BITS = 4'd6,
        WAIT_OUTPUT = 4'd7,
        WRITE_OUTPUT = 4'd8;

    reg [3:0] state;

    assign core_rst_n = rst_n && (state != RESET_CORE);

    OFDM u_ofdm (
        .clk(clk),
        .rst_n(core_rst_n),
        .valid_in(core_valid_in),
        .in(core_in),
        .noise_real_in(core_noise_real),
        .noise_complex_in(core_noise_imag),

        .out(core_out),
        .valid_out(core_valid_out),
        .done(core_done),
        .noise_req(core_noise_req)
    );

    always @(*) begin
        core_valid_in = 1'b0;
        core_in = 1'b0;
        if (state == SEND_BITS) begin
            core_valid_in = 1'b1;
            core_in = input_bits[input_bit_count];
        end
    end

    assign core_noise_real = noise_real_mem[noise_play_count];
    assign core_noise_imag = noise_imag_mem[noise_play_count];

    always @(*) begin
        bram_en = 1'b0;
        bram_we = 4'b0000;
        bram_addr = 32'd0;
        bram_din = 32'd0;
        case (state)
            READ_INPUT_REQ: begin
                bram_en = 1'b1;
                bram_addr = INPUT_BASE + {28'd0, input_word_count, 2'b00};
            end
            READ_NOISE_REQ: begin
                bram_en = 1'b1;
                bram_addr = NOISE_BASE + {24'd0, noise_load_count, 2'b00};
            end
            WRITE_OUTPUT: begin
                bram_en = 1'b1;
                bram_we = 4'b1111;
                bram_addr = OUTPUT_BASE + {28'd0, output_word_count, 2'b00};
                case (output_word_count)
                    2'd0: bram_din = output_bits[31:0];
                    2'd1: bram_din = output_bits[63:32];
                    2'd2: bram_din = output_bits[95:64];
                    default:
                        bram_din = 32'd0;
                endcase
            end
            default: begin
            end
        endcase
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            state <= IDLE;
            done <= 1'b0;
            busy <= 1'b0;
            start_d <= 1'b0;
            input_word_count <= 2'd0;
            input_bit_count  <= 7'd0;
            noise_load_count <= 6'd0;
            noise_play_count <= 6'd0;
            output_bit_count  <= 7'd0;
            output_word_count <= 2'd0;
            input_bits  <= 96'd0;
            output_bits <= 96'd0;
        end
        else begin
            start_d <= start;
            case (state)
                IDLE: begin
                    busy <= 1'b0;
                    if (start_pulse) begin
                        done <= 1'b0;
                        busy <= 1'b1;
                        input_word_count <= 2'd0;
                        input_bit_count  <= 7'd0;
                        noise_load_count <= 6'd0;
                        noise_play_count <= 6'd0;
                        output_bit_count  <= 7'd0;
                        output_word_count <= 2'd0;
                        output_bits <= 96'd0;
                        state <= RESET_CORE;
                    end
                end
                RESET_CORE: begin
                    state <= READ_INPUT_REQ;
                end
                READ_INPUT_REQ: begin
                    state <= READ_INPUT_CAPTURE;
                end
                READ_INPUT_CAPTURE: begin
                    case (input_word_count)
                        2'd0: input_bits[31:0] <= bram_dout;
                        2'd1: input_bits[63:32] <= bram_dout;
                        2'd2: input_bits[95:64] <= bram_dout;
                        default: begin
                        end
                    endcase
                    if (input_word_count == 2'd2) begin
                        noise_load_count <= 6'd0;
                        state <= READ_NOISE_REQ;
                    end
                    else begin
                        input_word_count <= input_word_count + 1'b1;
                        state <= READ_INPUT_REQ;
                    end
                end
                READ_NOISE_REQ: begin
                    state <= READ_NOISE_CAPTURE;
                end

                READ_NOISE_CAPTURE: begin
                    noise_real_mem[noise_load_count] <= bram_dout[15:0];
                    noise_imag_mem[noise_load_count] <= bram_dout[31:16];
                    if (noise_load_count == 6'd63) begin
                        input_bit_count  <= 7'd0;
                        noise_play_count <= 6'd0;
                        state <= SEND_BITS;
                    end
                    else begin
                        noise_load_count <= noise_load_count + 1'b1;
                        state <= READ_NOISE_REQ;
                    end
                end
                SEND_BITS: begin
                    if (input_bit_count == 7'd95) begin
                        input_bit_count <= 7'd0;
                        state <= WAIT_OUTPUT;
                    end
                    else begin
                        input_bit_count <= input_bit_count + 1'b1;
                    end
                end
                WAIT_OUTPUT: begin
                    // Next AWGN sample
                    if (core_noise_req) begin
                        if (noise_play_count == 6'd63)
                            noise_play_count <= 6'd0;
                        else
                            noise_play_count <= noise_play_count + 1'b1;
                    end
                    // Capture recovered output bit
                    if (core_valid_out) begin
                        output_bits[output_bit_count] <= core_out;
                        if (output_bit_count == 7'd95) begin
                            output_bit_count  <= 7'd0;
                            output_word_count <= 2'd0;
                            state <= WRITE_OUTPUT;
                        end
                        else begin
                            output_bit_count <= output_bit_count + 1'b1;
                        end
                    end
                end
                WRITE_OUTPUT: begin
                    if (output_word_count == 2'd2) begin
                        output_word_count <= 2'd0;
                        busy <= 1'b0;
                        done <= 1'b1;
                        state <= IDLE;
                    end
                    else begin
                        output_word_count <= output_word_count + 1'b1;
                    end
                end
                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule