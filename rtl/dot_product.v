module dot_product #(
    parameter N = 4,
    parameter WIDTH = 8,
    parameter OUTW = 32
)(
    input  wire clk,
    input  wire rst,
    input  wire start,
    input  wire signed [WIDTH-1:0] q [0:N-1],
    input  wire signed [WIDTH-1:0] k [0:N-1],
    output reg  done,
    output reg  signed [OUTW-1:0] result
);

    integer i;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            result <= 0;
            done   <= 0;
        end else if (start) begin
            result <= 0;
            for (i = 0; i < N; i = i+1)
                result <= result + q[i] * k[i];
            done <= 1;
        end else begin
            done <= 0;
        end
    end
endmodule
