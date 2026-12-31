`timescale 1ns / 1ps

module FSM (
    input logic clk,
    input logic rst_n,
    input logic start,
    input logic valid_in,
    output logic [2:0] stage,
    output logic [4:0] butterfly_count,
    output logic [5:0] load_addr,
    output logic [5:0] output_count,
    output logic we_a,
    output logic we_b,
    output logic load_mode,
    output logic read_mode,
    output logic write_mode,
    output logic output_mode,
    output logic valid_out,
    output logic done
);

    localparam IDLE = 3'd0, LOAD = 3'd1, READ = 3'd2, WAIT_READ = 3'd3, WRITE = 3'd4, NEXT_STAGE = 3'd5, OUT = 3'd6;
    logic [2:0] state;
    
    always_ff@(posedge clk) begin
        if (!rst_n) begin
            state <= IDLE;
            stage <= 3'd0;
            butterfly_count <= 5'd0;
            output_count <= 6'd0;
            load_addr <= 6'd0;
            valid_out <= 1'b0;
            done <= 1'b0;

        end

        else begin
            valid_out <= 1'b0;
            done <= 1'b0;

            case(state)
                IDLE: begin
                    stage <= 3'd0;
                    butterfly_count <= 5'd0;
                    output_count <= 6'd0;
                    if (start)
                        state <= LOAD;
                end
                LOAD: begin  // 64 depth Memory Filling, Once Filled the state transition to Reading.
                    if (valid_in) begin
                        if (load_addr == 6'd63) begin
                            load_addr <= 6'd0;
                            stage <= 3'd0;
                            butterfly_count <= 5'd0;
                            state <= READ;
                        end
                        else begin
                            load_addr <= load_addr + 1'b1;
                        end
                    end
                end
                READ: begin  // Control Signal for Stop Writing into the Memory
                    state <= WAIT_READ;
                end
                WAIT_READ: begin  // 1 clk cycle for the Read operation To complete and Butterfly operation
                    state <= WRITE;

                end
                WRITE: begin  // Puts the butterfly outputs calculated back at the same address location in the RAM
                    if (butterfly_count == 5'd31) begin
                        butterfly_count <= 5'd0;
                        state <= NEXT_STAGE;
                    end
                    else begin
                        butterfly_count <= butterfly_count + 1'b1;
                        state <= READ;
                    end

                end
                NEXT_STAGE: begin
                    if (stage == 3'd5) begin
                        output_count <= 6'd0;
                        state <= OUT;
                    end
                    else begin
                        stage <= stage + 1'b1;
                        butterfly_count <= 5'd0;
                        state <= READ;
                    end
                end
                OUT: begin
                    valid_out <= 1'b1;                
                    if (output_count == 6'd63) begin
                        output_count <= 6'd0;
                        done <= 1'b1;
                        state <= IDLE;
                    end
                    else begin
                        output_count <= output_count + 1'b1;
                    end
                end
            endcase
        end
    end
    
    always_comb begin
      load_mode = 1'b0;
      we_a = 1'b0;
      we_b = 1'b0;
      read_mode = 1'b0;
      write_mode = 1'b0;
      output_mode = 1'b0;
      case(state)
        LOAD: begin
          load_mode = 1'b1;
          we_a = valid_in;
        end 
        READ: begin
          read_mode = 1'b1;
        end   
        WAIT_READ: begin
          read_mode = 1'b1;
        end      
        WRITE: begin
          we_a = 1;
          we_b = 1;
          write_mode = 1'b1;
        end       
        OUT: begin
          output_mode = 1'b1;
        end  
      endcase
    end
endmodule