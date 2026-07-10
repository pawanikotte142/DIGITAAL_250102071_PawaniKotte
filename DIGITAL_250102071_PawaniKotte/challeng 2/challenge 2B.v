module frame_packet_receiver (
    input  wire clk,
    input  wire rst,        
    input  wire rx,         
    output reg  done,
    output reg  parity_err,
    output reg  frame_err,
    output reg [7:0] data_out
);

    localparam IDLE   = 3'd0,
               DATA   = 3'd1,
               PARITY = 3'd2,
               STOP   = 3'd3;

    reg [2:0] state;
    reg [2:0] bit_cnt;
    reg [7:0] shift_reg;
    reg       parity_bit;

    always @(posedge clk) begin
        if (rst) begin
            state      <= IDLE;
            bit_cnt    <= 3'd0;
            shift_reg  <= 8'd0;
            parity_bit <= 1'b0;
            done       <= 1'b0;
            parity_err <= 1'b0;
            frame_err  <= 1'b0;
            data_out   <= 8'd0;
        end else begin
            done       <= 1'b0;
            parity_err <= 1'b0;
            frame_err  <= 1'b0;

            case (state)
                IDLE: begin
                    if (rx == 1'b0) begin     
                        state   <= DATA;
                        bit_cnt <= 3'd0;
                    end
                end

                DATA: begin
                    
                    shift_reg <= {rx, shift_reg[7:1]};
                    if (bit_cnt == 3'd7)
                        state <= PARITY;
                    else
                        bit_cnt <= bit_cnt + 1'b1;
                end

                PARITY: begin
                    parity_bit <= rx;
                    state      <= STOP;
                end

                STOP: begin
                    state <= IDLE;             
                    done  <= 1'b1;

                    if (rx != 1'b1) begin
                        frame_err <= 1'b1;
                        data_out  <= 8'd0;
                    end
                    else if ((^shift_reg) != parity_bit) begin
                        parity_err <= 1'b1;
                        data_out   <= 8'd0;
                    end
                    else begin
                        data_out <= shift_reg;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule

