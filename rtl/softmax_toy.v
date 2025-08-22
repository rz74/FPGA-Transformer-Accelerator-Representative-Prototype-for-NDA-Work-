module softmax_toy #(
    parameter N = 4,
    parameter INW = 32,
    parameter OUTW = 16
)(
    input  wire clk,
    input  wire rst,
    input  wire start,
    input  wire signed [INW-1:0] in_vec [0:N-1],
    output reg  done,
    output reg  [OUTW-1:0] out_vec [0:N-1]
);

    integer i;
    reg [INW-1:0] sum;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            done <= 0;
        end else if (start) begin
            sum = 0;
            for (i=0; i<N; i=i+1) sum = sum + in_vec[i];
            for (i=0; i<N; i=i+1)
                out_vec[i] <= (in_vec[i] * (1<<8)) / sum; // Q8 fixed-point
            done <= 1;
        end else begin
            done <= 0;
        end
    end
endmodule
