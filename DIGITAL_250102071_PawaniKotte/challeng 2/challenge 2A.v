module 101sequence_detector (
    input  wire clk,
    input  wire rst,   
    input  wire x,     
    output reg  y      
                          
);

    reg [3:0] state;   
    reg [1:0] cnt;     

    always @(posedge clk) begin
        if (rst) begin
            state <= 4'd0;
            cnt   <= 2'd0;
            y   <= 1'b0;
        end else begin
            y <= (cnt == 2'd3) &&
                   ( ({state[3], state[2], state[1]} == 3'b101) ||
                     ({state[2], state[1], state[0]} == 3'b101) );

          state <= {state[2:0], x};
            if (cnt < 2'd3)
                cnt <= cnt + 1'b1;
        end
    end

endmodule
